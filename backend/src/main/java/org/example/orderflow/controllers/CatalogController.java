package org.example.orderflow.controllers;

import org.example.orderflow.models.Product;
import org.example.orderflow.services.ProductService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("catalog")
public class CatalogController {
    private final ProductService productService;

    @Autowired
    public CatalogController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("")
    public List<Product> productCatalog() {
        return productService.findAll();
    }

    @GetMapping("/product/{id}")
    public Product getById(@PathVariable("id") Integer id) {
        return productService.findById(id);
    }
}
