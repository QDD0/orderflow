package org.example.orderflow.repositories;

import org.example.orderflow.models.CustomerOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;

@Repository
public interface CustomerOrderRepository extends JpaRepository<CustomerOrder, Integer> {
    List<CustomerOrder> findAllByIdClient_IdClientOrderByCreatedAtDesc(Integer clientId);

    Optional<CustomerOrder> findByIdOrderAndIdClient_IdClient(Integer orderId, Integer clientId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select o from CustomerOrder o where o.idOrder = :orderId and o.idClient.idClient = :clientId")
    Optional<CustomerOrder> findByIdOrderAndClientIdForUpdate(
            @Param("orderId") Integer orderId,
            @Param("clientId") Integer clientId
    );

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select o from CustomerOrder o where o.idOrder = :orderId")
    Optional<CustomerOrder> findByIdOrderForUpdate(@Param("orderId") Integer orderId);
}
