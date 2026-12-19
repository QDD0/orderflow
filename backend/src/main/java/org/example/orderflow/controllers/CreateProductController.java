package org.example.orderflow.controllers;

import org.example.orderflow.dto.CreateProductRequest;
import org.example.orderflow.models.Product;
import org.example.orderflow.services.ProductService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("create")
public class CreateProductController {
    private final ProductService productServices;

    @Autowired
    public CreateProductController(ProductService productServices) {
        this.productServices = productServices;
    }

    @GetMapping("")
    public List<Product> productList() {
        return productServices.findAll();
    }

    @PostMapping
    public ResponseEntity<?> createProduct(@RequestBody CreateProductRequest request) {
        Product savedProduct = productServices.saveWithPhotos(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(savedProduct);
    }

    @PutMapping("/{id}")
    public Product updateProduct(@PathVariable Long id, @RequestBody CreateProductRequest product) {
        return productServices.update(id, product);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteProduct(@PathVariable Long id) {
        if (!productServices.setProductActive(id, false)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/restore")
    public ResponseEntity<Void> restoreProduct(@PathVariable Long id) {
        if (!productServices.setProductActive(id, true)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }
}