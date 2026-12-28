package org.example.orderflow.models;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;
import org.example.orderflow.enums.Status;
import org.hibernate.annotations.ColumnDefault;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

@Data
@Entity
@Table(name = "customer_order")
public class CustomerOrder {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idOrder;

    @Enumerated(value = EnumType.STRING)
    private Status status = Status.PENDING;

    @ColumnDefault("0")
    @Column(name = "total_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal totalPrice;

    @Column(name = "delivery_country")
    private String deliveryCountry;

    @Column(name = "delivery_city")
    private String deliveryCity;

    @Size(max = 255)
    @NotNull
    @Column(name = "delivery_street")
    private String deliveryStreet;

    @Column(name = "delivery_house")
    private String deliveryHouse;

    @Column(name = "delivery_apartment")
    private String deliveryApartment;

    @NotNull
    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at", nullable = false)
    private OffsetDateTime createdAt;

    @NotNull
    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "updated_at", nullable = false)
    private OffsetDateTime updatedAt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_client", nullable = false)
    private Client idClient;

    @OneToMany(mappedBy = "idOrder")
    @JsonIgnore
    private List<Payment> payment;

    @OneToMany(mappedBy = "idOrder")
    @JsonIgnore
    private List<StockReservation> reservations;
}
