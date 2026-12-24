package org.example.orderflow.controllers;

import jakarta.validation.Valid;
import org.example.orderflow.dto.JwtResponse;
import org.example.orderflow.dto.LoginRequest;
import org.example.orderflow.dto.RegisterRequest;
import org.example.orderflow.models.Client;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.security.JwtTokenProvider;
import org.example.orderflow.services.RegisterService;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RequestMapping("/auth")
@RestController
public class AuthController {
    private final RegisterService registerService;
    private final JwtTokenProvider jwtTokenProvider;
    private final AuthenticationManager authenticationManager;

    public AuthController(RegisterService registerService, JwtTokenProvider jwtTokenProvider,
                          AuthenticationManager authenticationManager) {
        this.registerService = registerService;
        this.jwtTokenProvider = jwtTokenProvider;
        this.authenticationManager = authenticationManager;
    }

    @PostMapping("/login")
    public JwtResponse login(@Valid @RequestBody LoginRequest request) {
        return authenticate(request.email(), request.password());
    }

    @PostMapping(value = "/register", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<JwtResponse> register(@Valid @RequestBody RegisterRequest request) {
        return register(request, null);
    }

    @PostMapping(value = "/register", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<JwtResponse> registerWithAvatar(
            @Valid @RequestPart("request") RegisterRequest request,
            @RequestPart(value = "avatar", required = false) MultipartFile avatar
    ) {
        return register(request, avatar);
    }

    private ResponseEntity<JwtResponse> register(RegisterRequest request, MultipartFile avatar) {
        Client client = registerService.register(request, avatar);
        JwtResponse response = authenticate(client.getEmail(), request.password());
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    private JwtResponse authenticate(String email, String password) {
        Authentication authentication;
        try {
            authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(email, password)
            );
        } catch (AuthenticationException exception) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password", exception);
        }

        ClientDetails clientDetails = (ClientDetails) authentication.getPrincipal();
        return new JwtResponse(
                jwtTokenProvider.generateToken(authentication),
                clientDetails.getUsername(),
                clientDetails.getRole()
        );
    }
}
