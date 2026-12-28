package org.example.orderflow.dto;

import tools.jackson.databind.JsonNode;

import java.util.UUID;

public record KafkaEventMessage(
        UUID eventId,
        String aggregateType,
        String aggregateId,
        String eventType,
        JsonNode payload
) {
}
