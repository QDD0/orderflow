package org.example.orderflow.dto;

import java.time.OffsetDateTime;
import java.util.List;

public record ReviewResponse(
        Integer id,
        String description,
        List<String> photoKeys,
        Short rating,
        OffsetDateTime createdAt,
        Long productId,
        String authorName
) {
}
