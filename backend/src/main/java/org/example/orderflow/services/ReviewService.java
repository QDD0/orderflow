package org.example.orderflow.services;

import org.example.orderflow.dto.CreateReviewRequest;
import org.example.orderflow.dto.ReviewResponse;
import org.example.orderflow.models.Client;
import org.example.orderflow.models.Product;
import org.example.orderflow.models.Review;
import org.example.orderflow.models.ReviewPhoto;
import org.example.orderflow.repositories.ProductRepository;
import org.example.orderflow.repositories.ReviewRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.stream.Stream;

@Service
public class ReviewService {
    private static final long MAX_PHOTO_SIZE = 5 * 1024 * 1024;
    private static final Set<String> ALLOWED_PHOTO_TYPES =
            Set.of("image/png", "image/jpeg", "image/webp");

    private final ReviewRepository reviewRepository;
    private final ProductRepository productRepository;
    private final B2StorageService storageService;

    public ReviewService(
            ReviewRepository reviewRepository,
            ProductRepository productRepository,
            B2StorageService storageService
    ) {
        this.reviewRepository = reviewRepository;
        this.productRepository = productRepository;
        this.storageService = storageService;
    }

    @Transactional(readOnly = true)
    public List<ReviewResponse> findByProductId(Long productId) {
        return reviewRepository.findAllByIdProduct_IdProductOrderByCreatedAtDesc(productId)
                .stream()
                .map(review -> new ReviewResponse(
                        review.getIdReview(),
                        review.getDescriptionReview(),
                        photoKeys(review),
                        review.getRating(),
                        review.getCreatedAt(),
                        review.getIdProduct().getIdProduct(),
                        authorName(review)
                ))
                .toList();
    }

    @Transactional(readOnly = true)
    public boolean hasReviewed(Long productId, Client client) {
        return reviewRepository.existsByIdClient_IdClientAndIdProduct_IdProduct(
                client.getIdClient(),
                productId
        );
    }

    @Transactional
    public ReviewResponse create(
            Long productId,
            CreateReviewRequest request,
            List<MultipartFile> photos,
            Client client
    ) {
        if (hasReviewed(productId, client)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Вы уже оставили отзыв на этот товар"
            );
        }

        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Товар не найден"));

        List<MultipartFile> validPhotos = new ArrayList<>();
        if (photos != null) {
            for (MultipartFile photo : photos) {
                if (photo.isEmpty()) {
                    continue;
                }

                String contentType = photo.getContentType();
                if (photo.getSize() > MAX_PHOTO_SIZE
                        || !StringUtils.hasText(contentType)
                        || !ALLOWED_PHOTO_TYPES.contains(contentType.toLowerCase(Locale.ROOT))) {
                    throw new ResponseStatusException(
                            HttpStatus.BAD_REQUEST,
                            "Каждое фото должно быть PNG, JPG или WEBP размером не более 5 МБ"
                    );
                }
                validPhotos.add(photo);
            }
        }

        List<String> photoKeys = new ArrayList<>();
        for (MultipartFile photo : validPhotos) {
            try {
                photoKeys.add(storageService.uploadReviewFile(photo));
            } catch (IOException e) {
                throw new ResponseStatusException(
                        HttpStatus.SERVICE_UNAVAILABLE,
                        "Не удалось сохранить фото отзыва",
                        e
                );
            }
        }

        Review review = new Review();
        review.setDescriptionReview(request.description().trim());
        review.setRating(request.rating());
        review.setPhotoKey(photoKeys.isEmpty() ? null : photoKeys.get(0));
        review.setCreatedAt(OffsetDateTime.now());
        review.setIdClient(client);
        review.setIdProduct(product);
        for (String photoKey : photoKeys) {
            ReviewPhoto reviewPhoto = new ReviewPhoto();
            reviewPhoto.setPhotoKey(photoKey);
            reviewPhoto.setReview(review);
            review.getPhotos().add(reviewPhoto);
        }
        review = reviewRepository.save(review);

        return new ReviewResponse(
                review.getIdReview(),
                review.getDescriptionReview(),
                photoKeys(review),
                review.getRating(),
                review.getCreatedAt(),
                product.getIdProduct(),
                authorName(review)
        );
    }

    public boolean delete(int id) {
        var review = reviewRepository.findById(id);
        if (review.isEmpty()) {
            return false;
        }

        reviewRepository.delete(review.get());
        return true;
    }

    private String authorName(Review review) {
        var client = review.getIdClient();
        return java.util.stream.Stream.of(client.getFirstName(), client.getLastName(), client.getSurname())
                .filter(name -> name != null && !name.isBlank())
                .collect(java.util.stream.Collectors.joining(" "));
    }

    private List<String> photoKeys(Review review) {
        Stream<String> savedPhotos = review.getPhotos().stream().map(ReviewPhoto::getPhotoKey);
        if (review.getPhotoKey() == null
                || review.getPhotos().stream().anyMatch(photo -> review.getPhotoKey().equals(photo.getPhotoKey()))) {
            return savedPhotos.toList();
        }

        return Stream.concat(Stream.of(review.getPhotoKey()), savedPhotos).toList();
    }
}
