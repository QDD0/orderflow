package org.example.orderflow.services;

import org.example.orderflow.dto.CheckoutResponse;
import org.example.orderflow.dto.PaymentStatusResponse;
import org.example.orderflow.enums.PayMethod;
import org.example.orderflow.enums.PaymentStatus;
import org.example.orderflow.enums.ResStatus;
import org.example.orderflow.enums.Status;
import org.example.orderflow.models.CustomerOrder;
import org.example.orderflow.models.Payment;
import org.example.orderflow.models.Product;
import org.example.orderflow.models.StockReservation;
import org.example.orderflow.repositories.CustomerOrderRepository;
import org.example.orderflow.repositories.PaymentRepository;
import org.example.orderflow.repositories.ProductRepository;
import org.example.orderflow.repositories.StockReservationRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import jakarta.persistence.EntityManager;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.UUID;

import static org.springframework.http.HttpStatus.BAD_REQUEST;
import static org.springframework.http.HttpStatus.CONFLICT;
import static org.springframework.http.HttpStatus.NOT_FOUND;
import static org.springframework.http.HttpStatus.SERVICE_UNAVAILABLE;

@Service
public class PaymentService {
    private static final Logger logger = LoggerFactory.getLogger(PaymentService.class);
    private static final long WEBHOOK_TOLERANCE_SECONDS = 300;
    private static final int CHECKOUT_EXPIRY_MINUTES = 30;
    private static final String STRIPE_CHECKOUT_SESSIONS_URL = "https://api.stripe.com/v1/checkout/sessions";
    private final PaymentRepository paymentRepository;
    private final CustomerOrderRepository customerOrderRepository;
    private final StockReservationRepository stockReservationRepository;
    private final ProductRepository productRepository;
    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final EntityManager entityManager;
    private final String stripeSecretKey;
    private final String stripeWebhookSecret;
    private final String frontendUrl;
    private final String currency;

    public PaymentService(
            PaymentRepository paymentRepository,
            CustomerOrderRepository customerOrderRepository,
            StockReservationRepository stockReservationRepository,
            ProductRepository productRepository,
            ObjectMapper objectMapper,
            EntityManager entityManager,
            @Value("${stripe.secret-key:}") String stripeSecretKey,
            @Value("${stripe.webhook-secret:}") String stripeWebhookSecret,
            @Value("${app.frontend-url}") String frontendUrl,
            @Value("${stripe.currency:rub}") String currency
    ) {
        this.paymentRepository = paymentRepository;
        this.customerOrderRepository = customerOrderRepository;
        this.stockReservationRepository = stockReservationRepository;
        this.productRepository = productRepository;
        this.objectMapper = objectMapper;
        this.entityManager = entityManager;
        this.stripeSecretKey = stripeSecretKey;
        this.stripeWebhookSecret = stripeWebhookSecret;
        this.frontendUrl = frontendUrl.replaceAll("/+$", "");
        this.currency = currency.toLowerCase(java.util.Locale.ROOT);
        if (!this.currency.matches("[a-z]{3}")) {
            throw new IllegalArgumentException("Stripe currency must be a 3-letter ISO currency code");
        }
        JdkClientHttpRequestFactory requestFactory = new JdkClientHttpRequestFactory(
                HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build()
        );
        requestFactory.setReadTimeout(Duration.ofSeconds(15));
        this.restClient = RestClient.builder().requestFactory(requestFactory).build();
    }

