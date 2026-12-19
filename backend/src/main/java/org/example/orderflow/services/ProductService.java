package org.example.orderflow.services;

import org.example.orderflow.dto.CreateProductRequest;
import org.example.orderflow.models.Brand;
import org.example.orderflow.models.Category;
import org.example.orderflow.models.Product;
import org.example.orderflow.models.PhotoProduct;
import org.example.orderflow.repositories.ProductRepository;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

@Service
public class ProductService {
    private final ProductRepository productRepository;
    private final EntityManager entityManager;

    @Autowired
    public ProductService(ProductRepository productRepository, EntityManager entityManager) {
        this.productRepository = productRepository;
        this.entityManager = entityManager;
    }

    public List<Product> findAll() {
        return productRepository.findAll();
    }

    public List<Product> findActiveProducts() {
        return productRepository.findByIsActiveTrue();
    }

    public Product save(Product product) {
        return productRepository.save(product);
    }

    @Transactional
    public Product saveWithPhotos(CreateProductRequest request) {
        Product product = new Product();
        Category category = new Category();
        Brand brand = new Brand();

        product.setNameProduct(request.getNameProduct());
        product.setBrand(request.getBrand());
        product.setCategory(request.getCategory());
        product.setDescription(request.getDescription());
        product.setCharacteristic(request.getCharacteristic());
        product.setSku(request.getSku());
        product.setPrice(request.getPrice());
        product.setCountProduct(request.getCountProduct());
        product.setCountReserved(request.getCountReserved());
        product.setIsActive(request.getIsActive() != null ? request.getIsActive() : true);
        brand.setNameBrand(request.getBrand().getNameBrand());
        category.setNameCategory(request.getNameProduct());
        category.setDescriptionCategory(request.getDescription());

        if (request.getPhotos() != null) {
            int order = 1;

            for (String photoKey : request.getPhotos()) {
                PhotoProduct photo = new PhotoProduct();

                photo.setPhotoKey(photoKey);
                photo.setPhotoOrder(order++);
                photo.setProduct(product);

                product.getPhotos().add(photo);
            }
        }
        return productRepository.save(product);
    }

    public Product findById(Long id) {
        Optional<Product> optionalProduct = productRepository.findById(id);
        return optionalProduct.filter(Product::getIsActive).orElse(null);
    }

    @Transactional
    public Product update(Long id, CreateProductRequest updatedProduct) {
        Product product = productRepository.findById(id).orElseThrow(() -> new RuntimeException("not found"));

        product.setNameProduct(updatedProduct.getNameProduct());
        product.setDescription(updatedProduct.getDescription());
        product.setPrice(updatedProduct.getPrice());
        product.setSku(updatedProduct.getSku());
        product.setCharacteristic(updatedProduct.getCharacteristic());
        product.setCountProduct(updatedProduct.getCountProduct());
        product.setCountReserved(updatedProduct.getCountReserved());

        if (updatedProduct.getPhotos() != null) {
            product.getPhotos().clear();
            entityManager.flush();

            int order = 1;
            for (String photoKey : updatedProduct.getPhotos()) {
                PhotoProduct photo = new PhotoProduct();
                photo.setPhotoKey(photoKey);
                photo.setPhotoOrder(order++);
                photo.setProduct(product);
                product.getPhotos().add(photo);
            }
        }

        return product;
    }

    public boolean setProductActive(Long id, boolean isActive) {
        return productRepository.findById(id)
                .map(product -> {
                    product.setIsActive(isActive);
                    productRepository.save(product);
                    return true;
                })
                .orElse(false);
    }
}