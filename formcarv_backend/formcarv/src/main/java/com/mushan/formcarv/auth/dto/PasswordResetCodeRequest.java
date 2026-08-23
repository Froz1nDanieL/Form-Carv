package com.mushan.formcarv.auth.dto;

import com.mushan.formcarv.auth.verification.VerificationChannel;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class PasswordResetCodeRequest {
    @NotBlank
    @Size(max = 254)
    private String identifier;
    @NotNull
    private VerificationChannel channel;
}
