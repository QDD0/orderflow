package org.example.orderflow.models;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import org.example.orderflow.enums.Role;
import org.hibernate.annotations.ColumnDefault;

import java.time.OffsetDateTime;
import java.util.List;

@Data
@Entity
@Table(name = "client")
public class Client {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idClient;

    @Column(name = "first_name")
    private String firstName;

    @Column(name = "last_name")
    private String lastName;

    @Column(name = "surname")
    private String surname;

    @Column(name = "email")
    private String email;

    @JsonIgnore
    @Column(name = "password_hash")
    private String passwordHash;

    @Column(name = "phone")
    private String phone;

    @Enumerated(EnumType.STRING)
    private Role role;

    @Column(name = "avatar_key", length = Integer.MAX_VALUE)
    private String avatarKey;

    @Column(name = "avatar_url", length = 2048)
    private String avatarUrl;

    @NotNull
    @ColumnDefault("true")
    @Column(name = "enabled", nullable = false)
    private Boolean enabled;

    @NotNull
    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at", nullable = false)
    private OffsetDateTime createdAt;

    @OneToMany(mappedBy = "idClient", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<Review> reviewList;

    @OneToMany(mappedBy = "idClient", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<CustomerOrder> customerOrders;

    @OneToMany(mappedBy = "idClient", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<DeliveryAddress> addresses;
}
