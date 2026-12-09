package org.example.orderflow.controllers;

import org.example.orderflow.models.Product;
import org.example.orderflow.services.ProductServices;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("")
public class MainPage {
    private ProductServices productServices;

    @Autowired
    public MainPage(ProductServices productServices) {
        this.productServices = productServices;
    }

    @GetMapping
    public List<Product> productList() {
        return productServices.findAll();
    }

    @GetMapping("/catalog")
    public List<Product> productCatalog() {
        return productServices.findAll();
    }
}
