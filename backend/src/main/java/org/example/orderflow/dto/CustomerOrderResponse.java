package org.example.orderflow.dto;

import org.example.orderflow.enums.Status;
import org.example.orderflow.enums.PaymentStatus;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

public record CustomerOrderResponse(
        Integer id,
        Status status,
        BigDecimal totalPrice,
        String deliveryCountry,
        String deliveryCity,
        String deliveryStreet,
        String deliveryHouse,
        String deliveryApartment,
        OffsetDateTime createdAt,
        Integer paymentId,
        PaymentStatus paymentStatus,
        List<OrderItemResponse> items
) {
}
