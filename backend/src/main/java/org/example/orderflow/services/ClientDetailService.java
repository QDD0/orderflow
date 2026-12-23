package org.example.orderflow.services;

import org.example.orderflow.models.Client;
import org.example.orderflow.repositories.ClientRepository;
import org.example.orderflow.security.ClientDetails;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class ClientDetailService implements UserDetailsService {
    private final ClientRepository clientRepository;

    @Autowired
    public ClientDetailService(ClientRepository clientRepository) {
        this.clientRepository = clientRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        Client client = clientRepository.findByEmailIgnoreCase(username.trim()).orElseThrow(
                () -> new UsernameNotFoundException("User not found with email " + username)
        );

        return new ClientDetails(client);
    }

    public Client findByEmail(String email) {
        return clientRepository.findByEmailIgnoreCase(email.trim()).orElse(null);
    }
}
