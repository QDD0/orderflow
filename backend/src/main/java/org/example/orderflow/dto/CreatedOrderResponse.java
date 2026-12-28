package org.example.orderflow.dto;

import java.math.BigDecimal;

public record CreatedOrderResponse(
        Integer orderId,
        BigDecimal totalPrice
) {
}
