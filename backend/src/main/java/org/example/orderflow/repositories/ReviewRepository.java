package org.example.orderflow.repositories;

import org.example.orderflow.models.Review;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ReviewRepository extends JpaRepository<Review, Integer> {
    java.util.List<Review> findAllByIdProduct_IdProductOrderByCreatedAtDesc(Long productId);

    boolean existsByIdClient_IdClientAndIdProduct_IdProduct(Integer clientId, Long productId);
}
