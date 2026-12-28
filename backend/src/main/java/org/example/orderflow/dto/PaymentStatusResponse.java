package org.example.orderflow.dto;

import org.example.orderflow.enums.PaymentStatus;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

public record PaymentStatusResponse(
        Integer paymentId,
        Integer orderId,
        BigDecimal amount,
        String currency,
        PaymentStatus status,
        OffsetDateTime updatedAt
) {
}
