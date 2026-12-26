package org.example.orderflow.repositories;

import org.example.orderflow.models.Client;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface ClientRepository extends JpaRepository<Client, Integer> {
    Optional<Client> findByEmail(String email);
    Optional<Client> findByEmailIgnoreCase(String email);
    boolean existsByPhoneAndIdClientNot(String phone, Integer idClient);
}
