package org.example.orderflow.dto;

public record DeliveryAddressResponse(
        Integer idAddress,
        String country,
        String city,
        String street,
        String house,
        String apartment,
        String postalCode,
        Double latitude,
        Double longitude
) {
}
