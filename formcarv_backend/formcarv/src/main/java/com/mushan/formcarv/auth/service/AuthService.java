package com.mushan.formcarv.auth.service;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.auth.dto.AuthResponse;
import com.mushan.formcarv.auth.dto.LoginRequest;
import com.mushan.formcarv.auth.dto.PasswordResetCodeRequest;
import com.mushan.formcarv.auth.dto.PasswordResetRequest;
import com.mushan.formcarv.auth.dto.RegisterRequest;
import com.mushan.formcarv.auth.verification.VerificationChannel;
import com.mushan.formcarv.auth.verification.VerificationCodeService;
import com.mushan.formcarv.auth.verification.VerificationPurpose;
import com.mushan.formcarv.common.ApiException;
import com.mushan.formcarv.user.dto.UserResponse;
import com.mushan.formcarv.user.entity.AppUser;
import com.mushan.formcarv.user.mapper.AppUserMapper;
import com.mushan.formcarv.user.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final AppUserMapper appUserMapper;
    private final PasswordEncoder passwordEncoder;
    private final VerificationCodeService verificationCodeService;
    private final UserService userService;

    public void requestRegistrationEmailCode(String rawEmail) {
        String email = normalizeEmail(rawEmail);
        if (findByEmail(email) != null || findByUsername(email) != null) {
            return;
        }
        verificationCodeService.issue(null, VerificationChannel.EMAIL,
                VerificationPurpose.REGISTER_EMAIL, email);
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String username = normalizeUsername(request.getUsername());
        String email = normalizeEmail(request.getEmail());
        if (findByUsername(username) != null) {
            throw new ApiException(HttpStatus.CONFLICT, "用户名已存在");
        }
        if (findByEmail(email) != null || findByUsername(email) != null) {
            throw new ApiException(HttpStatus.CONFLICT, "邮箱已被使用");
        }
        verificationCodeService.consume(null, VerificationChannel.EMAIL,
                VerificationPurpose.REGISTER_EMAIL, email, request.getEmailCode());

        AppUser user = new AppUser();
        user.setUsername(username);
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setDisplayName(StringUtils.hasText(request.getDisplayName())
                ? request.getDisplayName().trim() : username);
        user.setEmail(email);
        user.setEmailVerifiedAt(LocalDateTime.now());
        appUserMapper.insert(user);

        StpUtil.login(user.getId());
        return toAuthResponse(user);
    }

    public AuthResponse login(LoginRequest request) {
        AppUser user = findByIdentifier(request.getIdentifier());
        if (user == null || !passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new IllegalArgumentException("用户名或密码错误");
        }
        StpUtil.login(user.getId());
        return toAuthResponse(user);
    }

    public UserResponse currentUser() {
        return userService.currentUser();
    }

    public void logout() {
        StpUtil.logout();
    }

    public AppUser loadCurrentUser() {
        return userService.currentUserEntity();
    }

    public void requestPasswordResetCode(PasswordResetCodeRequest request) {
        if (request.getChannel() == VerificationChannel.PHONE && !verificationCodeService.isSmsEnabled()) {
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "手机号验证暂未开放");
        }
        AppUser user = findByIdentifier(request.getIdentifier());
        if (user == null) {
            return;
        }
        String destination = verifiedDestination(user, request.getChannel());
        if (destination != null) {
            verificationCodeService.issue(user.getId(), request.getChannel(),
                    VerificationPurpose.RESET_PASSWORD, destination);
        }
    }

    @Transactional
    public void resetPassword(PasswordResetRequest request) {
        AppUser user = findByIdentifier(request.getIdentifier());
        if (user == null) {
            throw new IllegalArgumentException("验证码无效或已过期");
        }
        String destination = verifiedDestination(user, request.getChannel());
        if (destination == null) {
            throw new IllegalArgumentException("验证码无效或已过期");
        }
        verificationCodeService.consume(user.getId(), request.getChannel(),
                VerificationPurpose.RESET_PASSWORD, destination, request.getCode());
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        user.setUpdatedAt(null);
        appUserMapper.updateById(user);
        StpUtil.logout(user.getId());
    }

    private AppUser findByUsername(String username) {
        return appUserMapper.selectOne(new LambdaQueryWrapper<AppUser>()
                .eq(AppUser::getUsername, username));
    }

    private AppUser findByEmail(String email) {
        return appUserMapper.selectOne(new LambdaQueryWrapper<AppUser>()
                .eq(AppUser::getEmail, email));
    }

    private AppUser findByIdentifier(String rawIdentifier) {
        String identifier = rawIdentifier.trim().toLowerCase(Locale.ROOT);
        AppUser user = findByUsername(identifier);
        if (user != null) {
            return user;
        }
        return appUserMapper.selectOne(new LambdaQueryWrapper<AppUser>()
                .eq(AppUser::getEmail, identifier)
                .isNotNull(AppUser::getEmailVerifiedAt));
    }

    private String verifiedDestination(AppUser user, VerificationChannel channel) {
        if (channel == VerificationChannel.EMAIL) {
            return user.getEmailVerifiedAt() == null ? null : user.getEmail();
        }
        return user.getPhoneVerifiedAt() == null ? null : user.getPhoneE164();
    }

    private AuthResponse toAuthResponse(AppUser user) {
        AuthResponse response = new AuthResponse();
        response.setTokenName(StpUtil.getTokenName());
        response.setTokenPrefix("Bearer");
        response.setTokenValue(StpUtil.getTokenValue());
        response.setUser(userService.toResponse(user));
        return response;
    }

    private String normalizeUsername(String username) {
        return username.trim().toLowerCase(Locale.ROOT);
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }
}
