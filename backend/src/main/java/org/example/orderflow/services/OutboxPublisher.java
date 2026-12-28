package org.example.orderflow.services;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.example.orderflow.dto.KafkaEventMessage;
import org.example.orderflow.models.OutboxEvent;
import org.example.orderflow.repositories.OutboxEventRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.kafka.support.SendResult;
import tools.jackson.databind.ObjectMapper;

import java.time.OffsetDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@Service
@RequiredArgsConstructor
@Slf4j
public class OutboxPublisher {
    private final OutboxEventRepository outboxEventRepository;
    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ObjectMapper objectMapper;

    @Value("${app.kafka.topic.order-events}")
    private String topic;

    @Scheduled(fixedDelay = 1000)
    @Transactional
    public void publishEvents() {
        List<OutboxEvent> events = outboxEventRepository.findTop100ByStatusOrderByCreatedAtAsc("NEW");
        Map<OutboxEvent, CompletableFuture<SendResult<String, String>>> pending = new LinkedHashMap<>();

        for (OutboxEvent event : events) {
            try {
                KafkaEventMessage message = new KafkaEventMessage(
                        event.getIdEvent(),
                        event.getAggregateType(),
                        event.getAggregateId(),
                        event.getEventType(),
                        objectMapper.readTree(event.getPayload())
                );
                String value = objectMapper.writeValueAsString(message);
                pending.put(event, kafkaTemplate.send(topic, event.getAggregateId(), value));
            } catch (Exception e) {
                markFailed(event, e);
            }
        }

        long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(10);
        for (Map.Entry<OutboxEvent, CompletableFuture<SendResult<String, String>>> entry : pending.entrySet()) {
            try {
                long remaining = deadline - System.nanoTime();
                if (remaining <= 0) {
                    throw new java.util.concurrent.TimeoutException("Kafka batch publish timed out");
                }
                entry.getValue().get(remaining, TimeUnit.NANOSECONDS);

                OutboxEvent event = entry.getKey();
                event.setStatus("PUBLISHED");
                event.setPublishedAt(OffsetDateTime.now());
                event.setLastError(null);
                log.info("Published outbox event {} type={}", event.getIdEvent(), event.getEventType());
            } catch (Exception e) {
                if (e instanceof InterruptedException) {
                    Thread.currentThread().interrupt();
                }
                markFailed(entry.getKey(), e);
            }
        }
    }

    private void markFailed(OutboxEvent event, Exception exception) {
        event.setAttempts(event.getAttempts() + 1);
        event.setLastError(exception.getMessage() == null
                ? exception.getClass().getSimpleName()
                : exception.getMessage());
        log.error("Failed to publish outbox event {}", event.getIdEvent(), exception);
    }

}