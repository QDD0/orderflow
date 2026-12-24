package org.example.orderflow.services;

import org.example.orderflow.dto.RegisterRequest;
import org.example.orderflow.enums.Role;
import org.example.orderflow.models.Client;
import org.example.orderflow.repositories.ClientRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.time.OffsetDateTime;
import java.util.Locale;
import java.util.Set;

@Service
public class RegisterService {
    private static final long MAX_AVATAR_SIZE = 5 * 1024 * 1024;
    private static final Set<String> ALLOWED_AVATAR_TYPES =
            Set.of("image/png", "image/jpeg", "image/webp");

    private final ClientRepository clientRepository;
    private final PasswordEncoder passwordEncoder;
    private final B2StorageService storageService;

    @Autowired
    public RegisterService(
            ClientRepository clientRepository,
            PasswordEncoder passwordEncoder,
            B2StorageService storageService
    ) {
        this.clientRepository = clientRepository;
        this.passwordEncoder = passwordEncoder;
        this.storageService = storageService;
    }

    public Client register(RegisterRequest request) {
        return register(request, null);
    }

    public Client register(RegisterRequest request, MultipartFile avatar) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (clientRepository.findByEmailIgnoreCase(email).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email is already registered");
        }

        String avatarKey = null;
        if (avatar != null && !avatar.isEmpty()) {
            String contentType = avatar.getContentType();
            if (avatar.getSize() > MAX_AVATAR_SIZE
                    || !StringUtils.hasText(contentType)
                    || !ALLOWED_AVATAR_TYPES.contains(contentType.toLowerCase(Locale.ROOT))) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_REQUEST,
                        "Фото должно быть PNG, JPG или WEBP размером не более 5 МБ"
                );
            }
            try {
                avatarKey = storageService.uploadAvatarFile(avatar);
            } catch (IOException e) {
                throw new ResponseStatusException(
                        HttpStatus.SERVICE_UNAVAILABLE,
                        "Не удалось сохранить фото профиля",
                        e
                );
            }
        }

        Client client = new Client();
        client.setFirstName(request.firstName().trim());
        client.setLastName(request.lastName().trim());
        client.setSurname(request.surname() == null ? null : request.surname().trim());
        client.setEmail(email);
        client.setPasswordHash(passwordEncoder.encode(request.password()));
        client.setPhone(request.phone());
        client.setAvatarKey(avatarKey);
        client.setRole(Role.ROLE_USER);
        client.setEnabled(true);
        client.setCreatedAt(OffsetDateTime.now());

        return clientRepository.save(client);
    }
}
