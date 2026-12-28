-- 1. Пользователи
CREATE TABLE client
(
    id_client     SERIAL PRIMARY KEY,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    surname       VARCHAR(60),
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone         VARCHAR(20) UNIQUE,
    role          VARCHAR(30)  NOT NULL DEFAULT 'ROLE_USER'
        CHECK (role IN ('ROLE_USER', 'ROLE_ADMIN')),
    enabled       BOOLEAN      NOT NULL DEFAULT true,

    avatar_key    TEXT,

    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- 2. Бренды
CREATE TABLE brand
(
    id_brand   SERIAL PRIMARY KEY,
    name_brand VARCHAR(255) NOT NULL UNIQUE
);


-- 3. Категории товаров
CREATE TABLE category
(
    id_category          SERIAL PRIMARY KEY,
    name_category        VARCHAR(255) NOT NULL,
    description_category TEXT,
    parent_category_id   INTEGER
                                      REFERENCES category (id_category)
                                          ON DELETE SET NULL
);


-- 4. PRODUCTS
CREATE TABLE product
(
    id_product     SERIAL PRIMARY KEY,
    name_product   VARCHAR(255)   NOT NULL,
    id_brand       INTEGER
                                  REFERENCES brand (id_brand)
                                      ON DELETE SET NULL,
    id_category    INTEGER
                                  REFERENCES category (id_category)
                                      ON DELETE SET NULL,
    description    TEXT,
    characteristic JSONB          NOT NULL DEFAULT '{}'::jsonb,
    sku            VARCHAR(100)   NOT NULL UNIQUE,
    price          NUMERIC(12, 2) NOT NULL
        CHECK (price >= 0),
    count_product  INTEGER        NOT NULL DEFAULT 0
        CHECK (count_product >= 0),
    count_reserved INTEGER        NOT NULL DEFAULT 0
        CHECK (
            count_reserved >= 0
                AND count_reserved <= count_product
            ),
    is_active      BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- 5. Фотографии товаров
CREATE TABLE photo_product
(
    id_photo    SERIAL PRIMARY KEY,

    id_product  INTEGER NOT NULL
        REFERENCES product (id_product)
            ON DELETE CASCADE,

    photo_key   TEXT    NOT NULL,

    photo_order INTEGER NOT NULL DEFAULT 1
        CHECK (photo_order > 0),

    UNIQUE (id_product, photo_order)
);


-- 6. Отзывы
CREATE TABLE review
(
    id_review          SERIAL PRIMARY KEY,
    id_client          INTEGER     NOT NULL
        REFERENCES client (id_client)
            ON DELETE CASCADE,
    id_product         INTEGER     NOT NULL
        REFERENCES product (id_product)
            ON DELETE CASCADE,
    description_review TEXT,
    photo_key          TEXT,
    rating             SMALLINT    NOT NULL
        CHECK (rating BETWEEN 1 AND 5),
    created_at         TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id_client, id_product)
);

CREATE TABLE review_photo
(
    id_review_photo SERIAL PRIMARY KEY,
    id_review       INTEGER NOT NULL
        REFERENCES review (id_review)
            ON DELETE CASCADE,
    photo_key       TEXT    NOT NULL
);


-- 7. DELIVERY ADDRESSES
CREATE TABLE delivery_address
(
    id_address    SERIAL PRIMARY KEY,

    id_client     INTEGER      NOT NULL
        REFERENCES client (id_client)
            ON DELETE CASCADE,

    delivery_type VARCHAR(50)  NOT NULL,

    country       VARCHAR(100) NOT NULL,
    city          VARCHAR(100) NOT NULL,
    street        VARCHAR(255) NOT NULL,
    house         VARCHAR(30)  NOT NULL,
    apartment     VARCHAR(30),
    postal_code   VARCHAR(20),
    latitude      DOUBLE PRECISION,
    longitude     DOUBLE PRECISION,

    is_default    BOOLEAN      NOT NULL DEFAULT FALSE
);


-- 8. Заказы
CREATE TABLE customer_order
(
    id_order           SERIAL PRIMARY KEY,
    id_client          INTEGER        NOT NULL
        REFERENCES client (id_client)
            ON DELETE RESTRICT,
    status             VARCHAR(30)    NOT NULL DEFAULT 'PENDING'
        CHECK (status IN (
                          'PENDING',
                          'CONFIRMED',
                          'PROCESSING',
                          'SHIPPED',
                          'DELIVERED',
                          'CANCELLED'
            )),
    total_price        NUMERIC(12, 2) NOT NULL DEFAULT 0
        CHECK (total_price >= 0),
    delivery_country   VARCHAR(100)   NOT NULL,
    delivery_city      VARCHAR(100)   NOT NULL,
    delivery_street    VARCHAR(255)   NOT NULL,
    delivery_house     VARCHAR(30)    NOT NULL,
    delivery_apartment VARCHAR(30),
    created_at         TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- 9. Состав заказа
CREATE TABLE order_item
(
    id_order_item SERIAL PRIMARY KEY,
    id_order      INTEGER        NOT NULL
        REFERENCES customer_order (id_order)
            ON DELETE CASCADE,
    id_product    INTEGER        NOT NULL
        REFERENCES product (id_product)
            ON DELETE RESTRICT,
    product_name  VARCHAR(255)   NOT NULL,
    product_sku   VARCHAR(100)   NOT NULL,
    quantity      INTEGER        NOT NULL
        CHECK (quantity > 0),
    price         NUMERIC(12, 2) NOT NULL
        CHECK (price >= 0),
    subtotal      NUMERIC(14, 2)
        GENERATED ALWAYS AS (quantity * price) STORED
);


-- 10. Информация об оплате
CREATE TABLE payment
(
    id_payment      SERIAL PRIMARY KEY,
    id_order        INTEGER        NOT NULL
        REFERENCES customer_order (id_order)
            ON DELETE RESTRICT,
    amount          NUMERIC(12, 2) NOT NULL
        CHECK (amount > 0),
    currency        VARCHAR(3)     NOT NULL DEFAULT 'eur',
    status          VARCHAR(30)    NOT NULL DEFAULT 'PENDING'
        CHECK (status IN (
                          'PENDING',
                          'SUCCESS',
                          'FAILED',
                          'REFUNDED'
            )),
    payment_method  VARCHAR(30)    NOT NULL
        CHECK (payment_method IN (
                                  'CARD',
                                  'CASH',
                                  'BANK_TRANSFER'
            )),
    transaction_id  VARCHAR(255) UNIQUE,
    idempotency_key VARCHAR(255)   NOT NULL UNIQUE,
    checkout_url    VARCHAR(2048),
    updated_at      TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at      TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- 11. Резервирование товаров
CREATE TABLE stock_reservation
(
    id_reservation SERIAL PRIMARY KEY,
    id_order       INTEGER     NOT NULL
        REFERENCES customer_order (id_order)
            ON DELETE RESTRICT,
    id_product     INTEGER     NOT NULL
        REFERENCES product (id_product)
            ON DELETE RESTRICT,
    quantity       INTEGER     NOT NULL
        CHECK (quantity > 0),
    status         VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN (
                          'PENDING',
                          'RESERVED',
                          'CONFIRMED',
                          'RELEASED',
                          'EXPIRED'
            )),
    expires_at     TIMESTAMPTZ,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id_order, id_product)
);


-- 12. KAFKA OUTBOX
CREATE TABLE outbox_event
(
    id_event       UUID PRIMARY KEY      DEFAULT gen_random_uuid(),
    aggregate_type VARCHAR(100) NOT NULL,
    aggregate_id   VARCHAR(100) NOT NULL,
    event_type     VARCHAR(100) NOT NULL,
    payload        JSONB        NOT NULL,
    status         VARCHAR(20)  NOT NULL DEFAULT 'NEW'
        CHECK (status IN ('NEW', 'PUBLISHED')),
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    published_at   TIMESTAMPTZ,
    attempts       INTEGER      NOT NULL DEFAULT 0 CHECK (attempts >= 0),
    last_error     TEXT
);

CREATE INDEX idx_outbox_event_pending
    ON outbox_event (created_at)
    WHERE status = 'NEW';

CREATE TABLE processed_kafka_event
(
    event_id     UUID PRIMARY KEY,
    processed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
