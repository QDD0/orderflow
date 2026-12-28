package org.example.orderflow.repositories;

import org.example.orderflow.enums.ResStatus;
import org.example.orderflow.models.StockReservation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface StockReservationRepository extends JpaRepository<StockReservation, Integer> {
    List<StockReservation> findAllByIdOrder_IdOrderAndResStatus(Integer orderId, ResStatus resStatus);

    List<StockReservation> findAllByResStatusAndExpiresAtBefore(ResStatus resStatus, java.time.OffsetDateTime expiresAt);

    List<StockReservation> findAllByIdOrder_IdOrderAndResStatusAndExpiresAtBefore(
            Integer orderId,
            ResStatus resStatus,
            java.time.OffsetDateTime expiresAt
    );
}
