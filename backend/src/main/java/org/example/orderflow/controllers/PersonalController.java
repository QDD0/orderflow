package org.example.orderflow.controllers;

import org.example.orderflow.enums.Role;
import org.example.orderflow.models.Client;
import org.example.orderflow.services.ClientService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/personal")
public class PersonalController {
    private final ClientService clientService;

    public PersonalController(ClientService clientService) {
        this.clientService = clientService;
    }

    @GetMapping("")
    public List<Client> clients() {
        return clientService.clients();
    }

    @PatchMapping("/{id}/enabled")
    public Client setEnabled(@PathVariable int id, @RequestParam boolean enabled) {
        return clientService.setEnabled(id, enabled);
    }

    @PatchMapping("/{id}/role")
    public Client setRole(@PathVariable int id, @RequestParam Role role) {
        return clientService.setRole(id, role);
    }
}
