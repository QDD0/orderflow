# OrderFlow

OrderFlow — интернет-магазин с каталогом товаров, корзиной, избранным и оформлением заказов. Пользователи могут
регистрироваться и входить через JWT или Google, оплачивать заказы, оставлять отзывы и просматривать
историю покупок. Также есть административная панель для управления товарами.

## Технологии

- **Frontend:** Vue 3, Vite, Vue Router, Pinia, Mapbox GL
- **Backend:** Java 17, Spring Boot, Spring Security, Spring Data JPA
- **База данных:** PostgreSQL
- **Интеграции:** Google OAuth2, Backblaze B2, Stripe
- **Обработка событий:** Apache Kafka, Outbox Pattern
- **Запуск:** Docker Compose

## Требования

Для запуска проекта понадобятся:

- Docker Desktop или Docker Engine с Docker Compose.
- Java и Node.js — для ручного запуска.
- Ключи JWT и Backblaze B2.
- Google OAuth credentials — для входа через Google.

## Запуск через Docker

1. Создайте файл `.env` на основе примера:

```powershell
Copy-Item .env.example .env
```

2. Заполните необходимые параметры в `.env`:
    - JWT secret;
    - ключи Backblaze B2;
    - Google OAuth credentials (если нужен вход через Google).

3. Запустите проект:

```bash
docker compose up --build
```

4. Ключ к B2 и Stripe (для оплаты и просмотр фото)

```
B2_ACCESS_KEY_ID=005def429fd2a490000000002
B2_APPLICATION_KEY=K005GwEKgm2xoh0hDko0n0sFvTqr1gw

STRIPE_SECRET_KEY=sk_test_51UqZGr6UEv4hveHaoMizoWLwoVGxsTuGlUfhwD79kNykAc3NHqgsF4Im9EiJ9aPvVU8LecSXdfQZ4CO2175jA9XF00gQybYrXR
STRIPE_WEBHOOK_SECRET=whsec_a6e46ed6b56e1a7519fb17c8493c815539ddf015d9e6bd8f0ec32b4f36916b7b

в папку frontend /.env (для обращение к картам)
VITE_MAPBOX_TOKEN=pk.eyJ1IjoiZGVuZDUxMTA4IiwiYSI6ImNteHoya2R6dTA0NzgyenI2ZHU4b3IzcWQifQ.HM7HwGStYXmHaZuINz6goA
```

После запуска:

- Frontend: http://localhost:5173
- Backend: http://localhost:8080
- PostgreSQL: localhost:5436

Для проверки оплаты 
- карта ``4000056655665556``
- cv ``123``
- год ``12/30``

## Ручной запуск frontend

1. В терминале запустите Frontend:

```bash
cd frontend
npm install
npm run dev
```

После запуска frontend будет доступен по адресу http://localhost:5173.

## Результат
<video src="https://github.com/user-attachments/assets/b666ca81-5ad1-49d9-b78e-0ce147dc741e" width="600" controls></video>
