package com.mushan.formcarv.user.controller;

import com.mushan.formcarv.auth.dto.EmailCodeRequest;
import com.mushan.formcarv.user.dto.BindEmailRequest;
import com.mushan.formcarv.user.dto.BindPhoneRequest;
import com.mushan.formcarv.user.dto.PhoneCodeRequest;
import com.mushan.formcarv.user.dto.UpdateUserProfileRequest;
import com.mushan.formcarv.user.dto.UserResponse;
import com.mushan.formcarv.user.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users/me")
@RequiredArgsConstructor
public class UserController {
    private final UserService userService;

    @PatchMapping
    public UserResponse update(@Valid @RequestBody UpdateUserProfileRequest request) {
        return userService.updateProfile(request);
    }

    @PostMapping("/email-code")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void requestEmailCode(@Valid @RequestBody EmailCodeRequest request) {
        userService.requestEmailCode(request.getEmail());
    }

    @PutMapping("/email")
    public UserResponse bindEmail(@Valid @RequestBody BindEmailRequest request) {
        return userService.bindEmail(request);
    }

    @PostMapping("/phone-code")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void requestPhoneCode(@Valid @RequestBody PhoneCodeRequest request) {
        userService.requestPhoneCode(request.getPhoneE164());
    }

    @PutMapping("/phone")
    public UserResponse bindPhone(@Valid @RequestBody BindPhoneRequest request) {
        return userService.bindPhone(request);
    }
}
