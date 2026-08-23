package com.mushan.formcarv.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class RegisterRequest {
    @NotBlank
    @Pattern(regexp = "[a-z0-9_]{3,32}", message = "只能包含小写字母、数字和下划线，长度为 3-32")
    private String username;

    @NotBlank
    @Email
    @Size(max = 254)
    private String email;

    @NotBlank
    @Pattern(regexp = "\\d{6}", message = "必须是 6 位数字")
    private String emailCode;

    @NotBlank
    @Size(min = 8, max = 72)
    private String password;

    @Size(max = 64)
    private String displayName;
}
