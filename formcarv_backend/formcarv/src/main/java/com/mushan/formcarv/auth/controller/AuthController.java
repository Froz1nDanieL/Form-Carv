package com.mushan.formcarv.auth.controller;

import com.mushan.formcarv.auth.dto.AuthCapabilities;
import com.mushan.formcarv.auth.dto.AuthResponse;
import com.mushan.formcarv.auth.dto.EmailCodeRequest;
import com.mushan.formcarv.auth.dto.LoginRequest;
import com.mushan.formcarv.auth.dto.PasswordResetCodeRequest;
import com.mushan.formcarv.auth.dto.PasswordResetRequest;
import com.mushan.formcarv.auth.dto.RegisterRequest;
import com.mushan.formcarv.auth.service.AuthService;
import com.mushan.formcarv.auth.verification.VerificationCodeService;
import com.mushan.formcarv.user.dto.UserResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {
    private final AuthService authService;
    private final VerificationCodeService verificationCodeService;

    @GetMapping("/capabilities")
    public AuthCapabilities capabilities() {
        return new AuthCapabilities(verificationCodeService.isSmsEnabled());
    }

    @PostMapping("/register/email-code")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void requestRegistrationEmailCode(@Valid @RequestBody EmailCodeRequest request) {
        authService.requestRegistrationEmailCode(request.getEmail());
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/password-reset/code")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void requestPasswordResetCode(@Valid @RequestBody PasswordResetCodeRequest request) {
        authService.requestPasswordResetCode(request);
    }

    @PostMapping("/password-reset")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@Valid @RequestBody PasswordResetRequest request) {
        authService.resetPassword(request);
    }

    @GetMapping("/me")
    public UserResponse me() {
        return authService.currentUser();
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout() {
        authService.logout();
    }
}
