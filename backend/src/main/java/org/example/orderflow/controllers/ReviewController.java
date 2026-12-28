package org.example.orderflow.controllers;

import jakarta.validation.Valid;
import org.example.orderflow.dto.CreateReviewRequest;
import org.example.orderflow.dto.ReviewResponse;
import org.example.orderflow.security.ClientDetails;
import org.example.orderflow.services.ReviewService;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("review")
public class ReviewController {
    private final ReviewService reviewService;

    public ReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @GetMapping("")
    public List<ReviewResponse> listReview(@RequestParam Long productId) {
        return reviewService.findByProductId(productId);
    }

    @GetMapping("/has-reviewed")
    public boolean hasReviewed(
            @RequestParam Long productId,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        return reviewService.hasReviewed(productId, principal.getClient());
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ReviewResponse> create(
            @RequestParam Long productId,
            @Valid @RequestPart("request") CreateReviewRequest request,
            @RequestPart(value = "photos", required = false) List<MultipartFile> photos,
            @AuthenticationPrincipal ClientDetails principal
    ) {
        ReviewResponse response = reviewService.create(
                productId,
                request,
                photos,
                principal.getClient()
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable int id) {
        if (!reviewService.delete(id)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }
}