    @Transactional
    public CheckoutResponse createCheckoutSession(Integer orderId, Integer clientId, String requestKey) {
        if (!StringUtils.hasText(stripeSecretKey)) {
            throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Платёжный сервис не настроен");
        }

        CustomerOrder order = customerOrderRepository.findByIdOrderAndClientIdForUpdate(orderId, clientId)
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Заказ не найден"));
        if (order.getStatus() != Status.PENDING) {
            throw new ResponseStatusException(CONFLICT, "Этот заказ нельзя оплатить");
        }
        if (order.getTotalPrice() == null || order.getTotalPrice().signum() <= 0) {
            throw new ResponseStatusException(BAD_REQUEST, "Сумма заказа должна быть больше нуля");
        }

        OffsetDateTime now = OffsetDateTime.now();
        List<StockReservation> reservations =
                stockReservationRepository.findAllByIdOrder_IdOrderAndResStatus(orderId, ResStatus.RESERVED);
        if (reservations.isEmpty() || reservations.stream()
                .anyMatch(reservation -> reservation.getExpiresAt() == null || !reservation.getExpiresAt().isAfter(now))) {
            throw new ResponseStatusException(CONFLICT, "Резерв товаров для этого заказа истёк");
        }

        Payment payment = null;
        if (StringUtils.hasText(requestKey)) {
            Payment keyedPayment = paymentRepository.findByIdempotencyKey(requestKey.trim()).orElse(null);
            if (keyedPayment != null) {
                if (!orderId.equals(keyedPayment.getIdOrder().getIdOrder())
                        || !clientId.equals(keyedPayment.getIdOrder().getIdClient().getIdClient())) {
                    throw new ResponseStatusException(CONFLICT, "Ключ идемпотентности уже использован");
                }
                payment = keyedPayment;
            }
        }
        if (payment == null) {
            payment = paymentRepository.findFirstByIdOrder_IdOrderOrderByCreatedAtDesc(orderId).orElse(null);
        }
        boolean startNewAttempt = payment == null;
        if (payment != null) {
            if (payment.getStatus() == PaymentStatus.PENDING && payment.getCheckoutUrl() != null) {
                JsonNode session = retrieveStripeSession(payment);
                if ("open".equals(session.path("status").asText())) {
                    if (session.path("expires_at").asLong(0) > now.toEpochSecond()
                            && currency.equalsIgnoreCase(payment.getCurrency())) {
                        return toCheckoutResponse(payment);
                    }
                    if (session.path("expires_at").asLong(0) > now.toEpochSecond()) {
                        expireStripeSession(payment);
                    }
                    markPaymentFailed(payment);
                    startNewAttempt = true;
                } else if ("expired".equals(session.path("status").asText())) {
                    markPaymentFailed(payment);
                    startNewAttempt = true;
                } else {
                    return toCheckoutResponse(payment);
                }
            }
            if (!startNewAttempt && payment.getStatus() == PaymentStatus.PENDING
                    && payment.getCreatedAt().plusMinutes(CHECKOUT_EXPIRY_MINUTES).isAfter(now)) {
                startNewAttempt = false;
            } else if (!startNewAttempt && (payment.getStatus() == PaymentStatus.FAILED
                    || (payment.getTransactionId() == null
                    && payment.getCreatedAt().plusMinutes(CHECKOUT_EXPIRY_MINUTES).isBefore(now)))) {
                markPaymentFailed(payment);
                startNewAttempt = true;
            } else if (!startNewAttempt) {
                throw new ResponseStatusException(CONFLICT, "Для этого заказа уже завершена попытка оплаты");
            }
        }

        if (startNewAttempt) {
            OffsetDateTime reservationExpiry = reservations.stream()
                    .map(StockReservation::getExpiresAt)
                    .min(OffsetDateTime::compareTo)
                    .orElseThrow(() -> new ResponseStatusException(
                            CONFLICT,
                            "Резерв товаров для заказа отсутствует"
                    ));
            if (!reservationExpiry.isAfter(now.plusMinutes(CHECKOUT_EXPIRY_MINUTES + 15L))) {
                throw new ResponseStatusException(CONFLICT, "Резерв товара скоро истечёт; сформируй заказ заново");
            }

            String idempotencyKey = StringUtils.hasText(requestKey) && payment == null
                    ? requestKey.trim()
                    : UUID.randomUUID().toString();
            if (idempotencyKey.length() > 255) {
                throw new ResponseStatusException(BAD_REQUEST, "Ключ идемпотентности слишком длинный");
            }
            if (paymentRepository.findByIdempotencyKey(idempotencyKey).isPresent()) {
                idempotencyKey = UUID.randomUUID().toString();
            }
            payment = new Payment();
            payment.setIdOrder(order);
            payment.setAmount(order.getTotalPrice());
            payment.setCurrency(currency);
            payment.setStatus(PaymentStatus.PENDING);
            payment.setPaymentMethod(PayMethod.CARD);
            payment.setIdempotencyKey(idempotencyKey);
            payment.setCreatedAt(now);
            payment.setUpdatedAt(now);
            payment = paymentRepository.saveAndFlush(payment);
        }

        long amountInMinorUnits;
        try {
            amountInMinorUnits = payment.getAmount().movePointRight(2).longValueExact();
        } catch (ArithmeticException exception) {
            throw new ResponseStatusException(BAD_REQUEST, "Сумма платежа имеет недопустимый формат", exception);
        }

        OffsetDateTime expiresAt = OffsetDateTime.now().plusMinutes(CHECKOUT_EXPIRY_MINUTES + 15L);
        LinkedMultiValueMap<String, String> form = new LinkedMultiValueMap<>();
        form.add("mode", "payment");
        form.add("success_url", frontendUrl + "/payment/return?status=success&payment_id="
                + payment.getIdPayment() + "&session_id={CHECKOUT_SESSION_ID}");
        form.add("cancel_url", frontendUrl + "/payment/return?status=cancelled&payment_id="
                + payment.getIdPayment());
        form.add("client_reference_id", String.valueOf(payment.getIdPayment()));
        form.add("expires_at", String.valueOf(expiresAt.toEpochSecond()));
        form.add("metadata[payment_id]", String.valueOf(payment.getIdPayment()));
        form.add("metadata[order_id]", String.valueOf(orderId));
        form.add("line_items[0][price_data][currency]", payment.getCurrency());
        form.add("line_items[0][price_data][unit_amount]", String.valueOf(amountInMinorUnits));
        form.add("line_items[0][price_data][product_data][name]", "Заказ №" + orderId);
        form.add("line_items[0][quantity]", "1");

        try {
            StripeCheckoutSession session = restClient.post()
                    .uri(STRIPE_CHECKOUT_SESSIONS_URL)
                    .header(HttpHeaders.AUTHORIZATION, "Basic " + Base64.getEncoder().encodeToString(
                            (stripeSecretKey + ":").getBytes(StandardCharsets.UTF_8)))
                    .header("Idempotency-Key", payment.getIdempotencyKey())
                    .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                    .body(form)
                    .retrieve()
                    .body(StripeCheckoutSession.class);
            if (session == null || !StringUtils.hasText(session.id()) || !StringUtils.hasText(session.url())) {
                logger.error("Stripe returned an incomplete checkout session for payment {}", payment.getIdPayment());
                return new CheckoutResponse(payment.getIdPayment(), payment.getStatus(), null);
            }
            URI checkoutUri = URI.create(session.url());
            if (!"https".equalsIgnoreCase(checkoutUri.getScheme())
                    || !"checkout.stripe.com".equalsIgnoreCase(checkoutUri.getHost())) {
                logger.error("Stripe returned an unexpected checkout URL for payment {}", payment.getIdPayment());
                return new CheckoutResponse(payment.getIdPayment(), payment.getStatus(), null);
            }
            payment.setTransactionId(session.id());
            payment.setCheckoutUrl(session.url());
            payment.setUpdatedAt(OffsetDateTime.now());
            paymentRepository.save(payment);
            return toCheckoutResponse(payment);
        } catch (RestClientException exception) {
            logger.warn("Stripe checkout session creation failed for payment {}", payment.getIdPayment(), exception);
            return new CheckoutResponse(payment.getIdPayment(), payment.getStatus(), null);
        } catch (IllegalArgumentException exception) {
            logger.error("Stripe returned an invalid checkout response for payment {}", payment.getIdPayment(), exception);
            return new CheckoutResponse(payment.getIdPayment(), payment.getStatus(), null);
        }
    }

