package org.example.orderflow.controllers;

import org.example.orderflow.dto.ProfileResponse;
import org.example.orderflow.models.Client;
import org.example.orderflow.security.ClientDetails;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/profile")
public class ProfileController {

    @GetMapping("")
    public ProfileResponse getProfile(@AuthenticationPrincipal ClientDetails principal) {
        Client client = principal.getClient();
        return new ProfileResponse(
                client.getIdClient(),
                client.getFirstName(),
                client.getLastName(),
                client.getSurname(),
                client.getEmail(),
                client.getPhone(),
                client.getAvatarKey(),
                client.getAvatarUrl(),
                client.getRole()
        );
    }

}
