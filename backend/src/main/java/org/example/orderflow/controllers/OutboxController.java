package org.example.orderflow.controllers;

import lombok.RequiredArgsConstructor;
import org.example.orderflow.services.OutboxEventService;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/test/outbox")
@RequiredArgsConstructor
public class OutboxController {
    private final OutboxEventService outboxService;

    @PostMapping
    public String testOutbox() {

        Map<String, Object> payload = Map.of(
                "orderId", 125,
                "clientId", 10,
                "totalPrice", 1500.00
        );

        outboxService.saveEvent(
                "ORDER",
                "125",
                "ORDER_CREATED",
                payload
        );

        return "Outbox event saved";
    }
}