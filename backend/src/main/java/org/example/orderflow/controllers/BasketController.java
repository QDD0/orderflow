package org.example.orderflow.controllers;

import jakarta.validation.Valid;
import org.example.orderflow.dto.DeliveryAddressRequest;
import org.example.orderflow.dto.DeliveryAddressResponse;
import org.example.orderflow.models.DeliveryAddress;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.DeliveryAddressService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/basket")
public class BasketController {
    private final DeliveryAddressService addressService;

    public BasketController(DeliveryAddressService addressService) {
        this.addressService = addressService;
    }

    @PostMapping("")
    public ResponseEntity<DeliveryAddressResponse> saveAddress(
            @Valid @RequestBody DeliveryAddressRequest request,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        DeliveryAddress address = addressService.saveAddress(request, principal.getClient());
        return ResponseEntity.status(HttpStatus.CREATED).body(toResponse(address));
    }

    private DeliveryAddressResponse toResponse(DeliveryAddress address) {
        return new DeliveryAddressResponse(
                address.getIdAddress(),
                address.getCountry(),
                address.getCity(),
                address.getStreet(),
                address.getHouse(),
                address.getApartment(),
                address.getPostalCode(),
                address.getLatitude(),
                address.getLongitude()
        );
    }
}
