package org.example.orderflow.dto;

import org.example.orderflow.enums.Role;

public record ProfileResponse(
        Integer id,
        String firstName,
        String lastName,
        String surname,
        String email,
        String phone,
        String avatarKey,
        String avatarUrl,
        Role role
) {
}
