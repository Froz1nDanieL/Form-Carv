package com.mushan.formcarv.auth.service;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.auth.dto.AuthResponse;
import com.mushan.formcarv.auth.dto.LoginRequest;
import com.mushan.formcarv.auth.dto.RegisterRequest;
import com.mushan.formcarv.user.dto.UserResponse;
import com.mushan.formcarv.user.entity.AppUser;
import com.mushan.formcarv.user.mapper.AppUserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final AppUserMapper appUserMapper;
    private final PasswordEncoder passwordEncoder;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String username = normalizeUsername(request.getUsername());
        if (findByUsername(username) != null) {
            throw new IllegalArgumentException("用户名已存在");
        }

        AppUser user = new AppUser();
        user.setUsername(username);
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setDisplayName(StringUtils.hasText(request.getDisplayName()) ? request.getDisplayName().trim() : username);
        user.setCreatedAt(LocalDateTime.now());
        appUserMapper.insert(user);

        StpUtil.login(user.getId());
        return toAuthResponse(user);
    }

    public AuthResponse login(LoginRequest request) {
        AppUser user = findByUsername(normalizeUsername(request.getUsername()));
        if (user == null || !passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new IllegalArgumentException("用户名或密码错误");
        }

        StpUtil.login(user.getId());
        return toAuthResponse(user);
    }

    public UserResponse currentUser() {
        return toUserResponse(loadCurrentUser());
    }

    public void logout() {
        StpUtil.logout();
    }

    public AppUser loadCurrentUser() {
        long userId = StpUtil.getLoginIdAsLong();
        AppUser user = appUserMapper.selectById(userId);
        if (user == null) {
            StpUtil.logout();
            throw new IllegalArgumentException("用户不存在");
        }
        return user;
    }

    private AppUser findByUsername(String username) {
        return appUserMapper.selectOne(new LambdaQueryWrapper<AppUser>()
                .eq(AppUser::getUsername, username));
    }

    private AuthResponse toAuthResponse(AppUser user) {
        AuthResponse response = new AuthResponse();
        response.setTokenName(StpUtil.getTokenName());
        response.setTokenPrefix("Bearer");
        response.setTokenValue(StpUtil.getTokenValue());
        response.setUser(toUserResponse(user));
        return response;
    }

    private UserResponse toUserResponse(AppUser user) {
        UserResponse response = new UserResponse();
        response.setId(user.getId());
        response.setUsername(user.getUsername());
        response.setDisplayName(user.getDisplayName());
        return response;
    }

    private String normalizeUsername(String username) {
        return username.trim().toLowerCase();
    }
}
