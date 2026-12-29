--
-- PostgreSQL database dump
--

\restrict VvaKgIQcG8lIAzMEsDgsWkjZPokCBheRu0XxZuJAJsCqjZOibl6v5qoaBXhITiU

-- Dumped from database version 17.11
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: brand; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.brand (
    id_brand bigint NOT NULL,
    name_brand character varying(255) NOT NULL
);


ALTER TABLE public.brand OWNER TO postgres;

--
-- Name: brand_id_brand_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.brand_id_brand_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.brand_id_brand_seq OWNER TO postgres;

--
-- Name: brand_id_brand_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.brand_id_brand_seq OWNED BY public.brand.id_brand;


--
-- Name: category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.category (
    id_category bigint NOT NULL,
    name_category character varying(255) NOT NULL,
    description_category character varying(255),
    parent_category_id bigint
);


ALTER TABLE public.category OWNER TO postgres;

--
-- Name: category_id_category_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.category_id_category_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.category_id_category_seq OWNER TO postgres;

--
-- Name: category_id_category_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.category_id_category_seq OWNED BY public.category.id_category;


--
-- Name: client; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.client (
    id_client integer NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    surname character varying(255),
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    phone character varying(255),
    role character varying(255) DEFAULT 'ROLE_USER'::character varying NOT NULL,
    avatar_key text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    avatar_url character varying(2048),
    CONSTRAINT client_role_check CHECK (((role)::text = ANY (ARRAY[('ROLE_USER'::character varying)::text, ('ROLE_ADMIN'::character varying)::text])))
);


ALTER TABLE public.client OWNER TO postgres;

--
-- Name: client_id_client_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.client_id_client_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.client_id_client_seq OWNER TO postgres;

--
-- Name: client_id_client_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.client_id_client_seq OWNED BY public.client.id_client;


--
-- Name: customer_order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_order (
    id_order integer NOT NULL,
    id_client integer NOT NULL,
    status character varying(255) DEFAULT 'PENDING'::character varying NOT NULL,
    total_price numeric(12,2) DEFAULT 0 NOT NULL,
    delivery_country character varying(255) NOT NULL,
    delivery_city character varying(255) NOT NULL,
    delivery_street character varying(255) NOT NULL,
    delivery_house character varying(255) NOT NULL,
    delivery_apartment character varying(255),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT customer_order_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('CONFIRMED'::character varying)::text, ('PROCESSING'::character varying)::text, ('SHIPPED'::character varying)::text, ('DELIVERED'::character varying)::text, ('CANCELLED'::character varying)::text]))),
    CONSTRAINT customer_order_total_price_check CHECK ((total_price >= (0)::numeric))
);


ALTER TABLE public.customer_order OWNER TO postgres;

--
-- Name: customer_order_id_order_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customer_order_id_order_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customer_order_id_order_seq OWNER TO postgres;

--
-- Name: customer_order_id_order_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customer_order_id_order_seq OWNED BY public.customer_order.id_order;


--
-- Name: delivery_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.delivery_address (
    id_address integer NOT NULL,
    id_client integer NOT NULL,
    delivery_type character varying(255) NOT NULL,
    country character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    street character varying(255) NOT NULL,
    house character varying(255) NOT NULL,
    apartment character varying(255),
    postal_code character varying(255),
    is_default boolean DEFAULT false NOT NULL,
    latitude double precision,
    longitude double precision
);


ALTER TABLE public.delivery_address OWNER TO postgres;

--
-- Name: delivery_address_id_address_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.delivery_address_id_address_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.delivery_address_id_address_seq OWNER TO postgres;

--
-- Name: delivery_address_id_address_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.delivery_address_id_address_seq OWNED BY public.delivery_address.id_address;


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history OWNER TO postgres;

--
-- Name: order_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_item (
    id_order_item integer NOT NULL,
    id_order integer NOT NULL,
    id_product bigint NOT NULL,
    product_name character varying(255) NOT NULL,
    product_sku character varying(255) NOT NULL,
    quantity integer NOT NULL,
    price numeric(12,2) NOT NULL,
    subtotal numeric(14,2) GENERATED ALWAYS AS (((quantity)::numeric * price)) STORED,
    CONSTRAINT order_item_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT order_item_quantity_check CHECK ((quantity > 0))
);


ALTER TABLE public.order_item OWNER TO postgres;

--
-- Name: order_item_id_order_item_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_item_id_order_item_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_item_id_order_item_seq OWNER TO postgres;

--
-- Name: order_item_id_order_item_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_item_id_order_item_seq OWNED BY public.order_item.id_order_item;


--
-- Name: outbox_event; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.outbox_event (
    id_event uuid DEFAULT gen_random_uuid() NOT NULL,
    aggregate_type character varying(255) NOT NULL,
    aggregate_id character varying(255) NOT NULL,
    event_type character varying(255) NOT NULL,
    payload jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    published_at timestamp with time zone,
    attempts integer DEFAULT 0 NOT NULL,
    last_error character varying(255),
    status character varying(20) DEFAULT 'NEW'::character varying NOT NULL,
    CONSTRAINT outbox_event_attempts_check CHECK ((attempts >= 0)),
    CONSTRAINT outbox_event_status_check CHECK (((status)::text = ANY (ARRAY[('NEW'::character varying)::text, ('PUBLISHED'::character varying)::text, ('FAILED'::character varying)::text])))
);


ALTER TABLE public.outbox_event OWNER TO postgres;

--
-- Name: payment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment (
    id_payment integer NOT NULL,
    id_order integer NOT NULL,
    amount numeric(12,2) NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    payment_method character varying(30) NOT NULL,
    transaction_id character varying(255),
    idempotency_key character varying(255) NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    checkout_url character varying(2048),
    currency character varying(3) DEFAULT 'eur'::character varying NOT NULL,
    CONSTRAINT payment_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT payment_payment_method_check CHECK (((payment_method)::text = ANY ((ARRAY['CARD'::character varying, 'CASH'::character varying, 'BANK_TRANSFER'::character varying])::text[]))),
    CONSTRAINT payment_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'SUCCESS'::character varying, 'FAILED'::character varying, 'REFUNDED'::character varying])::text[])))
);


ALTER TABLE public.payment OWNER TO postgres;

--
-- Name: payment_id_payment_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.payment_id_payment_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payment_id_payment_seq OWNER TO postgres;

--
-- Name: payment_id_payment_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.payment_id_payment_seq OWNED BY public.payment.id_payment;


--
-- Name: photo_product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.photo_product (
    id_photo bigint NOT NULL,
    id_product bigint NOT NULL,
    photo_key character varying(255) NOT NULL,
    photo_order integer DEFAULT 1 NOT NULL,
    CONSTRAINT photo_product_photo_order_check CHECK ((photo_order > 0))
);


ALTER TABLE public.photo_product OWNER TO postgres;

--
-- Name: photo_product_id_photo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.photo_product_id_photo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.photo_product_id_photo_seq OWNER TO postgres;

--
-- Name: photo_product_id_photo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.photo_product_id_photo_seq OWNED BY public.photo_product.id_photo;


--
-- Name: processed_kafka_event; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.processed_kafka_event (
    event_id uuid NOT NULL,
    processed_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.processed_kafka_event OWNER TO postgres;

--
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    id_product bigint NOT NULL,
    name_product character varying(255) NOT NULL,
    id_brand bigint,
    id_category bigint,
    description character varying(255),
    characteristic jsonb DEFAULT '{}'::jsonb NOT NULL,
    sku character varying(50) NOT NULL,
    price numeric(12,2) NOT NULL,
    count_product integer DEFAULT 0 NOT NULL,
    count_reserved integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT product_check CHECK (((count_reserved >= 0) AND (count_reserved <= count_product))),
    CONSTRAINT product_count_product_check CHECK ((count_product >= 0)),
    CONSTRAINT product_price_check CHECK ((price >= (0)::numeric))
);


ALTER TABLE public.product OWNER TO postgres;

--
-- Name: product_id_product_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.product_id_product_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.product_id_product_seq OWNER TO postgres;

--
-- Name: product_id_product_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.product_id_product_seq OWNED BY public.product.id_product;


--
-- Name: review; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review (
    id_review integer NOT NULL,
    id_client integer NOT NULL,
    id_product bigint NOT NULL,
    description_review text,
    photo_key text,
    rating smallint NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT review_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


ALTER TABLE public.review OWNER TO postgres;

--
-- Name: review_id_review_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.review_id_review_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.review_id_review_seq OWNER TO postgres;

--
-- Name: review_id_review_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.review_id_review_seq OWNED BY public.review.id_review;


--
-- Name: review_photo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review_photo (
    id_review_photo integer NOT NULL,
    photo_key character varying(255) NOT NULL,
    id_review integer NOT NULL
);


ALTER TABLE public.review_photo OWNER TO postgres;

--
-- Name: review_photo_id_review_photo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.review_photo ALTER COLUMN id_review_photo ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.review_photo_id_review_photo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: stock_reservation; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_reservation (
    id_reservation integer NOT NULL,
    id_order integer NOT NULL,
    id_product bigint NOT NULL,
    quantity integer NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    expires_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT stock_reservation_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT stock_reservation_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'RESERVED'::character varying, 'CONFIRMED'::character varying, 'RELEASED'::character varying, 'EXPIRED'::character varying])::text[])))
);


ALTER TABLE public.stock_reservation OWNER TO postgres;

--
-- Name: stock_reservation_id_reservation_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_reservation_id_reservation_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_reservation_id_reservation_seq OWNER TO postgres;

--
-- Name: stock_reservation_id_reservation_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_reservation_id_reservation_seq OWNED BY public.stock_reservation.id_reservation;


--
-- Name: brand id_brand; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.brand ALTER COLUMN id_brand SET DEFAULT nextval('public.brand_id_brand_seq'::regclass);


--
-- Name: category id_category; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category ALTER COLUMN id_category SET DEFAULT nextval('public.category_id_category_seq'::regclass);


--
-- Name: client id_client; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client ALTER COLUMN id_client SET DEFAULT nextval('public.client_id_client_seq'::regclass);


--
-- Name: customer_order id_order; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_order ALTER COLUMN id_order SET DEFAULT nextval('public.customer_order_id_order_seq'::regclass);


--
-- Name: delivery_address id_address; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_address ALTER COLUMN id_address SET DEFAULT nextval('public.delivery_address_id_address_seq'::regclass);


--
-- Name: order_item id_order_item; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item ALTER COLUMN id_order_item SET DEFAULT nextval('public.order_item_id_order_item_seq'::regclass);


--
-- Name: payment id_payment; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment ALTER COLUMN id_payment SET DEFAULT nextval('public.payment_id_payment_seq'::regclass);


--
-- Name: photo_product id_photo; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.photo_product ALTER COLUMN id_photo SET DEFAULT nextval('public.photo_product_id_photo_seq'::regclass);


--
-- Name: product id_product; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product ALTER COLUMN id_product SET DEFAULT nextval('public.product_id_product_seq'::regclass);


--
-- Name: review id_review; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review ALTER COLUMN id_review SET DEFAULT nextval('public.review_id_review_seq'::regclass);


--
-- Name: stock_reservation id_reservation; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_reservation ALTER COLUMN id_reservation SET DEFAULT nextval('public.stock_reservation_id_reservation_seq'::regclass);


--
-- Data for Name: brand; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.brand (id_brand, name_brand) FROM stdin;
1	Apple
2	Samsung
3	Sony
4	Xiaomi
5	Logitech
6	ASUS
7	Lenovo
8	HP
9	JBL
10	Dell
11	Honor
12	LG
13	Dexp
14	Tuvio
17	Polaris
18	Haier
19	AULA
\.


