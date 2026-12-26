package org.example.orderflow.repositories;

import org.example.orderflow.models.CustomerOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CustomerOrderRepository extends JpaRepository<CustomerOrder, Integer> {
    List<CustomerOrder> findAllByIdClient_IdClientOrderByCreatedAtDesc(Integer clientId);
}
