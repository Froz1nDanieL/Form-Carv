package com.mushan.formcarv.auth.dto;

import com.mushan.formcarv.user.dto.UserResponse;
import lombok.Data;

@Data
public class AuthResponse {
    private String tokenName;
    private String tokenPrefix;
    private String tokenValue;
    private UserResponse user;
}
