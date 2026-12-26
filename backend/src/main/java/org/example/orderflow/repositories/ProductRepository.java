package org.example.orderflow.repositories;

import org.example.orderflow.models.Product;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByIsActiveTrue();

    @EntityGraph(attributePaths = "photos")
    List<Product> findAllByIdProductIn(List<Long> productIds);
}
