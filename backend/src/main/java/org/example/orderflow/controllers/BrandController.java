package org.example.orderflow.controllers;

import org.example.orderflow.models.Brand;
import org.example.orderflow.services.BrandService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

import java.util.List;

@RestController
@RequestMapping("/brand")
public class BrandController {
    private final BrandService brandService;

    @Autowired
    public BrandController(BrandService brandService) {
        this.brandService = brandService;
    }

    @GetMapping("")
    public List<Brand> brandList() {
        return brandService.findAll();
    }

    @PostMapping("")
    public ResponseEntity<Brand> createBrand(@RequestBody Brand brand) {
        if (brand.getNameBrand() == null || brand.getNameBrand().trim().isEmpty()) {
            return ResponseEntity.badRequest().build();
        }

        brand.setNameBrand(brand.getNameBrand().trim());
        Brand savedBrand = brandService.save(brand);
        return ResponseEntity.status(HttpStatus.CREATED).body(savedBrand);
    }
}
