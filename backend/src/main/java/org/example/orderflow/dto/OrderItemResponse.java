package org.example.orderflow.dto;

import java.math.BigDecimal;

public record OrderItemResponse(
        Integer id,
        String productName,
        String productSku,
        Integer quantity,
        BigDecimal price,
        BigDecimal subtotal,
        String photoKey
) {
}
