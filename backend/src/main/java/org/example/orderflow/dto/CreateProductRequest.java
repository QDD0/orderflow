
package org.example.orderflow.dto;

import org.example.orderflow.models.Brand;
import org.example.orderflow.models.Category;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Data
public class CreateProductRequest {

    private String nameProduct;
    private Brand brand;
    private Category category;
    private String description;
    private Map<String, Object> characteristic;
    private String sku;
    private BigDecimal price;
    private Integer countProduct;
    private Integer countReserved;
    private Boolean isActive;
    private List<String> photos;
}