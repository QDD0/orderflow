package org.example.orderflow.dto;

import org.example.orderflow.enums.Status;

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
        List<OrderItemResponse> items
) {
}
