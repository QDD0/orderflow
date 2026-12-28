package org.example.orderflow.services;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.example.orderflow.dto.KafkaEventMessage;
import org.example.orderflow.repositories.ProcessedKafkaEventRepository;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;

@Service
@RequiredArgsConstructor
@Slf4j
public class KafkaConsumerService {
    private final ObjectMapper objectMapper;
    private final ProcessedKafkaEventRepository processedKafkaEventRepository;

    @KafkaListener(topics = "${app.kafka.topic.order-events}", groupId = "${spring.kafka.consumer.group-id}")
    @Transactional
    public void consume(ConsumerRecord<String, String> record) {
        try {
            KafkaEventMessage event = objectMapper.readValue(record.value(), KafkaEventMessage.class);
            if (event.eventId() == null) {
                throw new IllegalArgumentException("Kafka event is missing eventId");
            }

            if (processedKafkaEventRepository.markProcessedIfNotExists(event.eventId()) == 0) {
                log.info("Skipping duplicate Kafka event {}", event.eventId());
                return;
            }

            log.info("Consumed Kafka event {} type={} aggregate={}:{} key={} payload={}",
                    event.eventId(),
                    event.eventType(),
                    event.aggregateType(),
                    event.aggregateId(),
                    record.key(),
                    event.payload());
        } catch (Exception e) {
            throw new IllegalStateException("Kafka event processing failed", e);
        }
    }
}
