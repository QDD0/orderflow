package org.example.orderflow.repositories;

import org.example.orderflow.models.PhotoProduct;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PhotoProductRepository extends JpaRepository<PhotoProduct, Integer> {
}
