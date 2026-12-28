CREATE TABLE IF NOT EXISTS outbox_event
(
    id_event       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    aggregate_type VARCHAR(100) NOT NULL,
    aggregate_id   VARCHAR(100) NOT NULL,
    event_type     VARCHAR(100) NOT NULL,
    payload        JSONB        NOT NULL,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    published_at   TIMESTAMPTZ,
    attempts       INTEGER      NOT NULL DEFAULT 0 CHECK (attempts >= 0),
    last_error     TEXT
);

ALTER TABLE outbox_event
    ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'NEW';

DO
$$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'outbox_event_status_check'
          AND conrelid = 'outbox_event'::regclass
    ) THEN
        ALTER TABLE outbox_event
            ADD CONSTRAINT outbox_event_status_check
                CHECK (status IN ('NEW', 'PUBLISHED'));
    END IF;
END
$$;

CREATE INDEX IF NOT EXISTS idx_outbox_event_pending
    ON outbox_event (created_at)
    WHERE status = 'NEW';

CREATE TABLE IF NOT EXISTS processed_kafka_event
(
    event_id     UUID PRIMARY KEY,
    processed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
