package org.example.orderflow.repositories;

import org.example.orderflow.models.OrderItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface OrderItemRepository extends JpaRepository<OrderItem, Integer> {
    List<OrderItem> findAllByOrderIdInOrderByIdOrderItemAsc(List<Integer> orderIds);
}
