package org.example.orderflow.services;

import org.example.orderflow.dto.CustomerOrderResponse;
import org.example.orderflow.dto.OrderItemResponse;
import org.example.orderflow.models.CustomerOrder;
import org.example.orderflow.models.OrderItem;
import org.example.orderflow.models.Payment;
import org.example.orderflow.models.PhotoProduct;
import org.example.orderflow.models.Product;
import org.example.orderflow.repositories.CustomerOrderRepository;
import org.example.orderflow.repositories.OrderItemRepository;
import org.example.orderflow.repositories.PaymentRepository;
import org.example.orderflow.repositories.ProductRepository;
import org.springframework.stereotype.Service;

import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class CustomerOrderService {
    private final CustomerOrderRepository customerOrderRepository;
    private final OrderItemRepository orderItemRepository;
    private final ProductRepository productRepository;
    private final PaymentRepository paymentRepository;

    public CustomerOrderService(
            CustomerOrderRepository customerOrderRepository,
            OrderItemRepository orderItemRepository,
            ProductRepository productRepository,
            PaymentRepository paymentRepository
    ) {
        this.customerOrderRepository = customerOrderRepository;
        this.orderItemRepository = orderItemRepository;
        this.productRepository = productRepository;
        this.paymentRepository = paymentRepository;
    }

    public List<CustomerOrderResponse> findByClientId(Integer clientId) {
        List<CustomerOrder> orders =
                customerOrderRepository.findAllByIdClient_IdClientOrderByCreatedAtDesc(clientId);
        if (orders.isEmpty()) return List.of();

        List<Integer> orderIds = orders.stream().map(CustomerOrder::getIdOrder).toList();
        Map<Integer, Payment> latestPaymentByOrder = new HashMap<>();
        for (Payment payment : paymentRepository.findAllByIdOrder_IdOrderInOrderByCreatedAtDesc(orderIds)) {
            latestPaymentByOrder.putIfAbsent(payment.getIdOrder().getIdOrder(), payment);
        }
        List<OrderItem> items = orderItemRepository.findAllByOrderIdInOrderByIdOrderItemAsc(orderIds);
        List<Long> productIds = items.stream()
                .map(OrderItem::getProductId)
                .distinct()
                .toList();
        Map<Long, String> photoKeysByProductId = new HashMap<>();
        if (!productIds.isEmpty()) {
            Comparator<PhotoProduct> photoOrder = Comparator.comparing(
                    PhotoProduct::getPhotoOrder,
                    Comparator.nullsLast(Comparator.naturalOrder())
            );
            for (Product product : productRepository.findAllByIdProductIn(productIds)) {
                product.getPhotos().stream()
                        .filter(photo -> photo.getPhotoKey() != null && !photo.getPhotoKey().isBlank())
                        .min(photoOrder)
                        .ifPresent(photo -> photoKeysByProductId.put(product.getIdProduct(), photo.getPhotoKey()));
            }
        }
        Map<Integer, List<OrderItemResponse>> itemsByOrder = items.stream()
                .collect(Collectors.groupingBy(
                        OrderItem::getOrderId,
                        Collectors.mapping(
                                item -> toItemResponse(item, photoKeysByProductId.get(item.getProductId())),
                                Collectors.toList()
                        )
                ));

        return orders.stream()
                .map(order -> {
                    Payment payment = latestPaymentByOrder.get(order.getIdOrder());
                    return new CustomerOrderResponse(
                            order.getIdOrder(),
                            order.getStatus(),
                            order.getTotalPrice(),
                            order.getDeliveryCountry(),
                            order.getDeliveryCity(),
                            order.getDeliveryStreet(),
                            order.getDeliveryHouse(),
                            order.getDeliveryApartment(),
                            order.getCreatedAt(),
                            payment == null ? null : payment.getIdPayment(),
                            payment == null ? null : payment.getStatus(),
                            itemsByOrder.getOrDefault(order.getIdOrder(), List.of())
                    );
                })
                .toList();
    }

    private OrderItemResponse toItemResponse(OrderItem item, String photoKey) {
        return new OrderItemResponse(
                item.getIdOrderItem(),
                item.getProductName(),
                item.getProductSku(),
                item.getQuantity(),
                item.getPrice(),
                item.getSubtotal(),
                photoKey
        );
    }
}
