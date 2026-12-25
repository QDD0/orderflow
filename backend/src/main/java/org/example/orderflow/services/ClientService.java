package org.example.orderflow.services;

import org.example.orderflow.models.Client;
import org.example.orderflow.models.PhotoProduct;
import org.example.orderflow.repositories.ClientRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class ClientService {
    private final ClientRepository clientRepository;

    @Autowired
    public ClientService(ClientRepository clientRepository) {
        this.clientRepository = clientRepository;
    }

    public Optional<Client> findByEmail(String email) {
        return clientRepository.findByEmail(email);
    }

    public List<Client> clients() {
        return clientRepository.findAll();
    }

    public Client save(Client client) {
        return clientRepository.save(client);
    }

    public Client findById(int id) {
        Optional<Client> client = clientRepository.findById(id);
        return client.orElse(null);
    }

    public Client update(int id, Client updatedClient) {
        Client existedClient = clientRepository.findById(id).orElseThrow(() -> new RuntimeException("Client not found"));

        existedClient.setFirstName(updatedClient.getFirstName());
        existedClient.setLastName(updatedClient.getLastName());
        existedClient.setSurname(updatedClient.getSurname());
        existedClient.setEmail(updatedClient.getEmail());
        existedClient.setRole(updatedClient.getRole());
        existedClient.setEnabled(updatedClient.getEnabled());
        existedClient.setAvatarKey(updatedClient.getAvatarKey());
        existedClient.setAvatarUrl(updatedClient.getAvatarUrl());

        return clientRepository.save(existedClient);
    }

    public Client setEnabled(int id, boolean enabled) {
        Client client = clientRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Client not found"));
        client.setEnabled(enabled);
        return clientRepository.save(client);
    }

    public void delete(int id) {
        clientRepository.deleteById(id);
    }
}
