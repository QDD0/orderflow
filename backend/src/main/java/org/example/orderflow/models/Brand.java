package org.example.orderflow.models;

import jakarta.persistence.*;
import lombok.Data;

import java.util.List;

@Data
@Entity
@Table(name = "brand")
public class Brand {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idBrand;

    @Column(name = "name_brand")
    private String nameBrand;

    @OneToMany(mappedBy = "brand")
    private List<Product> productList;
}
