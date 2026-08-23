package com.mushan.formcarv.auth.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class LoginRequest {
    @NotBlank
    @Size(max = 254)
    @JsonAlias("username")
    private String identifier;

    @NotBlank
    private String password;
}