    @Transactional
    public PaymentStatusResponse getPaymentStatus(Integer paymentId, Integer clientId) {
        Payment payment = paymentRepository.findByIdPaymentAndIdOrder_IdClient_IdClient(paymentId, clientId)
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Платёж не найден"));
        if (payment.getStatus() == PaymentStatus.PENDING && StringUtils.hasText(payment.getTransactionId())) {
            Integer orderId = payment.getIdOrder().getIdOrder();
            CustomerOrder order = customerOrderRepository.findByIdOrderAndClientIdForUpdate(orderId, clientId)
                    .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Заказ не найден"));
            entityManager.refresh(order);
            payment = paymentRepository.findByIdForUpdate(paymentId)
                    .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Платёж не найден"));
            entityManager.refresh(payment);

            if (payment.getStatus() == PaymentStatus.PENDING && StringUtils.hasText(payment.getTransactionId())) {
                reconcileStripeSession(payment);
            }
        }
        return new PaymentStatusResponse(
                payment.getIdPayment(),
                payment.getIdOrder().getIdOrder(),
                payment.getAmount(),
                payment.getCurrency(),
                payment.getStatus(),
                payment.getUpdatedAt()
        );
    }

    private void reconcileStripeSession(Payment payment) {
        if (!StringUtils.hasText(stripeSecretKey)) {
            return;
        }

        JsonNode session = retrieveStripeSession(payment);

        if (!payment.getTransactionId().equals(session.path("id").asText())) {
            throw new ResponseStatusException(BAD_REQUEST, "Stripe вернул другую платёжную сессию");
        }
        if ("paid".equals(session.path("payment_status").asText())) {
            validateSuccessfulSession(session, payment);
            completePayment(payment);
        } else if ("expired".equals(session.path("status").asText())) {
            markPaymentFailed(payment);
        }
    }

