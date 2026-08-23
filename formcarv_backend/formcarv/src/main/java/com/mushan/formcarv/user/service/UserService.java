package com.mushan.formcarv.user.service;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.auth.verification.VerificationChannel;
import com.mushan.formcarv.auth.verification.VerificationCodeService;
import com.mushan.formcarv.auth.verification.VerificationPurpose;
import com.mushan.formcarv.common.ApiException;
import com.mushan.formcarv.user.dto.BindEmailRequest;
import com.mushan.formcarv.user.dto.BindPhoneRequest;
import com.mushan.formcarv.user.dto.UpdateUserProfileRequest;
import com.mushan.formcarv.user.dto.UserResponse;
import com.mushan.formcarv.user.entity.AppUser;
import com.mushan.formcarv.user.mapper.AppUserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class UserService {
    private final AppUserMapper appUserMapper;
    private final PasswordEncoder passwordEncoder;
    private final VerificationCodeService verificationCodeService;

    public AppUser currentUserEntity() {
        long userId = StpUtil.getLoginIdAsLong();
        AppUser user = appUserMapper.selectById(userId);
        if (user == null) {
            StpUtil.logout();
            throw new ApiException(HttpStatus.UNAUTHORIZED, "用户不存在");
        }
        return user;
    }

    public UserResponse currentUser() {
        return toResponse(currentUserEntity());
    }

    @Transactional
    public UserResponse updateProfile(UpdateUserProfileRequest request) {
        AppUser user = currentUserEntity();
        if (request.getDisplayName() != null) user.setDisplayName(request.getDisplayName().trim());
        if (request.getGoal() != null) user.setGoal(request.getGoal());
        if (request.getGender() != null) user.setGender(request.getGender());
        if (request.getBirthYear() != null) user.setBirthYear(request.getBirthYear());
        if (request.getHeightCm() != null) user.setHeightCm(request.getHeightCm());
        if (request.getTrainingExperience() != null) user.setTrainingExperience(request.getTrainingExperience());
        if (request.getWeeklyTrainingDays() != null) user.setWeeklyTrainingDays(request.getWeeklyTrainingDays());
        user.setUpdatedAt(null);
        appUserMapper.updateById(user);
        return toResponse(user);
    }

    public void requestEmailCode(String rawEmail) {
        AppUser user = currentUserEntity();
        String email = normalizeEmail(rawEmail);
        ensureEmailAvailable(email, user.getId());
        verificationCodeService.issue(user.getId(), VerificationChannel.EMAIL,
                VerificationPurpose.BIND_EMAIL, email);
    }

    @Transactional
    public UserResponse bindEmail(BindEmailRequest request) {
        AppUser user = currentUserEntity();
        requireCurrentPassword(user, request.getCurrentPassword());
        String email = normalizeEmail(request.getEmail());
        ensureEmailAvailable(email, user.getId());
        verificationCodeService.consume(user.getId(), VerificationChannel.EMAIL,
                VerificationPurpose.BIND_EMAIL, email, request.getCode());
        user.setEmail(email);
        user.setEmailVerifiedAt(LocalDateTime.now());
        user.setUpdatedAt(null);
        appUserMapper.updateById(user);
        return toResponse(user);
    }

    public void requestPhoneCode(String phoneE164) {
        AppUser user = currentUserEntity();
        ensurePhoneAvailable(phoneE164, user.getId());
        verificationCodeService.issue(user.getId(), VerificationChannel.PHONE,
                VerificationPurpose.BIND_PHONE, phoneE164);
    }

    @Transactional
    public UserResponse bindPhone(BindPhoneRequest request) {
        AppUser user = currentUserEntity();
        requireCurrentPassword(user, request.getCurrentPassword());
        ensurePhoneAvailable(request.getPhoneE164(), user.getId());
        verificationCodeService.consume(user.getId(), VerificationChannel.PHONE,
                VerificationPurpose.BIND_PHONE, request.getPhoneE164(), request.getCode());
        user.setPhoneE164(request.getPhoneE164());
        user.setPhoneVerifiedAt(LocalDateTime.now());
        user.setUpdatedAt(null);
        appUserMapper.updateById(user);
        return toResponse(user);
    }

    public UserResponse toResponse(AppUser user) {
        UserResponse response = new UserResponse();
        response.setId(user.getId());
        response.setUsername(user.getUsername());
        response.setDisplayName(user.getDisplayName());
        response.setEmail(user.getEmail());
        response.setEmailVerified(user.getEmailVerifiedAt() != null);
        response.setPhoneE164(user.getPhoneE164());
        response.setPhoneVerified(user.getPhoneVerifiedAt() != null);
        response.setGoal(user.getGoal());
        response.setGender(user.getGender());
        response.setBirthYear(user.getBirthYear());
        response.setHeightCm(user.getHeightCm());
        response.setTrainingExperience(user.getTrainingExperience());
        response.setWeeklyTrainingDays(user.getWeeklyTrainingDays());
        response.setProfileCompleted(user.getGoal() != null
                && user.getBirthYear() != null
                && user.getHeightCm() != null
                && user.getTrainingExperience() != null
                && user.getWeeklyTrainingDays() != null);
        return response;
    }

    private void requireCurrentPassword(AppUser user, String password) {
        if (!passwordEncoder.matches(password, user.getPasswordHash())) {
            throw new IllegalArgumentException("当前密码错误");
        }
    }

    private void ensureEmailAvailable(String email, Long currentUserId) {
        Long count = appUserMapper.selectCount(new LambdaQueryWrapper<AppUser>()
                .and(query -> query.eq(AppUser::getEmail, email).or().eq(AppUser::getUsername, email))
                .ne(currentUserId != null, AppUser::getId, currentUserId));
        if (count > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "邮箱已被使用");
        }
    }

    private void ensurePhoneAvailable(String phone, Long currentUserId) {
        Long count = appUserMapper.selectCount(new LambdaQueryWrapper<AppUser>()
                .eq(AppUser::getPhoneE164, phone)
                .ne(currentUserId != null, AppUser::getId, currentUserId));
        if (count > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "手机号已被使用");
        }
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }
}