--
-- Data for Name: category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.category (id_category, name_category, description_category, parent_category_id) FROM stdin;
13	Стиральные машины	Стиральная машина — бытовой прибор для автоматической стирки белья. Загружает воду, нагревает её до заданной температуры, выполняет стирку с моющим средством и отжимает бельё.	\N
11	Холодильники	Холодильник — бытовой прибор для хранения и охлаждения продуктов. Поддерживает заданную температуру в холодильной и морозильной камерах, может иметь систему No Frost, зону свежести и дисплей управления.	\N
7	Мониторы	Computer monitors and displays	1
2	Смартфоны	Mobile phones and smartphones	1
8	Смартчасы	Wearable smart devices	1
9	Клавиатуры	Computer keyboards	5
4	Аудио	Audio equipment and headphones	1
10	Мышки	Computer mice and pointing devices	5
3	Ноутбуки	Portable computers and notebooks	1
6	Компьютеры	Gaming equipment and peripherals	1
1	Электроника	Electronic devices and accessories	\N
5	Аксессуары	Computer and mobile accessories	1
14	Пылесосы	Пылесос — бытовой прибор для сухой и/или влажной уборки: собирает пыль, мелкий мусор и шерсть с полов, ковров и мягкой мебели. Бывают обычные (с мешком или контейнером), вертикальные, роботы-пылесосы и моющие модели	\N
\.


--
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.client (id_client, first_name, last_name, surname, email, password_hash, phone, role, avatar_key, created_at, enabled, avatar_url) FROM stdin;
2	Maria	Johnson	Anna	maria.johnson@example.com	$2a$12$demoHashUser002	+37060000002	ROLE_USER	users/2/avatar.jpg	2026-12-09 16:43:53.805383+00	t	\N
3	John	Brown	Michael	john.brown@example.com	$2a$12$demoHashUser003	+37060000003	ROLE_USER	\N	2026-12-09 16:43:53.805383+00	t	\N
4	Emily	Davis	Rose	emily.davis@example.com	$2a$12$demoHashUser004	+37060000004	ROLE_USER	users/4/avatar.jpg	2026-12-09 16:43:53.805383+00	t	\N
5	Daniel	Wilson	James	daniel.wilson@example.com	$2a$12$demoHashUser005	+37060000005	ROLE_USER	\N	2026-12-09 16:43:53.805383+00	t	\N
6	Olivia	Taylor	Grace	olivia.taylor@example.com	$2a$12$demoHashUser006	+37060000006	ROLE_USER	users/6/avatar.jpg	2026-12-09 16:43:53.805383+00	t	\N
7	David	Anderson	Paul	david.anderson@example.com	$2a$12$demoHashUser007	+37060000007	ROLE_USER	\N	2026-12-09 16:43:53.805383+00	t	\N
8	Sophia	Thomas	Marie	sophia.thomas@example.com	$2a$12$demoHashUser008	+37060000008	ROLE_USER	\N	2026-12-09 16:43:53.805383+00	t	\N
9	James	Jackson	Robert	james.jackson@example.com	$2a$12$demoHashUser009	+37060000009	ROLE_USER	users/9/avatar.jpg	2026-12-09 16:43:53.805383+00	t	\N
10	Emma	White	Kate	emma.white@example.com	$2a$12$demoHashUser010	+37060000010	ROLE_USER	\N	2026-12-09 16:43:53.805383+00	t	\N
12	Мася	Онович	\N	sal@gmail.com	$2a$10$BVJRUhW6M4OtxBYM.OGEN.PifuKx75s6OlY8alsKAU62VOJ1oXeEG	+7 996 507 92 50  	ROLE_USER	\N	2026-12-24 07:28:40.430591+00	t	\N
13	den-1	test-1	seoGeo	mimi@gmail.com	$2a$10$4HgwqOqcXICisCcaMfN3YuVFWWAkesIKsfQQjahcb460112cR46aS	\N	ROLE_USER	\N	2026-12-24 07:32:17.373389+00	t	\N
14	Игорь	Саныч	\N	mailmy@gmail.com	$2a$10$um5I8UZ9vw2C74I3cppPpO4Or8LucII/Ls755JpD2G2gO7hdlv5ei		ROLE_USER	\N	2026-12-24 07:33:43.49396+00	t	\N
15	Sam	Wekksan	Rion	weakksan109@gmail.com	$2a$10$qTHnwVhdOBio2uIkMaNz6uc85SdUsC/xxmRVyLVdDBzRcwnQp2qiW	+7 (996) 507-92-51	ROLE_USER	\N	2026-12-24 13:19:30.117396+00	t	\N
16	Qert	qwerty	Wsa	dend1151108@gmail.com	$2a$10$w98a36bvk.Arddd41KaRq.fbLodvNdDHnzcg5kL0HBFDjGqGGZ/0C	+7 (996) 507-92-55	ROLE_USER	avatars/ad96bebb-c2c1-4245-9503-73027b140ae2.jpg	2026-12-24 13:25:05.974615+00	t	\N
1	Alex	Smith	John	alex.smith@example.com	$2a$12$demoHashUser001	+37060000001	ROLE_ADMIN	users/1/avatar.jpg	2026-12-09 16:43:53.805383+00	t	\N
11	Den	Admin	Here	dend51108@gmail.com	$2a$10$iSygJ88Geg5qb3eyh1UWRe2LcA57uBIwN2ceaXFy.DWVFLrfSJ1f.	+79991234567	ROLE_ADMIN	avatars/2fb3c9fb-91b5-4b5d-85b8-0550ae96d990.jpg	2026-12-23 18:14:09.983841+00	t	\N
18	Den		\N	wakeupsky22@gmail.com	$2a$10$lk8NYIe1dTS5.dXnN9Q1fOrLXr4blaF.OGAbcBG22WwiE5x2aK.SG	\N	ROLE_USER	avatars/85991be3-783b-4aa1-a500-bed113affb6a.jpg	2026-12-24 15:34:41.049643+00	t	\N
\.


--
-- Data for Name: customer_order; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_order (id_order, id_client, status, total_price, delivery_country, delivery_city, delivery_street, delivery_house, delivery_apartment, created_at, updated_at) FROM stdin;
2	2	DELIVERED	749.99	Lithuania	Kaunas	Laisves Avenue	25	12	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
3	3	SHIPPED	299.99	Lithuania	Klaipeda	Taikos Avenue	50	\N	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
6	6	PENDING	1299.99	Lithuania	Panevezys	Respublikos Street	12	\N	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
8	8	DELIVERED	159.99	Lithuania	Kaunas	Vytauto Avenue	18	6	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
10	10	PENDING	1899.99	Lithuania	Vilnius	Pilies Street	5	2	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
1	11	DELIVERED	799.99	Lithuania	Vilnius	Gedimino Avenue	10	5	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
7	11	CANCELLED	699.99	Lithuania	Vilnius	Antakalnio Street	30	14	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
5	11	CONFIRMED	99.99	Lithuania	Siauliai	Vilniaus Street	20	3	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
4	11	PROCESSING	229.99	Lithuania	Vilnius	Konstitucijos Avenue	15	8	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
9	11	SHIPPED	119.99	Lithuania	Klaipeda	H. Manto Street	40	\N	2026-12-09 16:45:48.334219+00	2026-12-09 16:45:48.334219+00
11	11	PENDING	75497.00	Россия	Москва	улица Знаменка	15	32	2026-12-28 15:44:56.17569+00	2026-12-28 15:44:56.17569+00
12	11	PENDING	20999.00	Россия	Москва	Камергерский переулок	2	\N	2026-12-28 15:49:12.601127+00	2026-12-28 15:49:12.601127+00
13	11	PENDING	59990.00	Россия	Москва	Большой Овчинниковский переулок	16с3	54	2026-12-28 17:29:10.305398+00	2026-12-28 17:29:10.305398+00
14	11	CONFIRMED	28999.00	Россия	Москва	улица Арбат	25	78	2026-12-28 17:42:30.009239+00	2026-12-28 17:43:09.252511+00
20	11	CONFIRMED	14590.00	Россия	Москва	Малый Знаменский переулок	9	\N	2026-12-28 18:05:32.794407+00	2026-12-28 18:06:08.162582+00
\.


--
-- Data for Name: delivery_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.delivery_address (id_address, id_client, delivery_type, country, city, street, house, apartment, postal_code, is_default, latitude, longitude) FROM stdin;
1	1	COURIER	Lithuania	Vilnius	Gedimino Avenue	10	5	01103	t	\N	\N
2	2	COURIER	Lithuania	Kaunas	Laisves Avenue	25	12	44240	t	\N	\N
3	3	PICKUP_POINT	Lithuania	Klaipeda	Taikos Avenue	50	\N	91184	t	\N	\N
4	4	COURIER	Lithuania	Vilnius	Konstitucijos Avenue	15	8	09308	t	\N	\N
5	5	COURIER	Lithuania	Siauliai	Vilniaus Street	20	3	76280	t	\N	\N
6	6	PICKUP_POINT	Lithuania	Panevezys	Respublikos Street	12	\N	35174	t	\N	\N
7	7	COURIER	Lithuania	Vilnius	Antakalnio Street	30	14	10312	t	\N	\N
8	8	COURIER	Lithuania	Kaunas	Vytauto Avenue	18	6	44355	t	\N	\N
9	9	PICKUP_POINT	Lithuania	Klaipeda	H. Manto Street	40	\N	92236	t	\N	\N
10	10	COURIER	Lithuania	Vilnius	Pilies Street	5	2	01123	t	\N	\N
11	11	HOME	Россия	Москва	улица Большая Молчановка	21	21	119019	f	55.75256229260208	37.59118966705611
12	11	HOME	Россия	Москва	Гоголевский бульвар	10с5	3	119019	f	55.74662461884188	37.600656047485984
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	<< Flyway Baseline >>	BASELINE	<< Flyway Baseline >>	\N	postgres	2026-12-28 19:42:31.186879	0	t
2	2	outbox and processed kafka events	SQL	V2__outbox_and_processed_kafka_events.sql	-1453669935	postgres	2026-12-28 20:21:44.022823	153	t
3	3	payment currency	SQL	V3__payment_currency.sql	717226468	postgres	2026-12-28 20:40:44.106896	85	t
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_item (id_order_item, id_order, id_product, product_name, product_sku, quantity, price) FROM stdin;
1	1	1	iPhone 15	APL-IP15-128	1	799.99
2	2	2	Samsung Galaxy S24	SAM-S24-256	1	749.99
3	3	3	Sony WH-1000XM5	SONY-WH1000XM5	1	299.99
4	4	4	Xiaomi Redmi Note 13	XIA-RN13-256	1	229.99
5	5	5	Logitech MX Master 3S	LOG-MX3S	1	99.99
6	6	6	ASUS TUF Gaming A15	ASUS-TUF-A15	1	1299.99
7	7	7	Lenovo IdeaPad 5	LEN-IP5-16	1	699.99
8	8	8	HP 24 Monitor	HP-MON-24	1	159.99
9	9	9	JBL Flip 6	JBL-FLIP6	1	119.99
10	10	10	Dell XPS 15	DELL-XPS15	1	1899.99
11	11	20	Sony INZONE M9 27" 4K Gaming Monitor	SNY-M9-27-4K	1	15499.00
12	11	39	Робот-пылесос Xiaomi Robot Vacuum X20+ белый	XIO-00-LK	1	38999.00
13	11	43	Смарт-часы Samsung Galaxy Watch8 40mm LTE, графитовый	SM-R9XX	1	20999.00
14	12	43	Смарт-часы Samsung Galaxy Watch8 40mm LTE, графитовый	SM-R9XX	1	20999.00
15	13	26	Смартфон HONOR 600 12/256GB Gold	5109CHAW	1	59990.00
16	14	3	Sony WH-1000XM5	SONY-WH1000XM5	1	25000.00
17	14	47	Клавиатура проводная + беспроводная AULA F75 цвет белый	AULA-F75-WH	1	3999.00
18	20	42	Смарт-часы Xiaomi Watch S4 41мм Milanese Strap (золото заката)	LK1-JM	1	14590.00
\.


