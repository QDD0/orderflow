package org.example.orderflow.controllers;

import jakarta.validation.Valid;
import org.example.orderflow.dto.CreateOrderRequest;
import org.example.orderflow.dto.CreatedOrderResponse;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.OrderService;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/orders")
public class OrderController {
    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CreatedOrderResponse create(
            @Valid @RequestBody CreateOrderRequest request,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        return orderService.createOrder(request, principal.getClient());
    }
}
