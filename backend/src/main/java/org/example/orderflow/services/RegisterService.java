package org.example.orderflow.services;

import org.example.orderflow.dto.RegisterRequest;
import org.example.orderflow.enums.Role;
import org.example.orderflow.models.Client;
import org.example.orderflow.repositories.ClientRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.OffsetDateTime;
import java.util.Locale;

@Service
public class RegisterService {
    private final ClientRepository clientRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public RegisterService(ClientRepository clientRepository, PasswordEncoder passwordEncoder) {
        this.clientRepository = clientRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public Client register(RegisterRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (clientRepository.findByEmailIgnoreCase(email).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email is already registered");
        }

        Client client = new Client();
        client.setFirstName(request.firstName().trim());
        client.setLastName(request.lastName().trim());
        client.setSurname(request.surname() == null ? null : request.surname().trim());
        client.setEmail(email);
        client.setPasswordHash(passwordEncoder.encode(request.password()));
        client.setPhone(request.phone());
        client.setAvatarKey(request.avatarKey());
        client.setRole(Role.ROLE_USER);
        client.setEnabled(true);
        client.setCreatedAt(OffsetDateTime.now());

        return clientRepository.save(client);
    }
}