--
-- Data for Name: outbox_event; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.outbox_event (id_event, aggregate_type, aggregate_id, event_type, payload, created_at, published_at, attempts, last_error, status) FROM stdin;
95c7d51e-b6e6-4758-be06-a08408753333	ORDER	1	OrderCreated	{"status": "DELIVERED", "orderId": 1, "clientId": 1, "totalPrice": 799.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.340432+00	1	\N	PUBLISHED
95db2d93-f7a5-427a-91fb-adc75c43177a	ORDER	2	OrderCreated	{"status": "DELIVERED", "orderId": 2, "clientId": 2, "totalPrice": 749.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.462239+00	1	\N	PUBLISHED
3d85a3d7-180b-4bda-b9fa-3a6f87663e75	ORDER	3	OrderCreated	{"status": "SHIPPED", "orderId": 3, "clientId": 3, "totalPrice": 299.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.491746+00	1	\N	PUBLISHED
da575ea9-351a-488a-b033-facbbeeca987	ORDER	4	OrderCreated	{"status": "PROCESSING", "orderId": 4, "clientId": 4, "totalPrice": 229.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.520901+00	1	\N	PUBLISHED
23f39e68-b1e8-49d6-a002-c3221b0597a9	ORDER	5	OrderCreated	{"status": "CONFIRMED", "orderId": 5, "clientId": 5, "totalPrice": 99.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.55107+00	1	\N	PUBLISHED
373dde68-4b62-4308-96bc-77b8254288f4	ORDER	6	OrderCreated	{"status": "PENDING", "orderId": 6, "clientId": 6, "totalPrice": 1299.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.582243+00	0	\N	PUBLISHED
ed4301b8-9ae3-4fa9-b35c-7f685c74b6b7	ORDER	7	OrderCancelled	{"status": "CANCELLED", "orderId": 7, "clientId": 7, "totalPrice": 699.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.614975+00	1	\N	PUBLISHED
b8207797-a0a4-4154-a6bc-11e68f283b92	ORDER	8	OrderCreated	{"status": "DELIVERED", "orderId": 8, "clientId": 8, "totalPrice": 159.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.646239+00	1	\N	PUBLISHED
ede2a0d6-76c7-4cec-abb5-34237661f4ec	ORDER	9	OrderCreated	{"status": "SHIPPED", "orderId": 9, "clientId": 9, "totalPrice": 119.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.676989+00	1	\N	PUBLISHED
3dff96d2-69f0-4b62-a9b6-c7ebd53f336e	ORDER	10	OrderCreated	{"status": "PENDING", "orderId": 10, "clientId": 10, "totalPrice": 1899.99}	2026-12-09 16:46:23.047555+00	2026-12-28 17:13:43.710377+00	0	\N	PUBLISHED
1599e34a-b0bc-4ee1-b2c8-62ade45c2f65	ORDER	13	ORDER_CREATED	{"orderId": 13, "clientId": 11, "totalPrice": 59990.00}	2026-12-28 17:29:10.422603+00	2026-12-28 17:29:11.252179+00	0	\N	PUBLISHED
5afd373a-f06a-49c8-b870-3d3c91bbe43b	ORDER	14	ORDER_CREATED	{"orderId": 14, "clientId": 11, "totalPrice": 28999.00}	2026-12-28 17:42:30.107721+00	2026-12-28 17:42:31.142263+00	0	\N	PUBLISHED
b0037445-fffb-4192-a5f9-c5c159a6e4d6	ORDER	20	ORDER_CREATED	{"orderId": 20, "clientId": 11, "totalPrice": 14590.00}	2026-12-28 18:05:32.944564+00	2026-12-28 18:05:34.286671+00	0	\N	PUBLISHED
\.


--
-- Data for Name: payment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment (id_payment, id_order, amount, status, payment_method, transaction_id, idempotency_key, updated_at, created_at, checkout_url, currency) FROM stdin;
1	1	799.99	SUCCESS	CARD	TXN-100001	ORDER-1-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
2	2	749.99	SUCCESS	BANK_TRANSFER	TXN-100002	ORDER-2-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
3	3	299.99	SUCCESS	CARD	TXN-100003	ORDER-3-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
4	4	229.99	SUCCESS	CARD	TXN-100004	ORDER-4-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
5	5	99.99	SUCCESS	CASH	TXN-100005	ORDER-5-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
6	6	1299.99	PENDING	CARD	\N	ORDER-6-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
7	7	699.99	FAILED	CARD	\N	ORDER-7-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
8	8	159.99	SUCCESS	BANK_TRANSFER	TXN-100008	ORDER-8-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
9	9	119.99	SUCCESS	CARD	TXN-100009	ORDER-9-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
10	10	1899.99	PENDING	CARD	\N	ORDER-10-PAYMENT-1	2026-12-09 16:46:02.74682+00	2026-12-09 16:46:02.74682+00	\N	eur
11	11	75497.00	PENDING	CARD	cs_test_a0UbwDkLhXviNVYv5Ns8trReSCcmF8sJkwHN80vXMiGUL4S6BtEfhzUGdY	43216a5b-f893-4f8c-a815-554b55b9dd7d	2026-12-28 15:44:58.289613+00	2026-12-28 15:44:56.462101+00	https://checkout.stripe.com/g/pay/cs_test_a0UbwDkLhXviNVYv5Ns8trReSCcmF8sJkwHN80vXMiGUL4S6BtEfhzUGdY#fidnandhYHdWcXxpYCc%2FJ2FgY2RwaXEnKSdicyc%2FNiknZHVsTmB8Jz8ndW5acWB2cVowNFB0X0J3M1BAczFtc2BNZGNJSTN2bDwyYnQzTFd1YU1uYk58NjVqc1J%2FQXJUVzdMX25LZnNWa0xDTXFAVkBmQkp1RGpGaVxwbXw0aW9TU2psQlVySzVUUTU1ZF1yMnBIXz0nKSdjd2poVmB3c2B3Jz9xd3BgKSdnZGZuYndqcGthRmppancnPycmY2NjY2NjJyknaWR8anBxUXx1YCc%2FJ3Zsa2JpYFpscWBoJ3gl	eur
12	12	20999.00	PENDING	CARD	cs_test_a0P64HaiR353tQqAmvBsTsEiojqbH86oYdYSBVqs2qyNkacPIDH6mlhPwu	9899a74d-9943-479a-b8e3-23a638e68a11	2026-12-28 15:49:13.560226+00	2026-12-28 15:49:12.682777+00	https://checkout.stripe.com/g/pay/cs_test_a0P64HaiR353tQqAmvBsTsEiojqbH86oYdYSBVqs2qyNkacPIDH6mlhPwu#fidnandhYHdWcXxpYCc%2FJ2FgY2RwaXEnKSdicyc%2FNiknZHVsTmB8Jz8ndW5acWB2cVowNFB0X0J3M1BAczFtc2BNZGNJSTN2bDwyYnQzTFd1YU1uYk58NjVqc1J%2FQXJUVzdMX25LZnNWa0xDTXFAVkBmQkp1RGpGaVxwbXw0aW9TU2psQlVySzVUUTU1ZF1yMnBIXz0nKSdjd2poVmB3c2B3Jz9xd3BgKSdnZGZuYndqcGthRmppancnPycmY2NjY2NjJyknaWR8anBxUXx1YCc%2FJ3Zsa2JpYFpscWBoJ3gl	eur
13	13	59990.00	PENDING	CARD	cs_test_a07N8T3Y7OKez70w3ojZFPVgwzK9NQ7T4zsorq4OjiORTPsuHylxZ6LBzY	84b8e8b0-86be-4679-9519-60d0f56bac8a	2026-12-28 17:29:11.718805+00	2026-12-28 17:29:10.50524+00	https://checkout.stripe.com/g/pay/cs_test_a07N8T3Y7OKez70w3ojZFPVgwzK9NQ7T4zsorq4OjiORTPsuHylxZ6LBzY#fidnandhYHdWcXxpYCc%2FJ2FgY2RwaXEnKSdicyc%2FNiknZHVsTmB8Jz8ndW5acWB2cVowNFB0X0J3M1BAczFtc2BNZGNJSTN2bDwyYnQzTFd1YU1uYk58NjVqc1J%2FQXJUVzdMX25LZnNWa0xDTXFAVkBmQkp1RGpGaVxwbXw0aW9TU2psQlVySzVUUTU1ZF1yMnBIXz0nKSdjd2poVmB3c2B3Jz9xd3BgKSdnZGZuYndqcGthRmppancnPycmY2NjY2NjJyknaWR8anBxUXx1YCc%2FJ3Zsa2JpYFpscWBoJ3gl	eur
14	14	28999.00	SUCCESS	CARD	cs_test_a0b9oi7t3dFwMkd5tevq6fOwa0pHcGkdzCeSQU9Bwn8sdeJUWicLFNLuGS	f147a163-754c-4d15-8e14-37542201f821	2026-12-28 17:43:09.253045+00	2026-12-28 17:42:30.196177+00	https://checkout.stripe.com/g/pay/cs_test_a0b9oi7t3dFwMkd5tevq6fOwa0pHcGkdzCeSQU9Bwn8sdeJUWicLFNLuGS#fidnandhYHdWcXxpYCc%2FJ2FgY2RwaXEnKSdicyc%2FNiknZHVsTmB8Jz8ndW5acWB2cVowNFB0X0J3M1BAczFtc2BNZGNJSTN2bDwyYnQzTFd1YU1uYk58NjVqc1J%2FQXJUVzdMX25LZnNWa0xDTXFAVkBmQkp1RGpGaVxwbXw0aW9TU2psQlVySzVUUTU1ZF1yMnBIXz0nKSdjd2poVmB3c2B3Jz9xd3BgKSdnZGZuYndqcGthRmppancnPycmY2NjY2NjJyknaWR8anBxUXx1YCc%2FJ3Zsa2JpYFpscWBoJ3gl	rub
15	20	14590.00	SUCCESS	CARD	cs_test_a0EpYq4VjZ2bmqu4o7BNiNOe4fUuMeBr1rqjSwdXze0HzzqiCv1Q24XHrp	50ca98dc-cbe6-4025-b38f-e6e2bb3f70ec	2026-12-28 18:06:08.16368+00	2026-12-28 18:05:33.129731+00	https://checkout.stripe.com/g/pay/cs_test_a0EpYq4VjZ2bmqu4o7BNiNOe4fUuMeBr1rqjSwdXze0HzzqiCv1Q24XHrp#fidnandhYHdWcXxpYCc%2FJ2FgY2RwaXEnKSdicyc%2FNiknZHVsTmB8Jz8ndW5acWB2cVowNFB0X0J3M1BAczFtc2BNZGNJSTN2bDwyYnQzTFd1YU1uYk58NjVqc1J%2FQXJUVzdMX25LZnNWa0xDTXFAVkBmQkp1RGpGaVxwbXw0aW9TU2psQlVySzVUUTU1ZF1yMnBIXz0nKSdjd2poVmB3c2B3Jz9xd3BgKSdnZGZuYndqcGthRmppancnPycmY2NjY2NjJyknaWR8anBxUXx1YCc%2FJ3Zsa2JpYFpscWBoJ3gl	rub
\.


--
-- Data for Name: photo_product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.photo_product (id_photo, id_product, photo_key, photo_order) FROM stdin;
78	34	products/f926bdd0-d2d6-4cc6-bcab-84c839c992fe.webp	1
14	23	products/11edfacb-3253-4e04-9f59-e2a3998eb602.webp	1
15	24	products/11bbea52-ab34-4e7d-b56c-6b74ee571639.webp	1
16	25	products/24cd44e2-416a-41e0-b8cf-19cf715d70ed.webp	1
17	25	products/bfcd368a-3854-4492-acaf-4cf9a571f41c.webp	2
18	26	products/f76f585c-422b-4625-931a-d2383ff2a5cb.webp	1
19	26	products/da063d37-ae1c-4289-ae59-8de39057f5db.webp	2
20	26	products/541c6d8e-8b67-4e29-a476-ef3129d10466.webp	3
21	27	products/f67487b4-c347-4f3b-9f58-db56d86770fb.webp	1
23	2	products/603cab2e-169e-4446-8964-5f33455f461d.webp	1
24	2	products/aa7394f3-2e3c-4a51-a079-f610415b3383.webp	2
25	2	products/ce060f38-5336-4766-91cd-36f6acf237d2.webp	3
26	4	products/c183a02f-fd93-4c1b-ade6-331dddad282d.webp	1
27	4	products/fde91c77-af5f-472b-954d-7a6c6d25785b.webp	2
28	4	products/b44a2f06-aeb2-49ff-b525-417424a1b72a.webp	3
29	4	products/e7d83eb3-a740-49c3-acc7-4aaad2e3ac00.webp	4
30	5	products/b1fbe661-1af6-4cb0-a654-25a6c997c6c0.webp	1
31	5	products/60a97005-f13b-4f8e-b9ab-9aedfd3459dc.webp	2
32	5	products/30145566-c928-40c0-bbe9-5bbbc033bb97.webp	3
33	6	products/022f2330-22b8-47fe-bb0f-94f800cd466b.webp	1
34	6	products/9b9b6a8b-889a-425d-8d5f-bbdad67b93aa.webp	2
35	6	products/602ef65f-f569-472a-af85-6a513923cfd8.webp	3
36	7	products/65db4885-583d-4822-bdc6-9fa63a3f5213.webp	1
37	7	products/272a307f-b162-46f6-9abe-37d70e48fbbf.webp	2
38	7	products/e6b52aa2-6ca4-4825-bafd-fa769e1b436e.webp	3
39	8	products/d48738f4-3837-4c8f-9b9f-784002f2c11a.webp	1
40	8	products/30f9ca40-76aa-4c6f-bcfb-7e34308fe7d4.webp	2
41	9	products/f47bc124-8030-43a6-8d5d-b3ac9a6593c3.webp	1
42	9	products/abe2b3ce-7f49-400c-9c5f-f01a938d0338.webp	2
43	9	products/cfac95c0-40fa-4def-ac5b-d13f9d504728.webp	3
44	10	products/97ed0477-ef74-48bf-8254-0464e14c3514.webp	1
45	10	products/1fb0cc9b-6b4f-40e9-a841-3942ec5f1c78.webp	2
46	10	products/bd94f289-499e-4382-a724-1b5e17ddbe1e.webp	3
47	18	products/6f09861f-f06a-481d-8caf-80bbc9f45904.webp	1
48	18	products/2d90fe2f-0a3a-4800-8009-c51f9b9e7d48.webp	2
49	18	products/77fbe5c3-740d-4ab3-a1be-4f114c04ffb1.webp	3
50	20	products/8a7da9ff-1110-401b-b29a-01992c4c1c93.webp	1
51	1	products/82865b4e-efe4-4551-849a-539a0905629f.webp	1
52	1	products/f6920fbc-0346-4333-9cbb-25da429450a7.webp	2
53	1	products/ffb53e0f-76b2-4ded-9d1d-4ef299db2338.webp	3
54	3	products/361e6e97-31e1-4568-929f-7c31c6e72a54.webp	1
55	3	products/9580b2ec-9e7e-49da-9782-c7c7e4ebcd7d.webp	2
56	3	products/0cbf33ef-11c8-42cf-844a-98da5aaa0404.webp	3
57	28	products/af82523e-f905-40a4-b543-cce0ba8dd39a.webp	1
58	28	products/778f0dae-a830-48c9-9dff-9741d4a859bf.webp	2
59	28	products/f1f8a67a-52d5-4193-8f4d-328e89da1476.webp	3
60	29	products/30c25e48-1df5-4b78-b687-68fdcc90d2ec.webp	1
61	29	products/11b2b7bc-5079-4842-9e57-28b82e6f9f44.webp	2
62	29	products/c3521186-a0b7-48a4-8928-31feaf1fa527.webp	3
63	30	products/69ac1a89-c25a-45cd-b22e-406fdc0d60a6.webp	1
64	30	products/96884854-3a8f-4234-a99b-cc9e59cf877d.webp	2
65	30	products/bcb6bb65-b818-4e9c-bba4-eec4f40e1616.webp	3
66	30	products/34b38064-5ead-4729-98c3-a45dec436609.webp	4
67	30	products/3a91edf2-73e9-49c2-abae-662d3df26352.webp	5
68	31	products/c8a18ed4-fbe2-4fd5-aa75-6676283b5f15.webp	1
69	31	products/27abfe79-cc09-40e9-8e0f-bc7933736aea.webp	2
70	31	products/58cab862-fce5-4b2a-ac5e-49659f657b57.webp	3
71	32	products/316e9ca0-b24a-4a23-8384-97dcc452e797.webp	1
72	32	products/ad7c3873-ed2e-4bbf-8e29-a34cdf31025c.webp	2
73	32	products/0ac97d98-ccc2-45a8-bec2-556832a01099.webp	3
74	32	products/da4de5da-0ffa-49ae-b5b5-ae2a38bd49c3.webp	4
75	33	products/5f620e23-4385-411f-9733-5465a4e6728d.webp	1
76	33	products/ac98c798-cb33-4ed9-b2eb-02d31484ff8e.webp	2
77	33	products/e91e700b-5fb1-44ab-b605-f12603fb7cf0.webp	3
79	34	products/668b0f65-f8a4-4322-9c4c-442fda2e1301.webp	2
80	34	products/254516eb-28cd-4bc0-9b9a-742fe01f0941.webp	3
81	37	products/4f100e0d-6312-4e96-b1cc-66b4849da8d7.webp	1
82	37	products/65f3b140-861c-4f47-8c31-51ff49b6d05f.webp	2
83	37	products/29c3e9b4-c239-4e4d-82a4-47c3188020fc.webp	3
84	37	products/3dab3d29-2537-42fc-8333-bd556298ffe0.webp	4
85	38	products/e9209ad1-f23f-4406-bdc6-4a3a34879eb8.webp	1
86	38	products/8a077c95-e5c0-4750-aaa6-6c048901313b.webp	2
87	38	products/70e10cf6-db68-4c31-8f53-b257ef6852de.webp	3
88	38	products/8b90923a-907d-4f1d-802b-8cd437b55b47.webp	4
89	39	products/8962f045-3828-413d-9209-ce025ea5fdd5.webp	1
90	39	products/ac3f85ec-b80d-4504-8891-c0b9b518dcf4.webp	2
91	39	products/b1bb3885-99fe-4c51-8fa1-24be2905af3e.webp	3
92	40	products/21d8a5b6-fb1e-491b-bbe4-02016e649590.webp	1
93	40	products/0c46164a-7df0-42e6-8303-7577f6949c23.webp	2
94	40	products/a5bafca9-ba0e-4fd1-b292-d82236721eb5.webp	3
95	40	products/0c3b7eca-f12c-496f-bc88-70d91d501adc.webp	4
96	41	products/9e273664-5ed6-43c3-b5ae-1644f8513b23.webp	1
97	41	products/6f0f136d-107e-435b-8197-1df096de09ed.webp	2
98	41	products/d5835170-8dd3-49bb-be2f-5aebbe0d899b.webp	3
99	42	products/4b3a0f0f-94b0-432e-a0e4-70f8742f33f9.webp	1
100	42	products/325cfd8c-5dc8-45ab-beb6-3f4a1f420bcb.webp	2
101	43	products/cf71140f-f745-4215-8ae9-fcd2c029b5fc.webp	1
102	43	products/dc5a1d76-e828-4ff3-9f21-915e867a14e6.webp	2
103	43	products/b1122bd6-5ddf-4b62-bd4c-b5a99fc1769b.webp	3
104	47	products/0e5460c4-7f90-4d6c-9b6c-b074b96705c7.webp	1
105	47	products/ee49f588-f744-42c5-a725-66ccd4ebc36e.webp	2
106	47	products/ea9fa01c-de3d-43f4-974f-c99df584571a.webp	3
\.


--
-- Data for Name: processed_kafka_event; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.processed_kafka_event (event_id, processed_at) FROM stdin;
1599e34a-b0bc-4ee1-b2c8-62ade45c2f65	2026-12-28 17:29:11.331026+00
5afd373a-f06a-49c8-b870-3d3c91bbe43b	2026-12-28 17:42:31.163106+00
b0037445-fffb-4192-a5f9-c5c159a6e4d6	2026-12-28 18:05:34.381949+00
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product (id_product, name_product, id_brand, id_category, description, characteristic, sku, price, count_product, count_reserved, is_active, created_at, updated_at) FROM stdin;
23	Samsung Galaxy S23 Ultra 12/256 ГБ	2	2	Флагманский смартфон с мощным процессором Snapdragon 8 Gen 2, камерой 200 Мп, динамическим экраном AMOLED 6.8" и аккумулятором 5000 мАч	{"ram": "12 GB", "color": "Phantom Black", "screen": "6.8 inch", "battery": "5000 mAh", "storage": "256 GB"}	SM-S918BZKGEAC	89990.00	15	2	t	2026-12-16 10:37:43.709447+00	2026-12-16 10:37:43.709447+00
24	Ноутбук Lenovo IdeaPad 3 15IAU7	7	3	Надежный ноутбук для учебы и офисной работы. Экран 15.6 дюймов Full HD, быстрый SSD-накопитель и предустановленная Windows 11.	{"os": "Windows 11", "cpu": "Intel Core i5-1235U", "gpu": "Intel Iris Xe", "ram": "16 GB", "storage": "512 GB SSD"}	82H802HCRK	54500.00	8	3	t	2026-12-16 10:44:46.734344+00	2026-12-16 10:44:46.734344+00
25	Смартфон Samsung Galaxy S25 Ultra	2	2	Откройте для себя новый уровень технологий с смартфоном Samsung Galaxy S25 Ultra в элегантном черном цвете. Этот телефон смартфон — ваш идеальный спутник, который сочетает в себе мощность и стиль.	{"ram": "12 GB", "storage": "256 GB"}	31HH-I01	90100.00	21	11	t	2026-12-17 11:06:14.892229+00	2026-12-17 11:06:14.892229+00
27	Honor 8x	11	2	Смартфон HONOR 8 в корпусе цвета Black. Оснащен 12 ГБ оперативной памяти и 256 ГБ встроенной памяти. Модель 51109CHAW.	{"ram": "12 GB", "color": "Black", "model": "51109CHAW", "storage": "256 GB"}	5109CHAW-10	29500.00	5	2	t	2026-12-18 12:49:49.968946+00	2026-12-18 12:49:49.968946+00
5	Logitech MX Master 3S	5	10	Беспроводная мышь Logitech MX Master 3S Graphite предназначена для управления правой рукой. На корпусе сделаны противоскользящие рельефные поверхности.	{"dpi": 8000, "color": "Graphite", "connection": "Bluetooth"}	LOG-MX3S	7599.00	80	0	t	2026-12-09 16:45:10.535919+00	2026-12-19 13:00:17.651039+00
8	HP 24 Monitor	8	7	Профессиональный 24-дюймовый монитор HP Z24i бизнес-класса на базе высококачественной AH-IPS матрицы.	{"size": "24 inch", "resolution": "1920x1080", "refresh_rate": "75Hz"}	HP-MON-24	19659.00	5	1	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:55:06.8979+00
9	JBL Flip 6	9	4	JBL Flip 6 — оригинальная портативная беспроводная колонка JBL в цвете «черный». Фирменное звучание JBL Pro Sound: насыщенные басы, чистые средние и детализированные высокие частоты в компактном корпусе. 	{"color": "Black", "connection": "Bluetooth", "waterproof": "IP67"}	JBL-FLIP6	8899.00	12	6	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:55:31.532399+00
7	Lenovo IdeaPad 5	7	3	Ноутбук Lenovo IdeaPad Slim 3 15IRH10 (83K100VDIN) — это идеальный баланс портативности и высокой производительности для работы, учебы и повседневных задач.	{"ram": "16GB", "display": "15.6 inch", "storage": "512GB SSD"}	LEN-IP5-16	69999.00	14	0	t	2026-12-09 16:45:10.535919+00	2026-12-19 13:00:59.727266+00
10	Dell XPS 15	10	3	Ноутбук Dell 15 — это надежное и стильное устройство, которое отлично подойдет для повседневного использования. Он сочетает в себе удобство и функциональность, позволяя легко справляться с повседневными задачами, будь то работа, учеба или развлечения	{"ram": "32GB", "display": "15.6 inch", "storage": "1TB SSD"}	DELL-XPS15	61299.00	10	0	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:55:59.965027+00
20	Sony INZONE M9 27" 4K Gaming Monitor	3	7	27-дюймовый игровой монитор с 4K IPS-матрицей, частотой обновления 144 Гц и временем отклика 1 мс. Поддержка HDR600, полный охват DCI-P3, HDMI 2.1 и DisplayPort 1.4.	{"hdr": "HDR600", "panel": "IPS", "ports": "HDMI 2.1, DisplayPort 1.4, USB-C", "diagonal": "27", "resolution": "3840x2160", "refresh_rate": "144 Hz", "response_time": "1 ms"}	SNY-M9-27-4K	15499.00	30	11	t	2026-12-15 13:19:08.928591+00	2026-12-28 15:44:56.31297+00
26	Смартфон HONOR 600 12/256GB Gold	4	2	Смартфон HONOR 600 в корпусе цвета Gold. Оснащен 12 ГБ оперативной памяти и 256 ГБ встроенной памяти. Модель 5109CHAW.	{"ram": "12 GB", "color": "Gold", "model": "5109CHAW", "storage": "256 GB"}	5109CHAW	59990.00	10	6	t	2026-12-18 12:07:48.094623+00	2026-12-28 17:29:10.427939+00
18	Google Pixel 10 Pro	3	2	Смартфон Google Pixel 11 12 ГБ/256 ГБ Frost: процессор Google Tensor G6, Android 17 и 7 лет обновлений, экран 6.3" Actua 60-120 Гц, основная камера 48 Мп с телеобъективом 5x, беспроводная зарядка Pixelsnap до 25 Вт, защита IP68.	{"ram": "16 GB", "color": "Obsidian", "storage": "256 GB"}	GOOGLE-PIXEL-10-PRO	89990.00	20	7	t	2026-12-12 13:14:36.143454+00	2026-12-19 12:58:45.880379+00
4	Xiaomi Redmi Note 13	4	2	REDMI Note 17 — надёжный смартфон с большой автономностью, ярким AMOLED-дисплеем и защитой, рассчитанный на комфортное использование в работе, общении и развлечениях.	{"color": "Black", "display": "6.67 inch", "storage": "256GB"}	XIA-RN13-256	28990.00	10	3	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:59:59.912377+00
2	Samsung Galaxy S24	2	2	Черный смартфон Samsung Galaxy S24 FE 256 ГБ надежно защищен от попадания внутрь брызг и пыли. Покрытие Corning Gorilla Glass Victus+ оберегает дисплей от царапин и сколов при случайном падении.	{"color": "Gray", "display": "6.2 inch", "storage": "256GB"}	SAM-S24-256	29999.00	3	0	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:54:09.12677+00
1	iPhone 15	1	2	Встречайте смартфон Apple iPhone 15. Он не оставит вас в беде благодаря экстренному оповещению через спутник и функцию определения аварии. Помощь придет в самый нужный момент.	{"color": "Black", "display": "6.1 inch", "storage": "128GB"}	APL-IP15-128	62999.00	8	2	t	2026-12-09 16:45:10.535919+00	2026-12-19 12:54:33.785664+00
6	ASUS TUF Gaming A15	6	3	Добейтесь успеха в любом соревновании и займите верхние строчки списка лидеров с помощью игровых ноутбуков TUF. Выберите из множества высокопроизводительных компонентов, скрытых в изящном минималистичном корпусе, 	{"gpu": "RTX 4060", "ram": "16GB", "storage": "512GB SSD"}	ASUS-TUF-A15	176765.00	7	4	t	2026-12-09 16:45:10.535919+00	2026-12-19 13:00:38.560999+00
28	Ноутбук Apple MacBook Air 13	1	3	Ноутбук Apple MacBook Air 13 (M5, 10C CPU/8C GPU, 2026), 16 ГБ, 512 ГБ SSD, небесно-голубой	{"os": "macOS", "cpu": "10 ядер (4P + 6E)", "gpu": "8 ядер", "ram": "16 ГБ", "ssd": "512 ГБ", "name": "MacBook Air 13 (M5, 2026)", "wifi": "Wi-Fi 7", "color": "Небесно-голубой", "ports": "2× Thunderbolt 4, MagSafe 3, 3.5 мм", "camera": "12 МП Center Stage", "weight": "1.23 кг", "battery": "до 18 ч видео", "display": "13.6\\" Liquid Retina, 2560×1664, 500 нит", "bluetooth": "Bluetooth 6"}	X20-AL1-AP	225165.00	10	5	t	2026-12-22 15:38:06.160257+00	2026-12-22 15:38:06.160257+00
29	Смартфон Samsung Galaxy Z Fold8 Ultra 12+512GB графитовый	2	2	Настоящая уверенность обретает форму с новым Galaxy Z Fold8 Ultra.\nУльтрамощное устройство, которое справляется со всеми задачами и легко\nуправляет несколькими процессами одновременно.	{"os": "Android 17, One UI 9", "cpu": "Snapdragon 8 Elite Gen 5 for Galaxy", "ram": "12 ГБ", "name": "Samsung Galaxy Z Fold8 Ultra", "color": "Графитовый", "weight": "215 г", "battery": "5000 мАч, зарядка 45 Вт", "storage": "512 ГБ", "main_screen": "8.0\\" Dynamic AMOLED 2X, 2504×2256, 120 Гц", "rear_camera": "200 МП (широкоугольная) + 50 МП (сверхширокоугольная) + 10 МП (телефото, 3x)", "cover_screen": "6.5\\" Dynamic AMOLED 2X, 1080×2520, 120 Гц", "front_camera": "10 МП (внешняя) + 10 МП (внутренняя)", "water_resistance": "IP48", "thickness_unfolded": "4.1 мм"}	S02-SA-XK-L1	210000.00	6	2	t	2026-12-22 15:46:51.836201+00	2026-12-22 15:46:51.836201+00
31	Смарт-часы Xiaomi REDMI Watch 6 серый	4	8	Не думайте о заряде, оставайтесь на связи.\nОснащённый аккумулятором высокой ёмкости 550 мАч, он обеспечивает исключительное время автономной работы. Одного заряда хватит на короткую командировку, обеспечивая спокойствие и постоянную связь.	{"gps": "Встроенный GNSS (GPS, Galileo, GLONASS, BeiDou, QZSS)", "name": "Смарт-часы Xiaomi REDMI Watch 6", "color": "Серебристо-серый", "weight": "31 г", "battery": "550 мАч, до 24 дней (лёгкое использование) / 12 дней (обычное)", "display": "2.07\\" AMOLED, 432×514, 60 Гц, пик 2000 нит", "sensors": "Пульсометр, SpO₂, акселерометр, гироскоп, компас, датчик освещённости", "bluetooth": "Bluetooth 5.4, поддержка Bluetooth-звонков", "dimensions": "46.45 × 40.03 × 9.94 мм", "compatibility": "Android 8.0+ / iOS 14.0+", "water_resistance": "5ATM"}	XI-W-76-1	8490.00	15	6	t	2026-12-22 15:59:37.365878+00	2026-12-22 15:59:37.365878+00
30	Холодильник Side-by-Side Xiaomi Mijia MRC62ESSMPAKZ, двухкамерный, двухдверный	4	\N	Двухкамерный холодильник Side by Side Xiaomi Mijia MRC62ESSMPAKZ — вместительное и технологичное решение для современного дома, объединяющее полезный объем 603 л, инверторный компрессор, систему No Frost и умное управление.	{"name": "Холодильник Side-by-Side Xiaomi Mijia MRC62ESSMPAKZ", "type": "двухкамерный, двухдверный (Side-by-Side)", "color": "серебристый", "defrost": "No Frost", "features": ["Wi-Fi управление (Xiaomi Home)", "суперохлаждение", "суперзаморозка", "блокировка от детей", "антибактериальный фильтр Ag+", "сигнал открытой дверцы", "нулевой зазор дверцы"], "noise_db": 35, "weight_kg": 84, "compressor": "инверторный", "energy_class": "A+", "dimensions_cm": "91 × 71.5 × 177 (Ш×Г×В)", "total_volume_l": 603, "fridge_volume_l": 385, "freezer_volume_l": 218, "freezing_capacity_kg_per_day": 14}	XIO-1-09-AL	109650.00	6	0	t	2026-12-22 15:56:11.263167+00	2026-12-22 15:56:11.263167+00
3	Sony WH-1000XM5	3	4	Bluetooth-гарнитура Sony WH-1000XM5 использует охватывающие мягкие амбушюры и фиксируется на оголовье. Поворотная конструкция чашек позволяет удобно транспортировать и хранить устройство, не повреждая его. 	{"type": "Wireless", "color": "Black", "battery": "30 hours"}	SONY-WH1000XM5	25000.00	8	2	t	2026-12-09 16:45:10.535919+00	2026-12-28 17:43:09.232495+00
32	Стиральная машина LG F10B8ND	12	13	Узкая стиральная машина LG F10B8ND В отличие от обычных стиральных машин, барабан LG обладает широким набором вариантов вращения, максимально адаптированных к различным типам ткани и степени загрязнения белья. 	{"name": "Стиральная машина LG F10B8ND", "type": "фронтальная загрузка, отдельностоящая", "color": "белый", "motor": "Инверторный Direct Drive", "features": ["Smart Diagnosis", "Защита от детей", "Очистка барабана", "Контроль пенообразования", "Автовзвешивание", "Отложенный старт 3–19 ч", "Регулируемые опоры"], "programs": 13, "weight_kg": 59, "spin_class": "B", "technology": "6 Motion DD", "wash_class": "A", "capacity_kg": 6, "energy_class": "A+++", "max_spin_rpm": 1000, "dimensions_cm": "60 × 44 × 85 (Ш×Г×В)", "noise_spin_db": 74, "noise_wash_db": 56, "annual_water_l": 9500, "annual_energy_kwh": 150, "water_per_cycle_l": 56}	LG-8K-WS	35990.00	7	2	t	2026-12-22 16:11:34.53925+00	2026-12-22 16:11:34.53925+00
33	Стиральная машина LG F1296NDS1 белый	12	13	Стиральная машина LG F1296NDS1 станет практичным решением вопроса с чистотой белья даже в небольшой ванной. Ее ширина и глубина составляют 60 и 44 см соответственно. При этом за один раз прибор способен очистить до 6 кг белья за цикл	{"вес": "58 кг", "тип": "стиральная машина с фронтальной загрузкой", "цвет": "белый", "бренд": "LG", "отжим": "до 1200 об/мин", "модель": "F1296NDS1", "глубина": "44 см", "функции": "защита от протечек, блокировка от детей, отложенный старт, контроль пенообразования", "габариты": "60 × 85 × 44 см", "гарантия": "1 год", "программы": "14 программ (хлопок, синтетика, деликатная, шерсть, быстрая 30 мин и др.)", "технологии": "Direct Drive, 6 Motion, Smart Diagnosis", "управление": "электронное, LED-дисплей", "расход воды": "56 л/цикл", "уровень шума": "54 дБ при стирке / 74 дБ при отжиме", "загрузка белья": "6 кг", "энергопотребление": "класс A++"}	SA-1MN	38990.00	5	1	t	2026-12-26 10:13:51.781359+00	2026-12-26 10:13:51.781359+00
34	Стиральная машина DEXP WF-7B1H серый	13	13	Стиральная машина DEXP WF-7B1H серого цвета вмещает до 7 кг белья. Расход воды составляет всего 48 литров благодаря технологии автовзвешивания – она автоматически подстраивает объем воды и длительность стирки под вес загруженных вещей. 	{"вес": "около 62 кг", "тип": "стиральная машина с фронтальной загрузкой", "цвет": "серый", "бренд": "DEXP", "отжим": "до 1000 об/мин", "модель": "WF-7B1H", "глубина": "около 56 см", "функции": "защита от протечек, блокировка от детей, отложенный старт, контроль пенообразования", "габариты": "60 × 85 × 56 см", "гарантия": "1 год", "программы": "15 программ (хлопок, синтетика, деликатная, шерсть, быстрая, интенсивная и др.)", "технологии": "инверторный двигатель", "управление": "электронное, LED-дисплей", "расход воды": "около 50 л/цикл", "уровень шума": "около 58 дБ при стирке / 76 дБ при отжиме", "загрузка белья": "7 кг", "энергопотребление": "класс A++"}	DXPP0-91	21999.00	10	8	t	2026-12-26 10:19:08.190172+00	2026-12-26 10:19:08.190172+00
37	Вертикальный пылесос, беспроводной с BLDC мотором 470 Вт, Tuvio TVC06S, черный	14	14	Tuvio — бытовая техника и электроника от Яндекс Фабрики для комфортной жизни дома.\n\nВертикальный беспроводной пылесос TVC06S подходит для быстрой, комфортной и эффективной уборки дома.	{"вес": "около 1,6 кг", "тип": "вертикальный беспроводной пылесос", "цвет": "чёрный", "бренд": "Tuvio", "мотор": "BLDC (бесщёточный)", "модель": "TVC06S", "режимы": "3 режима мощности", "насадки": "основная электрощётка, щелевая, для мягкой мебели, маленькая щётка", "питание": "аккумулятор", "гарантия": "1 год", "мощность": "470 Вт", "фильтрация": "циклонная + HEPA-фильтр", "особенности": "лёгкий корпус, съёмный аккумулятор, настенная док-станция", "пылесборник": "контейнер, около 0,6 л", "время работы": "до 50 мин (в эко-режиме)", "уровень шума": "около 78 дБ", "время зарядки": "около 4–5 ч"}	SA-99UI	16990.00	10	5	t	2026-12-26 10:29:04.091503+00	2026-12-26 10:29:04.091503+00
38	Вертикальный пылесос Polaris PVCS 6000 Energy WAY PRO серый	17	14	Благодаря вертикальному пылесосу Polaris PVCS 6000 Energy Way Pro, оснащенному особой щеткой с электроприводом, вы сможете эффективно убираться в квартире, прилагая для этого минимум усилий. 	{"вес": "около 1,5 кг", "тип": "вертикальный беспроводной пылесос", "цвет": "серый", "бренд": "Polaris", "мотор": "BLDC (бесщёточный)", "модель": "PVCS 6000 Energy WAY PRO", "режимы": "3 режима мощности", "насадки": "электрощётка, щелевая, для мягкой мебели, маленькая щётка", "питание": "аккумулятор", "гарантия": "1 год", "мощность": "около 400 Вт", "фильтрация": "циклонная + HEPA-фильтр", "особенности": "лёгкий корпус, съёмный аккумулятор, настенная док-станция, LED-подсветка", "пылесборник": "контейнер, около 0,5 л", "время работы": "до 60 мин (в эко-режиме)", "уровень шума": "около 78 дБ", "время зарядки": "около 4–5 ч"}	PS7LL-11	15999.00	3	2	t	2026-12-26 10:32:32.892049+00	2026-12-26 10:32:32.892049+00
40	Холодильник с морозильником LG GA-B509MLSL серый	12	11	Холодильник LG GA-B509MLSL представлен в сером корпусе размерами 59.5x203x68.2 см и является эталоном практичности и стиля. В оформлении прибора нет ничего лишнего: он выполнен в строгом корпусе и содержит дисплей в верхней его части.	{"вес": "около 73 кг", "тип": "двухдверный холодильник с нижней морозильной камерой", "цвет": "серый", "бренд": "LG", "полки": "стеклянные, регулируемые", "модель": "GA-B509MLSL", "функции": "Total No Frost, Multi Air Flow, DoorCooling+, экспресс-заморозка, режим отпуска", "габариты": "59,5 × 186 × 68,5 см (Ш×В×Г)", "гарантия": "1 год (на компрессор — до 10 лет)", "компрессор": "инверторный Linear Compressor", "охлаждение": "No Frost", "управление": "электронное, LED-дисплей", "общий объём": "около 384 л", "уровень шума": "около 36 дБ", "дополнительно": "ящики для овощей и фруктов, полка для бутылок, лоток для яиц", "энергопотребление": "класс A++", "морозильная камера": "около 124 л", "холодильная камера": "около 260 л"}	KD-LG-201	52999.00	10	9	t	2026-12-26 10:43:07.592491+00	2026-12-26 10:43:07.592491+00
41	Холодильник Haier	18	11	Холодильник Haier CEF538CWG общим объемом 368 л потребляет за год 390 кВт*ч электроэнергии.	{"тип": "холодильник (типовая модель)", "цвет": "белый", "бренд": "Haier", "функции": "быстрая заморозка, регулируемые полки, ящики для овощей, лоток для яиц", "габариты": "около 60 × 170 × 65 см (Ш×В×Г)", "гарантия": "1 год", "охлаждение": "No Frost", "управление": "электронное", "общий объём": "около 300–350 л", "уровень шума": "около 38 дБ", "энергопотребление": "класс A++", "морозильная камера": "нижняя, около 80–100 л"}	QO-1MN	48550.00	4	2	t	2026-12-26 10:50:43.661106+00	2026-12-26 10:50:43.661106+00
42	Смарт-часы Xiaomi Watch S4 41мм Milanese Strap (золото заката)	4	8	Смарт-часы Xiaomi Watch S4 Milanese Strap Gold оснащены круглым циферблатом с матрицей AMOLED. Диаметр сенсорного экрана 1,32 дюйма обеспечивают четкость изображения.	{"GPS": "встроенный", "вес": "около 32 г (без ремешка)", "тип": "смарт-часы", "цвет": "золото заката", "бренд": "Xiaomi", "связь": "Bluetooth, NFC", "экран": "AMOLED, около 1,32\\", всегда включённый дисплей", "защита": "5 ATM", "модель": "Watch S4", "датчики": "пульс, SpO2, сон, стресс, акселерометр, гироскоп", "ремешок": "Milanese Strap (миланская петля)", "функции": "уведомления, звонки, 150+ спортивных режимов, мониторинг здоровья, циферблаты", "габариты": "около 41 × 41 × 10 мм", "гарантия": "1 год", "аккумулятор": "до 15 дней (типовое использование)", "совместимость": "Android, iOS", "размер корпуса": "41 мм"}	LK1-JM	14590.00	6	2	t	2026-12-26 10:56:53.802122+00	2026-12-28 18:06:08.16368+00
39	Робот-пылесос Xiaomi Robot Vacuum X20+ белый	4	14	Робот-пылесос Xiaomi Robot Vacuum X20+ оснащен функциями сухой и влажной уборки. Благодаря силе всасывания 6000 Па он справляется со сбором пыли, крошек, волос, шерсти. 	{"тип": "робот-пылесос с базовой станцией самоочистки", "база": "самоочистка контейнера, мойка и сушка швабры, дозаправка водой", "цвет": "белый", "бренд": "Xiaomi", "модель": "Robot Vacuum X20+", "питание": "аккумулятор, около 5200 мА·ч", "гарантия": "1 год", "навигация": "LDS-лазер + датчики препятствий", "управление": "приложение Mi Home, голосовые ассистенты", "особенности": "карта помещений, зоны и запретные зоны, ковры, расписание", "пылесборник": "контейнер около 0,4 л + мешок в базе", "время работы": "до 180 мин", "уровень шума": "около 65 дБ", "влажная уборка": "да, резервуар для воды, подъём швабры", "габариты робота": "около 350 × 350 × 100 мм", "мощность всасывания": "до 6000 Па"}	XIO-00-LK	38999.00	7	6	t	2026-12-26 10:36:48.473324+00	2026-12-28 15:44:56.348988+00
43	Смарт-часы Samsung Galaxy Watch8 40mm LTE, графитовый	2	8	Смарт-часы Samsung Galaxy Watch8, цвет графитовый весом 30 г и габаритами 42,7х40,4х8,6 мм выполнены из нержавеющей стали и оснащены полноцветным экраном яркостью до 3000 нит, хорошо читаемым при любом внешнем освещении. 	{"GPS": "встроенный (GPS/ГЛОНАСС/Beidou/Galileo)", "вес": "около 30 г (без ремешка)", "тип": "смарт-часы", "цвет": "графитовый", "бренд": "Samsung", "связь": "LTE (eSIM), Bluetooth, Wi-Fi, NFC", "экран": "Super AMOLED, около 1,2\\", всегда включённый дисплей", "защита": "5 ATM + IP68, MIL-STD-810H", "модель": "Galaxy Watch8", "датчики": "пульс, SpO2, ЭКГ, сон, стресс, температура кожи, акселерометр, гироскоп, барометр", "функции": "уведомления, звонки, Samsung Pay, спортивные режимы, мониторинг здоровья, Wear OS", "габариты": "около 40 × 40 × 9 мм", "гарантия": "1 год", "аккумулятор": "около 300 мА·ч, до 30–40 ч", "совместимость": "Android (Samsung Galaxy)", "размер корпуса": "40 мм"}	SM-R9XX	20999.00	7	4	t	2026-12-26 10:59:30.242381+00	2026-12-28 15:49:12.634961+00
47	Клавиатура проводная + беспроводная AULA F75 цвет белый	19	9		{"вес": "около 800 г", "тип": "механическая клавиатура", "цвет": "белый", "бренд": "AULA", "модель": "F75", "формат": "75% (компактная, около 80 клавиш)", "габариты": "около 330 × 140 × 40 мм", "гарантия": "1 год", "подсветка": "RGB", "аккумулятор": "около 4000 мА·ч", "особенности": "съёмный кабель, подавление шума, программирование клавиш", "подключение": "проводное (USB-C) + беспроводное (2.4 ГГц, Bluetooth)", "переключатели": "механические (hot-swap)", "совместимость": "Windows, macOS, Android, iOS"}	AULA-F75-WH	3999.00	2	2	t	2026-12-26 11:07:29.611695+00	2026-12-28 17:43:09.253586+00
\.


--
-- Data for Name: review; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.review (id_review, id_client, id_product, description_review, photo_key, rating, created_at) FROM stdin;
2	2	2	Great performance and good camera.	reviews/2/photo.jpg	5	2026-12-09 16:45:28.744013+00
3	3	3	Very comfortable headphones with excellent sound.	\N	5	2026-12-09 16:45:28.744013+00
4	4	4	Good phone for its price.	\N	4	2026-12-09 16:45:28.744013+00
5	5	5	One of the best mice I have ever used.	\N	5	2026-12-09 16:45:28.744013+00
6	6	6	Powerful laptop for gaming.	reviews/6/photo.jpg	5	2026-12-09 16:45:28.744013+00
7	7	7	Good laptop for work and study.	\N	4	2026-12-09 16:45:28.744013+00
8	8	8	Nice monitor with clear picture.	\N	4	2026-12-09 16:45:28.744013+00
9	9	9	Great sound and battery life.	\N	5	2026-12-09 16:45:28.744013+00
10	10	10	Premium laptop with excellent build quality.	\N	5	2026-12-09 16:45:28.744013+00
11	11	1	Красивый цвет,  телефон прекрасно работает	reviews/28cc2c86-6d3c-4554-83d8-2c783255982d.jpg	5	2026-12-25 11:54:32.711063+00
12	11	28	Достоинства\nУдобный.  Мой первый MacOS. Легко разобрался в управлении. Долго держит заряд. Лёгкий. Способен вообще на что угодно. Кодирование, игры, музыка, слайдинг и так далее. Очень понравилось, не жалею о покупке. Чуток пришлось разобраться. Много чего нету в апп сторе. Советую при покупке сразу иметь хороший обход.\n\nНедостатки\nПока не выявил, хорошее устройство.\n\nКомментарий\nДокупил к нему чехол. Советую Wiwo или что то похожее. Очень качественный и удобный чехол. Очень хорошо бережёт при переноске. \nЗарядку держит, просто прекрасно. Сегодня на 31.10.26, сижу с 8 утра по 16:44, со 100%, подзарядил 2 раза пока мылся, но ниже 50% не опускался\nТак же насчёт игр. Их на самом деле куча. Но я посоветую всё таки иметь комп, чтобы через стим просто сделать ретранслятор. Очень удобно	reviews/a702a0f8-70d9-4ef1-832c-4a922172007f.jpg	5	2026-12-25 12:05:01.359588+00
13	11	31	Достоинства\nДолго держат заряд. Хорошее качество звонков\n\nНедостатки\nПока не выявила\n\nКомментарий\nХорошие смарт часы,  решила подарить и маме такие) на руке не чувствуются, вибрация хорошая. Уведомления приходят со всех приложений. Рекомендую.	reviews/32b0c12e-eb78-4c87-b811-755afc5158d7.jpg	4	2026-12-25 12:11:57.000806+00
14	11	18	Достоинства\nКачественный хороший.\n\nНедостатки\nНе греется как пишут.\n\nКомментарий\nЧистый Android, прекрасная камера. Лучше чем Galaxy s24.	reviews/f6277765-ec5c-4c98-9c02-c7ad1b1590cf.jpg	5	2026-12-25 12:15:15.245413+00
15	11	25	Комментарий: Пломбы все на месте, сразу покупайте чехол и стекло. Отпечатки на нём просто шикарные остаются. Так же могу сказать он не синий, а светло-сиреневый. Есть автоматические установки которые в РФ не доступны.	reviews/21b8169c-58f9-4904-898f-c51d3d45e186.webp	5	2026-12-25 12:35:29.997449+00
23	18	25	Достоинства\nПроизводительность, камеры, батарея\n\nНедостатки\nЭкран и отпечаток пальца\n\nКомментарий\nНе критично, но экран на а54 был более насыщен оттенками, отклик на отпечаток хуже, распознавание лица лучше.	reviews/9a146718-d650-4b0f-8713-1020c850f28a.jpg	4	2026-12-25 12:58:42.272102+00
24	11	32	Достоинства\nВсе работает четко\n\nКомментарий\nВстроили в кухню сняв крышку	reviews/ea9f6f28-042f-4715-a367-6f7b8251b940.jpg	5	2026-12-25 13:00:56.789357+00
25	18	9	Достоинства\nЗвук, Вид, Качество сборки\n\nНедостатки\nНе обнаружил\n\nКомментарий\nОтличная колонка , купил Flip 6 так как владею более 5лет jbl flip5 . Играет шикарно , читал отзывы , что аккумулятор быстро садиться, я этого не заметил .	reviews/40e0ccc7-bbb6-4780-b843-fcef0c69ac21.jpg	5	2026-12-25 13:02:14.330153+00
26	11	24	Достоинства\n1080p, 60гц с копейками\nDolby audio с сайта леново\n\nНедостатки\nДрайвера для сетевой карты нужно отдельно качать с сайта производителя, переносить через флешку\n\nКомментарий\nВыбирал между этим и ASUS ExpertBook B1402CBA-EB0604W, MAIBENBEN'ом P455 и 555'ыми. 455-ый отпал из-за того что алюминиевый (У алюминия пленка, его нельзя чистить агрессивными химикатами), белый легко пачкается, а асус.. не помню чем, но чем-то тоже не понравился. В итоге остановились на леново	reviews/f74b899f-3fe9-419b-bc37-b52b36cf9c63.jpg	4	2026-12-25 13:04:24.594645+00
27	18	33	Комментарий\nУстановила, подключила, при первом запуске на пустую всё хорошо, но если закидываешь бельё/вещи то при отжиме она вся дрыгается и барабан ходуном (транспортировочные выкручены, выставлена четко по уровню!) Что делать с этим пока не знаю. Есть мысль что возможно брак какой-то, амортизаторы может не качественные или что, но как будто бы барабан не должен так раскачиваться вперёд/назад\n\nСтирает действительно тихо, да чуть громковато набирает воду, но у нас и прошлая Самсунг набирала примерно также. По функциям меня устраивает. \n\nНемного присутствует запах то ли пластика, то ли чего при нагревании. Надеюсь что это пройдёт. Пластик прям вот как будто самый дешевый, есть люфты в сборке, кнопки кажется нажмёшь и они продавятся вовнутрь. Прям создаётся впечатление что какая-то она вся хлипенькая. Прошлая машинка Самсунг гораздо добротнее сделана. \n\nТакже царапину обнаружила на люке, при осмотре во время доставки не увидела к сожалению её. Не критично конечно, но обидненько. \n\nВпечатления пока двоякие честно говоря. Если всё остальное еще куда не шло, но вот тряска во время стирки/отжима очень напрягает	reviews/95b7749c-4e92-43c4-a52c-a33fed383cc1.jpg	3	2026-12-26 10:15:54.222682+00
28	18	34	Достоинства\nВнешний вид. Цена- качество!\n\nНедостатки\nНет.\n\nКомментарий\nОтличная сборка и комплектация. Технические характеристики полностью соответствуют описанию. Рекомендую!	reviews/4e1d9230-dab0-4499-96fb-09cf39f64870.jpg	5	2026-12-26 10:20:21.652614+00
29	18	37	Плюсы: это находка, все супер. очень довольна\nМинусы: пока нет\nКомментарий: тихо работает	\N	5	2026-12-26 10:29:55.366763+00
30	18	38	Достоинства\nБеспроводной и мощный\n\nНедостатки\nНет\n\nКомментарий\nОтличный пылесос. Всегда в доступе - всегда нужен. Для моей однушки вполне хватает на минимуме пропылесосить полы и на второй скорости всасывания - полки и поверхности. Да, да, я пыль тряпкой не собираю. В этом и вся прелесть беспроводного пылесоса - можно все поверхности им убрать. У меня двое детей: крошки и мусор с улицы регулярно, еще и кот. Шерсть собирает отлично, коврик в туалете на третьей скорости прям поднимает. Не тяжелый - детей приучаю к порядку: намусорил - убрал. Очень удобен в руке, насадки все отличные, маневренный. Контейнер чистить легко, все можно промыть и высушить. Совсем не шумный, пластик добротный, подсветка топ. На фото его временное местообитание. Держатель к стене еще не вешала - жду мужа с командировки, будет компактно висеть за дверью. Это просто сказка - взял и можно пылесосить где угодно и никаких проводов. Всем рекомендую!	reviews/ca3592bb-74fc-4275-ade6-2d2b77b919a9.jpg	5	2026-12-26 10:33:39.286227+00
31	18	39	Достоинства\nпосле предыдущей модели очень тихий, самостоятельный, моет пылесосит, покупкой довольна	reviews/8df0975f-f34d-4e3c-92f2-f6f55687c5ed.jpg	5	2026-12-26 10:38:24.191316+00
32	18	40	Достоинства\nсупер все отлично без 👏👍👍👍\n\nНедостатки\nнету\n\nКомментарий\nхорошая доставка , хороший холодильник	reviews/e23e6a10-1a26-4b5a-a22b-65358f80b4c0.jpg	5	2026-12-26 10:46:46.624848+00
33	18	41	Плюсы: Работает нормально, температура меняется при регулировке\nМинусы: Новый при первом запуске очень сильно греется и был стук через одну - пять минут как молотком внутри. Подождал дня 4 вызвал мастера, сказали через неделю будет. Но за это время все прошло.\nКомментарий: Трёх боковых полок явно мало,хотя бы 4 и большую кастрюлю не поставить надо стекло убирать.	reviews/c7c8fe88-38b6-4e58-b35f-a583a3507302.webp	5	2026-12-26 10:53:22.084949+00
34	18	42	Плюсы: Приятный цвет Milanese + Sunset Gold. Визуальная компактность и более классический вид за счёт непосредственного крепления проушин к корпусу. Фирменная невскрытая упаковка в блистере. Магнитный замок на ремешке с произвольным позиционированием.\nМинусы: Конечно в толшину немного великоват, но на грани. Нет возможности заранее на них посмотреть вживую до покупки.\nЗарядка контактная; отсутствует wifi - ну да он нужен в основном только для обновлений. Собственно, обновление грузится около получаса %) и потом столько-же обновляется (загрузку можно установить фоновой). Магнитный замок ощущается надёжным, однако может пойти что-то не так.\nБез ведущего устройства (телефон/планшет) они на начальном этапе бесполезны, потом уже можно конечно и отвязать.\nКомментарий: С точки зрения стильного аксессуара (циферблат (а дизайнов несколько) можно перевести в "постоянно включённый" режим) - идеально + дополнительный функционал.	\N	5	2026-12-26 10:57:28.047016+00
35	18	43	Плюсы: Красивые, тикают, аккуратные. гармонично сидят на тонкой руке.\nМинусы: БАТАРЕЯ!!! Если отключить почти всё, то хватает на сутки. Не справляются с должностными обязанностями.	reviews/cb166f67-5a80-44d5-9c46-478fe49f29bd.webp	4	2026-12-26 11:00:56.263972+00
36	18	47	Достоинства\n-увестстая\n-классный тайпинг\n-качественный корпус \n-свитчи смазаны\n\nНедостатки\n-софт на китайском и непонятный\n-иногда из-за софта может быть импут лаг (без софта импата нет)	reviews/f35f9cb5-c49c-4dcd-843f-ffcd3376383b.jpg	4	2026-12-26 11:09:03.983327+00
37	11	26	Достоинства\nКрасивый, стильный, мощная батарея, отличная камера, отличная цветопередача, шустрый, не лагает, грузит всё быстро, можно сделать живое фото, очень много функций в камере, фотографии яркие, красивые, всё устраивает, покупкой довольна.\n\nНедостатки\nНет\n\nКомментарий\n1. Упаковано замечательно, красивая упаковка\n2. Внутри имеется весь комплект как в описание: зарядный блок, шнур, чехол, гарантия, ключ для слота сим карты. \n3. Имеется гарантия на один год. \n4. Телефон стильный, красивый, на нем наклеена сразу защитная пленка от поверхностных повреждений на первое время. Все работает как надо в штатном режиме,все как в обзорах и описании. Телефон поддерживает 2 сим карты, насчёт eSim не знаю, но уверена что тоже поддерживает. Много интересных функций от Ai Ассистента, работает голосовой помощник имеет Magic капсул как у Айфон, в целом очень похож на Айфон, но интерфейс можно подобрать ближе как к Айфон, так и к Андройд. Можно переносить данные с IOS на эту модель, при включении в первый раз он спрашивает об этом. \n5. Качество съёмки и фото не хуже айфона как в ночное время так и в дневное, фронтальная камера делает потрясающие снимки, смотрела обзоры и сама попробовала\n6. Имеются куча подсказок и помощников как от Google так и от Honor. Такие как голосовые помощники Okey Google и Ai ассистент. \n7. Очень плавно все работает, приятная цветапередача. Очень быстро реагирует на команды. Удобно очень держать в руке. \n\nИтог: за такие деньги и качество лучше флагмана найти. Рекомендую. Фото и видео прилагаются.	reviews/ad7089a7-07bb-4aad-b63b-1718df403e28.jpg	5	2026-12-27 13:42:32.897397+00
\.


--
-- Data for Name: review_photo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.review_photo (id_review_photo, photo_key, id_review) FROM stdin;
1	reviews/a702a0f8-70d9-4ef1-832c-4a922172007f.jpg	12
2	reviews/4b54fd63-13f9-4b32-b1cf-25808d955b3b.jpg	12
3	reviews/adae5a80-5eee-4bf7-a8fb-4fbe126f5cad.jpg	12
4	reviews/32b0c12e-eb78-4c87-b811-755afc5158d7.jpg	13
5	reviews/b1e9f27f-f5e0-4e7d-b939-d158babc1076.jpg	13
6	reviews/f6277765-ec5c-4c98-9c02-c7ad1b1590cf.jpg	14
7	reviews/a9e5ba41-5cc6-4f6c-b492-41bd3b08d1bb.jpg	14
8	reviews/21b8169c-58f9-4904-898f-c51d3d45e186.webp	15
9	reviews/2b2e46a2-ad0d-4dbf-be5f-02169f5e2149.webp	15
10	reviews/9a146718-d650-4b0f-8713-1020c850f28a.jpg	23
11	reviews/9390bfd9-d60f-45fd-813c-8ed2f2d2b818.jpg	23
12	reviews/ea9f6f28-042f-4715-a367-6f7b8251b940.jpg	24
13	reviews/a1f395d1-2eb3-4912-a8a4-547d341f6e7c.jpg	24
14	reviews/40e0ccc7-bbb6-4780-b843-fcef0c69ac21.jpg	25
15	reviews/f742067c-5f61-4e69-a251-3176ad45597c.jpg	25
16	reviews/f74b899f-3fe9-419b-bc37-b52b36cf9c63.jpg	26
17	reviews/95b7749c-4e92-43c4-a52c-a33fed383cc1.jpg	27
18	reviews/4e1d9230-dab0-4499-96fb-09cf39f64870.jpg	28
19	reviews/ca3592bb-74fc-4275-ade6-2d2b77b919a9.jpg	30
20	reviews/d53fe75d-4981-4628-bc13-9a8944454fa5.jpg	30
21	reviews/8df0975f-f34d-4e3c-92f2-f6f55687c5ed.jpg	31
22	reviews/e23e6a10-1a26-4b5a-a22b-65358f80b4c0.jpg	32
23	reviews/633f838c-911b-45cc-ad40-e5943e210d55.jpg	32
24	reviews/c7c8fe88-38b6-4e58-b35f-a583a3507302.webp	33
25	reviews/c6246cb8-433e-4a26-9e9d-5549785bc91b.webp	33
26	reviews/7e634e75-4772-4ee9-b64c-76a4566d5b2d.png	33
27	reviews/cb166f67-5a80-44d5-9c46-478fe49f29bd.webp	35
28	reviews/446a8775-e0a5-4bb8-ad00-e9835e691084.jpg	35
29	reviews/f35f9cb5-c49c-4dcd-843f-ffcd3376383b.jpg	36
30	reviews/99dd3c1e-749d-485e-ae8e-2fe04faa00eb.jpg	36
31	reviews/ad7089a7-07bb-4aad-b63b-1718df403e28.jpg	37
32	reviews/31258792-dbb1-474a-b539-8ae9443e3c32.jpg	37
\.


--
-- Data for Name: stock_reservation; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_reservation (id_reservation, id_order, id_product, quantity, status, expires_at, created_at) FROM stdin;
1	1	1	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
2	2	2	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
3	3	3	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
4	4	4	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
5	5	5	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
6	6	6	1	PENDING	2026-12-09 17:16:10.596352+00	2026-12-09 16:46:10.596352+00
7	7	7	1	RELEASED	\N	2026-12-09 16:46:10.596352+00
8	8	8	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
9	9	9	1	CONFIRMED	\N	2026-12-09 16:46:10.596352+00
10	10	10	1	PENDING	2026-12-09 17:16:10.596352+00	2026-12-09 16:46:10.596352+00
11	11	20	1	RESERVED	2026-12-29 15:44:56.17569+00	2026-12-28 15:44:56.17569+00
12	11	39	1	RESERVED	2026-12-29 15:44:56.17569+00	2026-12-28 15:44:56.17569+00
13	11	43	1	RESERVED	2026-12-29 15:44:56.17569+00	2026-12-28 15:44:56.17569+00
14	12	43	1	RESERVED	2026-12-29 15:49:12.601127+00	2026-12-28 15:49:12.601127+00
15	13	26	1	RESERVED	2026-12-29 17:29:10.305398+00	2026-12-28 17:29:10.305398+00
16	14	3	1	CONFIRMED	2026-12-29 17:42:30.009239+00	2026-12-28 17:42:30.009239+00
17	14	47	1	CONFIRMED	2026-12-29 17:42:30.009239+00	2026-12-28 17:42:30.009239+00
18	20	42	1	CONFIRMED	2026-12-29 18:05:32.794407+00	2026-12-28 18:05:32.794407+00
\.


--
-- Name: brand_id_brand_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.brand_id_brand_seq', 19, true);


--
-- Name: category_id_category_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.category_id_category_seq', 15, true);


--
-- Name: client_id_client_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.client_id_client_seq', 18, true);


--
-- Name: customer_order_id_order_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customer_order_id_order_seq', 21, true);


--
-- Name: delivery_address_id_address_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.delivery_address_id_address_seq', 12, true);


--
-- Name: order_item_id_order_item_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_item_id_order_item_seq', 18, true);


--
-- Name: payment_id_payment_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payment_id_payment_seq', 15, true);


--
-- Name: photo_product_id_photo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.photo_product_id_photo_seq', 106, true);


--
-- Name: product_id_product_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.product_id_product_seq', 49, true);


--
-- Name: review_id_review_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.review_id_review_seq', 37, true);


--
-- Name: review_photo_id_review_photo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.review_photo_id_review_photo_seq', 32, true);


--
-- Name: stock_reservation_id_reservation_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.stock_reservation_id_reservation_seq', 18, true);


--
-- Name: brand brand_name_brand_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.brand
    ADD CONSTRAINT brand_name_brand_key UNIQUE (name_brand);


--
-- Name: brand brand_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.brand
    ADD CONSTRAINT brand_pkey PRIMARY KEY (id_brand);


--
-- Name: category category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_pkey PRIMARY KEY (id_category);


--
-- Name: client client_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_email_key UNIQUE (email);


--
-- Name: client client_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_phone_key UNIQUE (phone);


--
-- Name: client client_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_pkey PRIMARY KEY (id_client);


--
-- Name: customer_order customer_order_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT customer_order_pkey PRIMARY KEY (id_order);


--
-- Name: delivery_address delivery_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_address
    ADD CONSTRAINT delivery_address_pkey PRIMARY KEY (id_address);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (id_order_item);


--
-- Name: outbox_event outbox_event_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.outbox_event
    ADD CONSTRAINT outbox_event_pkey PRIMARY KEY (id_event);


--
-- Name: payment payment_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: payment payment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_pkey PRIMARY KEY (id_payment);


--
-- Name: payment payment_transaction_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_transaction_id_key UNIQUE (transaction_id);


--
-- Name: photo_product photo_product_id_product_photo_order_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.photo_product
    ADD CONSTRAINT photo_product_id_product_photo_order_key UNIQUE (id_product, photo_order);


--
-- Name: photo_product photo_product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.photo_product
    ADD CONSTRAINT photo_product_pkey PRIMARY KEY (id_photo);


--
-- Name: processed_kafka_event processed_kafka_event_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.processed_kafka_event
    ADD CONSTRAINT processed_kafka_event_pkey PRIMARY KEY (event_id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id_product);


--
-- Name: product product_sku_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_sku_key UNIQUE (sku);


--
-- Name: review review_id_client_id_product_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_id_client_id_product_key UNIQUE (id_client, id_product);


--
-- Name: review_photo review_photo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_photo
    ADD CONSTRAINT review_photo_pkey PRIMARY KEY (id_review_photo);


--
-- Name: review review_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_pkey PRIMARY KEY (id_review);


--
-- Name: stock_reservation stock_reservation_id_order_id_product_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_reservation
    ADD CONSTRAINT stock_reservation_id_order_id_product_key UNIQUE (id_order, id_product);


--
-- Name: stock_reservation stock_reservation_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_reservation
    ADD CONSTRAINT stock_reservation_pkey PRIMARY KEY (id_reservation);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_outbox_event_pending; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_outbox_event_pending ON public.outbox_event USING btree (created_at) WHERE ((status)::text = 'NEW'::text);


--
-- Name: category category_parent_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_parent_category_id_fkey FOREIGN KEY (parent_category_id) REFERENCES public.category(id_category) ON DELETE SET NULL;


--
-- Name: customer_order customer_order_id_client_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT customer_order_id_client_fkey FOREIGN KEY (id_client) REFERENCES public.client(id_client) ON DELETE RESTRICT;


--
-- Name: delivery_address delivery_address_id_client_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_address
    ADD CONSTRAINT delivery_address_id_client_fkey FOREIGN KEY (id_client) REFERENCES public.client(id_client) ON DELETE CASCADE;


--
-- Name: review_photo fk4ive8h9o64dxsteyaubadcts2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_photo
    ADD CONSTRAINT fk4ive8h9o64dxsteyaubadcts2 FOREIGN KEY (id_review) REFERENCES public.review(id_review);


--
-- Name: order_item order_item_id_order_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_id_order_fkey FOREIGN KEY (id_order) REFERENCES public.customer_order(id_order) ON DELETE CASCADE;


--
-- Name: order_item order_item_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.product(id_product) ON DELETE RESTRICT;


--
-- Name: payment payment_id_order_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_id_order_fkey FOREIGN KEY (id_order) REFERENCES public.customer_order(id_order) ON DELETE RESTRICT;


--
-- Name: photo_product photo_product_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.photo_product
    ADD CONSTRAINT photo_product_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.product(id_product) ON DELETE CASCADE;


--
-- Name: product product_id_brand_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_id_brand_fkey FOREIGN KEY (id_brand) REFERENCES public.brand(id_brand) ON DELETE SET NULL;


--
-- Name: product product_id_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_id_category_fkey FOREIGN KEY (id_category) REFERENCES public.category(id_category) ON DELETE SET NULL;


--
-- Name: review review_id_client_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_id_client_fkey FOREIGN KEY (id_client) REFERENCES public.client(id_client) ON DELETE CASCADE;


--
-- Name: review review_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.product(id_product) ON DELETE CASCADE;


--
-- Name: stock_reservation stock_reservation_id_order_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_reservation
    ADD CONSTRAINT stock_reservation_id_order_fkey FOREIGN KEY (id_order) REFERENCES public.customer_order(id_order) ON DELETE RESTRICT;


--
-- Name: stock_reservation stock_reservation_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_reservation
    ADD CONSTRAINT stock_reservation_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.product(id_product) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict VvaKgIQcG8lIAzMEsDgsWkjZPokCBheRu0XxZuJAJsCqjZOibl6v5qoaBXhITiU

