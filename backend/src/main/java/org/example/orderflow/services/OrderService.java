package org.example.orderflow.services;

import org.example.orderflow.dto.CreateOrderRequest;
import org.example.orderflow.dto.CreatedOrderResponse;
import org.example.orderflow.dto.OrderLineRequest;
import org.example.orderflow.enums.ResStatus;
import org.example.orderflow.enums.PaymentStatus;
import org.example.orderflow.enums.Status;
import org.example.orderflow.models.Client;
import org.example.orderflow.models.CustomerOrder;
import org.example.orderflow.models.OrderItem;
import org.example.orderflow.models.Payment;
import org.example.orderflow.models.Product;
import org.example.orderflow.models.StockReservation;
import org.example.orderflow.repositories.CustomerOrderRepository;
import org.example.orderflow.repositories.OrderItemRepository;
import org.example.orderflow.repositories.PaymentRepository;
import org.example.orderflow.repositories.ProductRepository;
import org.example.orderflow.repositories.StockReservationRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import jakarta.persistence.EntityManager;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class OrderService {
    private static final int RESERVATION_HOURS = 24;

    private final CustomerOrderRepository customerOrderRepository;
    private final OrderItemRepository orderItemRepository;
    private final ProductRepository productRepository;
    private final StockReservationRepository stockReservationRepository;
    private final PaymentRepository paymentRepository;
    private final EntityManager entityManager;
    private final OutboxEventService outboxEventService;

    public OrderService(
            CustomerOrderRepository customerOrderRepository,
            OrderItemRepository orderItemRepository,
            ProductRepository productRepository,
            StockReservationRepository stockReservationRepository,
            PaymentRepository paymentRepository,
            EntityManager entityManager,
            OutboxEventService outboxEventService
    ) {
        this.customerOrderRepository = customerOrderRepository;
        this.orderItemRepository = orderItemRepository;
        this.productRepository = productRepository;
        this.stockReservationRepository = stockReservationRepository;
        this.paymentRepository = paymentRepository;
        this.entityManager = entityManager;
        this.outboxEventService = outboxEventService;
    }

    @Transactional
    public CreatedOrderResponse createOrder(CreateOrderRequest request, Client client) {
        Map<Long, Integer> quantitiesByProduct = new HashMap<>();
        for (OrderLineRequest item : request.items()) {
            if (quantitiesByProduct.putIfAbsent(item.productId(), item.quantity()) != null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "В заказе есть повторяющиеся товары");
            }
        }

        OffsetDateTime now = OffsetDateTime.now();
        CustomerOrder order = new CustomerOrder();
        order.setIdClient(client);
        order.setStatus(Status.PENDING);
        order.setTotalPrice(BigDecimal.ZERO);
        order.setDeliveryCountry(request.deliveryAddress().country().trim());
        order.setDeliveryCity(request.deliveryAddress().city().trim());
        order.setDeliveryStreet(request.deliveryAddress().street().trim());
        order.setDeliveryHouse(request.deliveryAddress().house().trim());
        order.setDeliveryApartment(trimToNull(request.deliveryAddress().apartment()));
        order.setCreatedAt(now);
        order.setUpdatedAt(now);
        order = customerOrderRepository.saveAndFlush(order);

        BigDecimal total = BigDecimal.ZERO;
        OffsetDateTime expiresAt = now.plusHours(RESERVATION_HOURS);
        for (Long productId : quantitiesByProduct.keySet().stream().sorted().toList()) {
            int quantity = quantitiesByProduct.get(productId);
            Product product = productRepository.findByIdForUpdate(productId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Товар не найден"));

            if (!Boolean.TRUE.equals(product.getIsActive())) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Товар больше не доступен");
            }
            if (product.getCountProduct() - product.getCountReserved() < quantity) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Недостаточно товара на складе");
            }
            if (product.getPrice() == null || product.getPrice().signum() <= 0) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "У товара некорректная цена");
            }

            BigDecimal itemTotal = product.getPrice().multiply(BigDecimal.valueOf(quantity));
            total = total.add(itemTotal);

            product.setCountReserved(product.getCountReserved() + quantity);
            productRepository.save(product);

            OrderItem orderItem = new OrderItem();
            orderItem.setOrderId(order.getIdOrder());
            orderItem.setProductId(product.getIdProduct());
            orderItem.setProductName(product.getNameProduct());
            orderItem.setProductSku(product.getSku());
            orderItem.setQuantity(quantity);
            orderItem.setPrice(product.getPrice());
            orderItemRepository.save(orderItem);

            StockReservation reservation = new StockReservation();
            reservation.setIdOrder(order);
            reservation.setIdProduct(product);
            reservation.setQuantity(quantity);
            reservation.setResStatus(ResStatus.RESERVED);
            reservation.setExpiresAt(expiresAt);
            reservation.setCreatedAt(now);
            stockReservationRepository.save(reservation);
        }

        total = total.setScale(2, RoundingMode.UNNECESSARY);
        if (total.precision() > 12) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Сумма заказа превышает допустимый предел");
        }
        order.setTotalPrice(total);
        customerOrderRepository.save(order);
        outboxEventService.saveEvent(
                "ORDER",
                order.getIdOrder().toString(),
                "ORDER_CREATED",
                Map.of(
                        "orderId", order.getIdOrder(),
                        "clientId", client.getIdClient(),
                        "totalPrice", total
                )
        );

        return new CreatedOrderResponse(order.getIdOrder(), total);
    }

    @Scheduled(fixedDelay = 60_000)
    @Transactional
    public void expireReservations() {
        List<StockReservation> expired = stockReservationRepository.findAllByResStatusAndExpiresAtBefore(
                ResStatus.RESERVED,
                OffsetDateTime.now()
        );
        List<Integer> orderIds = expired.stream()
                .map(reservation -> reservation.getIdOrder().getIdOrder())
                .distinct()
                .sorted()
                .toList();

        for (Integer orderId : orderIds) {
            CustomerOrder order = customerOrderRepository.findByIdOrderForUpdate(orderId).orElse(null);
            if (order == null || order.getStatus() != Status.PENDING) {
                continue;
            }
            entityManager.refresh(order);
            if (order.getStatus() != Status.PENDING) {
                continue;
            }

            List<StockReservation> orderReservations =
                    stockReservationRepository.findAllByIdOrder_IdOrderAndResStatusAndExpiresAtBefore(
                            orderId,
                            ResStatus.RESERVED,
                            OffsetDateTime.now()
                    );
            if (orderReservations.isEmpty()) {
                continue;
            }
            orderReservations.sort((left, right) ->
                    left.getIdProduct().getIdProduct().compareTo(right.getIdProduct().getIdProduct()));
            Payment payment = paymentRepository.findFirstByIdOrder_IdOrderOrderByCreatedAtDesc(orderId).orElse(null);

            for (StockReservation reservation : orderReservations) {
                Product product = productRepository.findByIdForUpdate(reservation.getIdProduct().getIdProduct())
                        .orElseThrow(() -> new ResponseStatusException(
                                HttpStatus.NOT_FOUND,
                                "Товар резерва не найден"
                        ));
                if (product.getCountReserved() < reservation.getQuantity()) {
                    throw new ResponseStatusException(HttpStatus.CONFLICT, "Остаток товара не совпадает с резервом");
                }

                product.setCountReserved(product.getCountReserved() - reservation.getQuantity());
                productRepository.save(product);
                reservation.setResStatus(ResStatus.EXPIRED);
                stockReservationRepository.save(reservation);
            }

            order.setStatus(Status.CANCELLED);
            order.setUpdatedAt(OffsetDateTime.now());
            customerOrderRepository.save(order);
            if (payment != null && payment.getStatus() == PaymentStatus.PENDING) {
                payment.setStatus(PaymentStatus.FAILED);
                payment.setUpdatedAt(OffsetDateTime.now());
                paymentRepository.save(payment);
            }
        }
    }

    private String trimToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
