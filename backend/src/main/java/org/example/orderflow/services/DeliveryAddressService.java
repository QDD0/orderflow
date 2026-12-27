package org.example.orderflow.services;

import org.example.orderflow.dto.DeliveryAddressRequest;
import org.example.orderflow.models.Client;
import org.example.orderflow.models.DeliveryAddress;
import org.example.orderflow.repositories.DeliveryAddressRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DeliveryAddressService {
    private final DeliveryAddressRepository deliveryAddressRepository;

    public DeliveryAddressService(DeliveryAddressRepository deliveryAddressRepository) {
        this.deliveryAddressRepository = deliveryAddressRepository;
    }

    @Transactional
    public DeliveryAddress saveAddress(DeliveryAddressRequest request, Client client) {
        DeliveryAddress address = new DeliveryAddress();
        address.setDeliveryType("HOME");
        address.setCountry(request.country().trim());
        address.setCity(request.city().trim());
        address.setStreet(request.street().trim());
        address.setHouse(request.house().trim());
        address.setApartment(trimToNull(request.apartment()));
        address.setPostalCode(trimToNull(request.postalCode()));
        address.setLatitude(request.latitude());
        address.setLongitude(request.longitude());
        address.setIsDefault(false);
        address.setIdClient(client);
        return deliveryAddressRepository.save(address);
    }

    private String trimToNull(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        return value.trim();
    }
}
