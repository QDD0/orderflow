package org.example.orderflow.repositories;

import org.example.orderflow.models.Payment;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;

@Repository
public interface PaymentRepository extends JpaRepository<Payment, Integer> {
    Optional<Payment> findByIdempotencyKey(String idempotencyKey);

    Optional<Payment> findFirstByIdOrder_IdOrderOrderByCreatedAtDesc(Integer orderId);

    Optional<Payment> findByIdPaymentAndIdOrder_IdClient_IdClient(Integer paymentId, Integer clientId);

    @EntityGraph(attributePaths = "idOrder")
    List<Payment> findAllByIdOrder_IdOrderInOrderByCreatedAtDesc(List<Integer> orderIds);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from Payment p where p.idPayment = :paymentId")
    Optional<Payment> findByIdForUpdate(@Param("paymentId") Integer paymentId);
}
