package org.example.orderflow.security;

import org.example.orderflow.enums.Role;
import org.example.orderflow.models.Client;
import org.example.orderflow.services.B2StorageService;
import org.example.orderflow.repositories.ClientRepository;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserRequest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserService;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.OffsetDateTime;
import java.time.Duration;
import java.util.Locale;
import java.util.UUID;
import java.util.Set;

@Service
public class GoogleOAuth2UserService extends OidcUserService {
    private static final Logger logger = LoggerFactory.getLogger(GoogleOAuth2UserService.class);
    private static final int MAX_PICTURE_SIZE = 5 * 1024 * 1024;
    private static final Set<String> ALLOWED_IMAGE_TYPES = Set.of("image/png", "image/jpeg", "image/webp");

    private final ClientRepository clientRepository;
    private final PasswordEncoder passwordEncoder;
    private final B2StorageService storageService;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(3))
            .followRedirects(HttpClient.Redirect.NEVER)
            .build();

    public GoogleOAuth2UserService(
            ClientRepository clientRepository,
            PasswordEncoder passwordEncoder,
            B2StorageService storageService
    ) {
        this.clientRepository = clientRepository;
        this.passwordEncoder = passwordEncoder;
        this.storageService = storageService;
    }

    @Override
    @Transactional
    public OidcUser loadUser(OidcUserRequest userRequest) throws OAuth2AuthenticationException {
        OidcUser user = super.loadUser(userRequest);
        String email = user.getAttribute("email");
        Boolean emailVerified = user.getAttribute("email_verified");

        if (!StringUtils.hasText(email) || !Boolean.TRUE.equals(emailVerified)) {
            throw new OAuth2AuthenticationException(
                    new OAuth2Error("unverified_email"),
                    "Google did not provide a verified email address"
            );
        }

        String normalizedEmail = email.trim().toLowerCase(Locale.ROOT);
        Client client = clientRepository.findByEmailIgnoreCase(normalizedEmail).orElse(null);
        if (client == null) {
            client = new Client();
            client.setFirstName(firstNonBlank(user.getAttribute("given_name"), normalizedEmail));
            client.setLastName(firstNonBlank(user.getAttribute("family_name"), ""));
            client.setEmail(normalizedEmail);
            client.setPasswordHash(passwordEncoder.encode(UUID.randomUUID().toString()));
            client.setRole(Role.ROLE_USER);
            client.setEnabled(true);
            client.setCreatedAt(OffsetDateTime.now());
            client = clientRepository.save(client);
        }

        String pictureUrl = verifiedGooglePictureUrl(user.getAttribute("picture"));
        if (pictureUrl != null) {
            String avatarKey = cacheGooglePicture(pictureUrl);
            if (avatarKey != null) {
                client.setAvatarKey(avatarKey);
                client.setAvatarUrl(null);
                clientRepository.save(client);
            } else if (!pictureUrl.equals(client.getAvatarUrl())) {
                client.setAvatarUrl(pictureUrl);
                clientRepository.save(client);
            }
        } else if (StringUtils.hasText(user.getAttribute("picture"))) {
            logger.warn("Ignoring untrusted Google profile picture URL for {}", normalizedEmail);
        }

        return user;
    }

    private String cacheGooglePicture(String pictureUrl) {
        try {
            HttpRequest request = HttpRequest.newBuilder(URI.create(pictureUrl))
                    .timeout(Duration.ofSeconds(5))
                    .header("Accept", String.join(",", ALLOWED_IMAGE_TYPES))
                    .GET()
                    .build();
            HttpResponse<InputStream> response = httpClient.send(
                    request,
                    HttpResponse.BodyHandlers.ofInputStream()
            );
            try (InputStream body = response.body()) {
                if (response.statusCode() != 200) {
                    logger.warn("Google profile picture request returned HTTP {}", response.statusCode());
                    return null;
                }

                String contentType = response.headers()
                        .firstValue("Content-Type")
                        .map(value -> value.split(";", 2)[0].trim().toLowerCase(Locale.ROOT))
                        .orElse("");
                if (!ALLOWED_IMAGE_TYPES.contains(contentType)) {
                    logger.warn("Google profile picture has unsupported content type {}", contentType);
                    return null;
                }

                byte[] bytes = body.readNBytes(MAX_PICTURE_SIZE + 1);
                if (bytes.length > MAX_PICTURE_SIZE) {
                    logger.warn("Google profile picture exceeds the {} byte limit", MAX_PICTURE_SIZE);
                    return null;
                }
                if (bytes.length == 0) {
                    logger.warn("Google profile picture response was empty");
                    return null;
                }
                return storageService.uploadAvatarFile(bytes, contentType);
            }
        } catch (IOException e) {
            logger.warn("Could not cache Google profile picture: {}", e.getMessage());
            return null;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            logger.warn("Interrupted while caching Google profile picture");
            return null;
        }
    }

    private String verifiedGooglePictureUrl(String picture) {
        if (!StringUtils.hasText(picture)) {
            return null;
        }

        try {
            URI uri = new URI(picture);
            String host = uri.getHost();
            if (!"https".equalsIgnoreCase(uri.getScheme())
                    || uri.getUserInfo() != null
                    || host == null
                    || !(host.equals("googleusercontent.com") || host.endsWith(".googleusercontent.com"))) {
                return null;
            }
            return uri.toASCIIString();
        } catch (URISyntaxException e) {
            return null;
        }
    }

    private String firstNonBlank(String preferred, String fallback) {
        return StringUtils.hasText(preferred) ? preferred.trim() : fallback;
    }
}
