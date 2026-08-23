package com.mushan.formcarv.auth.dto;

import com.mushan.formcarv.auth.verification.VerificationChannel;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class PasswordResetRequest {
    @NotBlank
    @Size(max = 254)
    private String identifier;
    @NotNull
    private VerificationChannel channel;
    @NotBlank
    @Pattern(regexp = "\\d{6}", message = "必须是 6 位数字")
    private String code;
    @NotBlank
    @Size(min = 8, max = 72)
    private String newPassword;
}
