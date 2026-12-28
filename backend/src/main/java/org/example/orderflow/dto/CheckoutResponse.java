package org.example.orderflow.dto;

import org.example.orderflow.enums.PaymentStatus;

public record CheckoutResponse(
        Integer paymentId,
        PaymentStatus status,
        String checkoutUrl
) {
}
