package org.example.orderflow.controllers;

import org.example.orderflow.dto.CreateProductRequest;
import org.example.orderflow.models.Product;
import org.example.orderflow.repositories.ProductRepository;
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
    private final ProductRepository productRepository;

    @Autowired
    public CreateProductController(ProductService productServices, ProductRepository productRepository) {
        this.productServices = productServices;
        this.productRepository = productRepository;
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
    public Product updateProduct(@PathVariable Integer id, @RequestBody Product product) {
        return productServices.update(id, product);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteProduct(@PathVariable Integer id) {
        if (!productRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        productRepository.deleteById(id);
        return ResponseEntity.ok().build();
    }
}