package org.example.orderflow.controllers;

import org.example.orderflow.dto.CustomerOrderResponse;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.CustomerOrderService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/history")
public class CustomerOrderController {
    private final CustomerOrderService orderService;

    public CustomerOrderController(CustomerOrderService orderService) {
        this.orderService = orderService;
    }

    @GetMapping("")
    public List<CustomerOrderResponse> findAll(@AuthenticationPrincipal ClientDetails principal) {
        return orderService.findByClientId(principal.getClient().getIdClient());
    }
}