    private JsonNode retrieveStripeSession(Payment payment) {
        try {
            JsonNode session = restClient.get()
                    .uri(STRIPE_CHECKOUT_SESSIONS_URL + "/" + payment.getTransactionId())
                    .header(HttpHeaders.AUTHORIZATION, "Basic " + Base64.getEncoder().encodeToString(
                            (stripeSecretKey + ":").getBytes(StandardCharsets.UTF_8)))
                    .retrieve()
                    .body(JsonNode.class);
            if (session == null) {
                throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Stripe вернул пустой статус платежа");
            }
            return session;
        } catch (RestClientException exception) {
            logger.warn("Could not retrieve Stripe checkout session for payment {}", payment.getIdPayment(),
                    exception);
            throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Не удалось проверить статус оплаты в Stripe",
                    exception);
        }
    }

    private void expireStripeSession(Payment payment) {
        try {
            restClient.post()
                    .uri(STRIPE_CHECKOUT_SESSIONS_URL + "/" + payment.getTransactionId() + "/expire")
                    .header(HttpHeaders.AUTHORIZATION, "Basic " + Base64.getEncoder().encodeToString(
                            (stripeSecretKey + ":").getBytes(StandardCharsets.UTF_8)))
                    .retrieve()
                    .toBodilessEntity();
        } catch (RestClientException exception) {
            logger.warn("Could not expire outdated Stripe checkout session for payment {}", payment.getIdPayment(),
                    exception);
            throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Не удалось закрыть старую сессию оплаты",
                    exception);
        }
    }

    @Transactional
    public void handleStripeWebhook(String payload, String signatureHeader) {
        if (!StringUtils.hasText(stripeWebhookSecret)) {
            throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Webhook платёжного сервиса не настроен");
        }
        if (!isValidSignature(payload, signatureHeader)) {
            throw new ResponseStatusException(BAD_REQUEST, "Неверная подпись webhook");
        }

        JsonNode event;
        try {
            event = objectMapper.readTree(payload);
        } catch (Exception exception) {
            throw new ResponseStatusException(BAD_REQUEST, "Некорректное тело webhook", exception);
        }

        String eventType = event.path("type").asText();
        if (!List.of(
                "checkout.session.completed",
                "checkout.session.async_payment_succeeded",
                "checkout.session.expired",
                "checkout.session.async_payment_failed"
        ).contains(eventType)) {
            return;
        }
        JsonNode session = event.path("data").path("object");
        String paymentIdText = session.path("metadata").path("payment_id").asText();
        if (!StringUtils.hasText(paymentIdText)) {
            throw new ResponseStatusException(BAD_REQUEST, "В webhook отсутствует идентификатор платежа");
        }

        Integer paymentId;
        try {
            paymentId = Integer.valueOf(paymentIdText);
        } catch (NumberFormatException exception) {
            throw new ResponseStatusException(BAD_REQUEST, "Некорректный идентификатор платежа", exception);
        }

        Payment payment = paymentRepository.findById(paymentId)
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Платёж webhook не найден"));
        Integer orderId = payment.getIdOrder().getIdOrder();
        Integer clientId = payment.getIdOrder().getIdClient().getIdClient();
        CustomerOrder order = customerOrderRepository.findByIdOrderAndClientIdForUpdate(orderId, clientId)
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Заказ webhook не найден"));
        entityManager.refresh(order);
        payment = paymentRepository.findByIdForUpdate(paymentId)
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Платёж webhook не найден"));
        entityManager.refresh(payment);
        if (!StringUtils.hasText(payment.getTransactionId())
                || !payment.getTransactionId().equals(session.path("id").asText())) {
            throw new ResponseStatusException(BAD_REQUEST, "Webhook не соответствует платёжной сессии");
        }

        if ("checkout.session.completed".equals(eventType)
                || "checkout.session.async_payment_succeeded".equals(eventType)) {
            if (!"paid".equals(session.path("payment_status").asText())) {
                return;
            }
            validateSuccessfulSession(session, payment);
            completePayment(payment);
        } else if ("checkout.session.expired".equals(eventType)
                || "checkout.session.async_payment_failed".equals(eventType)) {
            markPaymentFailed(payment);
        }
    }

    private void validateSuccessfulSession(JsonNode session, Payment payment) {
        long expectedAmount = payment.getAmount().movePointRight(2).longValueExact();
        if (session.path("amount_total").asLong(-1) != expectedAmount
                || !payment.getCurrency().equalsIgnoreCase(session.path("currency").asText())) {
            throw new ResponseStatusException(BAD_REQUEST, "Сумма или валюта webhook не совпадает с заказом");
        }
    }

    private void completePayment(Payment payment) {
        if (payment.getStatus() == PaymentStatus.SUCCESS) {
            return;
        }
        if (payment.getStatus() != PaymentStatus.PENDING) {
            throw new ResponseStatusException(CONFLICT, "Оплата уже завершена с другим статусом");
        }

        CustomerOrder order = customerOrderRepository.findById(payment.getIdOrder().getIdOrder())
                .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Заказ не найден"));
        if (order.getStatus() != Status.PENDING) {
            throw new ResponseStatusException(CONFLICT, "Заказ уже закрыт");
        }

        List<StockReservation> reservations =
                stockReservationRepository.findAllByIdOrder_IdOrderAndResStatus(
                        order.getIdOrder(),
                        ResStatus.RESERVED
                );
        if (reservations.isEmpty()) {
            throw new ResponseStatusException(CONFLICT, "Резерв товаров для заказа отсутствует");
        }

        List<StockReservation> orderedReservations = new ArrayList<>(reservations);
        orderedReservations.sort((left, right) ->
                left.getIdProduct().getIdProduct().compareTo(right.getIdProduct().getIdProduct()));
        for (StockReservation reservation : orderedReservations) {
            Product product = productRepository.findByIdForUpdate(reservation.getIdProduct().getIdProduct())
                    .orElseThrow(() -> new ResponseStatusException(NOT_FOUND, "Товар заказа не найден"));
            if (product.getCountReserved() < reservation.getQuantity()
                    || product.getCountProduct() < reservation.getQuantity()) {
                throw new ResponseStatusException(CONFLICT, "Остаток товара не совпадает с резервом");
            }
            product.setCountReserved(product.getCountReserved() - reservation.getQuantity());
            product.setCountProduct(product.getCountProduct() - reservation.getQuantity());
            productRepository.save(product);
            reservation.setResStatus(ResStatus.CONFIRMED);
            stockReservationRepository.save(reservation);
        }

        payment.setStatus(PaymentStatus.SUCCESS);
        payment.setUpdatedAt(OffsetDateTime.now());
        order.setStatus(Status.CONFIRMED);
        order.setUpdatedAt(OffsetDateTime.now());
        paymentRepository.save(payment);
        customerOrderRepository.save(order);
    }

    private void markPaymentFailed(Payment payment) {
        if (payment.getStatus() != PaymentStatus.PENDING) {
            return;
        }
        payment.setStatus(PaymentStatus.FAILED);
        payment.setUpdatedAt(OffsetDateTime.now());
        paymentRepository.save(payment);
    }

    private boolean isValidSignature(String payload, String signatureHeader) {
        if (!StringUtils.hasText(signatureHeader)) {
            return false;
        }

        String timestamp = null;
        List<String> signatures = new ArrayList<>();
        for (String part : signatureHeader.split(",")) {
            String[] pair = part.trim().split("=", 2);
            if (pair.length != 2) {
                continue;
            }
            if ("t".equals(pair[0])) {
                timestamp = pair[1];
            } else if ("v1".equals(pair[0])) {
                signatures.add(pair[1]);
            }
        }
        if (timestamp == null || signatures.isEmpty()) {
            return false;
        }

        long timestampSeconds;
        try {
            timestampSeconds = Long.parseLong(timestamp);
        } catch (NumberFormatException exception) {
            return false;
        }
        long now = Instant.now().getEpochSecond();
        if (timestampSeconds < now - WEBHOOK_TOLERANCE_SECONDS
                || timestampSeconds > now + WEBHOOK_TOLERANCE_SECONDS) {
            return false;
        }

        String signedPayload = timestamp + "." + payload;
        String expectedSignature;
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(stripeWebhookSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            expectedSignature = toHex(mac.doFinal(signedPayload.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception exception) {
            throw new ResponseStatusException(SERVICE_UNAVAILABLE, "Не удалось проверить подпись webhook", exception);
        }

        byte[] expected = expectedSignature.getBytes(StandardCharsets.US_ASCII);
        return signatures.stream().anyMatch(signature ->
                MessageDigest.isEqual(expected, signature.getBytes(StandardCharsets.US_ASCII)));
    }

    private String toHex(byte[] bytes) {
        StringBuilder result = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) {
            result.append(String.format("%02x", value & 0xff));
        }
        return result.toString();
    }

    private CheckoutResponse toCheckoutResponse(Payment payment) {
        return new CheckoutResponse(payment.getIdPayment(), payment.getStatus(), payment.getCheckoutUrl());
    }

    private record StripeCheckoutSession(String id, String url) {
    }
}
