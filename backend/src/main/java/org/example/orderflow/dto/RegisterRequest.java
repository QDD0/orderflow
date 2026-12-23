package org.example.orderflow.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record RegisterRequest(
        @NotBlank String firstName,
        @NotBlank String lastName,
        String surname,
        @NotBlank @Email String email,
        @NotBlank String password,
        String phone,
        String avatarKey
) {
}
