package org.example.orderflow.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;

public record CreateOrderRequest(
        @NotNull @Valid DeliveryAddressRequest deliveryAddress,
        @NotEmpty @Size(max = 50) List<@NotNull @Valid OrderLineRequest> items
) {
}
