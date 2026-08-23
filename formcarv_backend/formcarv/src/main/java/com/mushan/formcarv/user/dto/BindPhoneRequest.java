package com.mushan.formcarv.user.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class BindPhoneRequest {
    @NotBlank
    @Pattern(regexp = "\\+[1-9]\\d{1,14}")
    private String phoneE164;
    @NotBlank
    @Pattern(regexp = "\\d{6}")
    private String code;
    @NotBlank
    private String currentPassword;
}
