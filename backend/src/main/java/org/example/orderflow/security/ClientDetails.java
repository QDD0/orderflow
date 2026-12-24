package org.example.orderflow.security;

import org.example.orderflow.enums.Role;
import org.example.orderflow.models.Client;
import org.jspecify.annotations.Nullable;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

public class ClientDetails implements UserDetails {
    private final Client client;

    public ClientDetails(Client client) {
        this.client = client;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority(client.getRole().name()));
    }

    @Override
    public @Nullable String getPassword() {
        return client.getPasswordHash();
    }

    @Override
    public String getUsername() {
        return client.getEmail();
    }

    public Role getRole() {
        return client.getRole();
    }

    public Client getClient() {
        return client;
    }

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return true;
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return Boolean.TRUE.equals(client.getEnabled());
    }
}
