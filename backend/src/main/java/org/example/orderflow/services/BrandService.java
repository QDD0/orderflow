package org.example.orderflow.services;

import org.example.orderflow.models.Brand;
import org.example.orderflow.repositories.BrandRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class BrandService {
    private final BrandRepository brandRepository;

    @Autowired
    public BrandService(BrandRepository brandRepository) {
        this.brandRepository = brandRepository;
    }

    public List<Brand> findAll() {
        return brandRepository.findAll();
    }

    public Brand save(Brand newBrand) {
        return brandRepository.save(newBrand);
    }
}
