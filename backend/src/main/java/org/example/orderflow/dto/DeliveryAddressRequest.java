package org.example.orderflow.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record DeliveryAddressRequest(
        @NotBlank @Size(max = 100) String country,
        @NotBlank @Size(max = 100) String city,
        @NotBlank @Size(max = 255) String street,
        @NotBlank @Size(max = 30) String house,
        @Size(max = 30) String apartment,
        @Size(max = 20) String postalCode,
        @DecimalMin("-90.0") @DecimalMax("90.0") Double latitude,
        @DecimalMin("-180.0") @DecimalMax("180.0") Double longitude
) {
    @AssertTrue(message = "Широта и долгота должны быть переданы вместе")
    public boolean isCoordinatesValid() {
        return (latitude == null) == (longitude == null);
    }
}
