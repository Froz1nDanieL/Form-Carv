package com.mushan.formcarv.auth.verification;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.auth.delivery.EmailCodeSender;
import com.mushan.formcarv.auth.delivery.SmsCodeSender;
import com.mushan.formcarv.auth.verification.mapper.AccountVerificationCodeMapper;
import com.mushan.formcarv.common.ApiException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.TransactionDefinition;

import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
public class VerificationCodeService {
    private static final int CODE_TTL_MINUTES = 10;
    private static final int MAX_ATTEMPTS = 5;
    private static final int MAX_SENDS_PER_HOUR = 5;

    private final AccountVerificationCodeMapper codeMapper;
    private final PasswordEncoder passwordEncoder;
    private final ObjectProvider<EmailCodeSender> emailSenderProvider;
    private final ObjectProvider<SmsCodeSender> smsSenderProvider;
    private final PlatformTransactionManager transactionManager;
    private final SecureRandom secureRandom = new SecureRandom();
    private final Object issueLock = new Object();

    @Value("${formcarv.sms.enabled:false}")
    private boolean smsConfigured;

    public boolean isSmsEnabled() {
        return smsConfigured && smsSenderProvider.getIfAvailable() != null;
    }

    public void issue(Long userId, VerificationChannel channel, VerificationPurpose purpose, String destination) {
        // ponytail: single-instance MVP lock; replace with a database lock before horizontal scaling.
        synchronized (issueLock) {
            TransactionTemplate transaction = new TransactionTemplate(transactionManager);
            transaction.executeWithoutResult(status -> issueInTransaction(userId, channel, purpose, destination));
        }
    }

    private void issueInTransaction(Long userId, VerificationChannel channel,
                                    VerificationPurpose purpose, String destination) {
        if (channel == VerificationChannel.PHONE && !isSmsEnabled()) {
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "手机号验证暂未开放");
        }

        LocalDateTime now = LocalDateTime.now();
        codeMapper.delete(new LambdaQueryWrapper<AccountVerificationCode>()
                .lt(AccountVerificationCode::getCreatedAt, now.minusHours(24)));

        AccountVerificationCode latest = latest(destination, purpose);
        if (latest != null && latest.getCreatedAt().isAfter(now.minusSeconds(60))) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "请稍后再获取验证码");
        }

        Long sentLastHour = codeMapper.selectCount(new LambdaQueryWrapper<AccountVerificationCode>()
                .eq(AccountVerificationCode::getDestination, destination)
                .eq(AccountVerificationCode::getPurpose, purpose.name())
                .ge(AccountVerificationCode::getCreatedAt, now.minusHours(1)));
        if (sentLastHour >= MAX_SENDS_PER_HOUR) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "验证码请求过于频繁");
        }

        String code = String.format("%06d", secureRandom.nextInt(1_000_000));
        AccountVerificationCode record = new AccountVerificationCode();
        record.setUserId(userId);
        record.setChannel(channel.name());
        record.setPurpose(purpose.name());
        record.setDestination(destination);
        record.setCodeHash(passwordEncoder.encode(code));
        record.setFailedAttempts(0);
        record.setExpiresAt(now.plusMinutes(CODE_TTL_MINUTES));
        codeMapper.insert(record);

        try {
            if (channel == VerificationChannel.EMAIL) {
                EmailCodeSender sender = emailSenderProvider.getIfAvailable();
                if (sender == null) {
                    throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "邮件服务暂不可用");
                }
                sender.send(destination, code);
            } else {
                smsSenderProvider.getObject().send(destination, code);
            }
        } catch (ApiException ex) {
            codeMapper.deleteById(record.getId());
            throw ex;
        } catch (RuntimeException ex) {
            log.error("Verification code delivery failed: channel={}, purpose={}",
                    channel, purpose, ex);
            codeMapper.deleteById(record.getId());
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "验证码发送失败");
        }
    }

    @Transactional
    public void consume(Long userId, VerificationChannel channel, VerificationPurpose purpose,
                        String destination, String rawCode) {
        AccountVerificationCode record = latest(destination, purpose);
        LocalDateTime now = LocalDateTime.now();
        if (record == null
                || record.getConsumedAt() != null
                || record.getExpiresAt().isBefore(now)
                || !record.getChannel().equals(channel.name())
                || (userId != null && !userId.equals(record.getUserId()))) {
            throw new IllegalArgumentException("验证码无效或已过期");
        }
        if (record.getFailedAttempts() >= MAX_ATTEMPTS) {
            throw new IllegalArgumentException("验证码尝试次数过多");
        }
        if (!passwordEncoder.matches(rawCode, record.getCodeHash())) {
            TransactionTemplate attemptTransaction = new TransactionTemplate(transactionManager);
            attemptTransaction.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
            attemptTransaction.executeWithoutResult(
                    status -> codeMapper.incrementFailedAttempts(record.getId(), MAX_ATTEMPTS));
            throw new IllegalArgumentException("验证码错误");
        }
        if (codeMapper.consumeIfAvailable(record.getId(), now, MAX_ATTEMPTS) != 1) {
            throw new IllegalArgumentException("验证码无效或已过期");
        }
    }

    private AccountVerificationCode latest(String destination, VerificationPurpose purpose) {
        return codeMapper.selectOne(new LambdaQueryWrapper<AccountVerificationCode>()
                .eq(AccountVerificationCode::getDestination, destination)
                .eq(AccountVerificationCode::getPurpose, purpose.name())
                .orderByDesc(AccountVerificationCode::getCreatedAt)
                .orderByDesc(AccountVerificationCode::getId)
                .last("LIMIT 1"));
    }
}
