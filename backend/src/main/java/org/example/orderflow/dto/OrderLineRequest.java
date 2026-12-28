package org.example.orderflow.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

public record OrderLineRequest(
        @NotNull @Positive Long productId,
        @NotNull @Positive Integer quantity
) {
}
