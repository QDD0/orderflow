package org.example.orderflow.controllers;

import jakarta.validation.Valid;
import org.example.orderflow.dto.ProfileResponse;
import org.example.orderflow.dto.ProfileUpdateRequest;
import org.example.orderflow.models.Client;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.ClientService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/profile")
public class ProfileController {
    private final ClientService clientService;

    public ProfileController(ClientService clientService) {
        this.clientService = clientService;
    }

    @GetMapping("")
    public ProfileResponse getProfile(@AuthenticationPrincipal ClientDetails principal) {
        return toProfileResponse(principal.getClient());
    }

    @PutMapping("")
    public ProfileResponse updateProfile(
            @AuthenticationPrincipal ClientDetails principal,
            @Valid @RequestBody ProfileUpdateRequest request
    ) {
        Client client = clientService.updateProfile(
                principal.getClient().getIdClient(),
                request.firstName(),
                request.lastName(),
                request.surname(),
                request.phone()
        );
        return toProfileResponse(client);
    }

    private ProfileResponse toProfileResponse(Client client) {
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
