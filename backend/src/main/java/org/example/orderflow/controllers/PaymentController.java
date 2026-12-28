package org.example.orderflow.controllers;

import org.example.orderflow.dto.CheckoutResponse;
import org.example.orderflow.dto.PaymentStatusResponse;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.PaymentService;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import static org.springframework.http.HttpStatus.BAD_GATEWAY;

@RestController
@RequestMapping("/payments")
public class PaymentController {
    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @PostMapping("/orders/{orderId}/checkout")
    public CheckoutResponse createCheckout(
            @PathVariable Integer orderId,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        CheckoutResponse response = paymentService.createCheckoutSession(
                orderId,
                principal.getClient().getIdClient(),
                idempotencyKey
        );
        if (response.checkoutUrl() == null) {
            throw new ResponseStatusException(BAD_GATEWAY, "Не удалось создать платёжную сессию Stripe");
        }
        return response;
    }

    @GetMapping("/{paymentId}")
    public PaymentStatusResponse getStatus(
            @PathVariable Integer paymentId,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        return paymentService.getPaymentStatus(paymentId, principal.getClient().getIdClient());
    }

    @PostMapping("/webhook")
    public void handleWebhook(
            @RequestBody String payload,
            @RequestHeader(value = "Stripe-Signature", required = false) String signature
    ) {
        if (signature == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Отсутствует подпись Stripe");
        }
        paymentService.handleStripeWebhook(payload, signature);
    }
}
