package com.mushan.formcarv.user.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class PhoneCodeRequest {
    @NotBlank
    @Pattern(regexp = "\\+[1-9]\\d{1,14}")
    private String phoneE164;
}
