<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  addToBasket,
  basketQuantity,
  isFavorite as isProductFavorite,
  toggleFavorite as toggleProductFavorite,
} from '@/stores/shop'

const API_URL = '/api'

const product = ref(null)
const route = useRoute()
const activePhoto = ref(null)

const productPhotos = computed(() => product.value?.photos?.filter((p) => p.photoKey) ?? [])

const mainPhoto = computed(() => activePhoto.value ?? productPhotos.value[0] ?? null)

watch(
  product,
  (loaded) => {
    activePhoto.value = loaded?.photos?.find((p) => p.photoKey) ?? null
  },
  { immediate: true },
)

function selectPhoto(photo) {
  activePhoto.value = photo
}

const isFavorite = computed(() => isProductFavorite(product.value?.idProduct))

function addToCart() {
  if (product.value) addToBasket(product.value)
}

function toggleFavorite() {
  if (product.value) toggleProductFavorite(product.value)
}

function photoUrl(fileKey) {
  return `${API_URL}/files/view?key=${encodeURIComponent(fileKey)}`
}

async function loadProduct() {
  try {
    const id = route.params.id
    const response = await fetch(`${API_URL}/catalog/product/${id}`)

    if (!response.ok) {
      throw new Error(response.status)
    }

    product.value = await response.json()
  } catch (err) {
    console.error(err)
  }
}

onMounted(loadProduct)
</script>

<template>
  <header>
    <nav class="nav-bar">
      <div class="nav-left">
        <h3 class="logo">
          <router-link to="/" style="font-size: 35px">MoDel</router-link>
        </h3>
      </div>

      <div class="nav-center">
        <div class="catalog-menu">
          <router-link to="/catalog" href="#" class="catalog">
            <img
              src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABkAAAAZCAYAAADE6YVjAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAXklEQVR4nO2UMQrAMAhF3xmaKzc5c50sgS4OacShhNQHTj74DirsSAME0EEJUAOuoTeOlyEKcAVcQ59ghgbcDCFDkGf1vCtcnK6hOg7sDLjf0/Kt/PNONEMG5FtZmBsi6Ig1lLiwgQAAAABJRU5ErkJggg=="
              alt="Иконка каталога"
            />
            Каталог
          </router-link>
          <div class="catalog-dropdown" id="catalog-menu">
            <section class="catalog-column">
              <h2>Электроника</h2>
              <a href="#">Смартфоны и гаджеты</a>
              <a href="#">Компьютеры и ноутбуки</a>
              <a href="#">Телевизоры и аудио</a>
              <a href="#">Фото и видеотехника</a>
            </section>
            <section class="catalog-column">
              <h2>Техника для дома</h2>
              <a href="#">Все пылесосы</a>
              <a href="#">Освещение и LED лампы</a>
              <a href="#">Кондиционеры</a>
              <a href="#">Утюги</a>
            </section>
            <section class="catalog-column">
              <h2>Дом и ремонт</h2>
              <a href="#">Мебель</a>
              <a href="#">Товары для дома</a>
              <a href="#">Освещение</a>
              <a href="#">Инструменты и ремонт</a>
            </section>
            <section class="catalog-column">
              <h2>Посуда</h2>
              <a href="#">Наборы посуды</a>
              <a href="#">Посудомойки</a>
              <a href="#">Вытяжки</a>
              <a href="#">Плиты и чайники</a>
            </section>
          </div>
        </div>

        <form action="/search" method="get" class="find-item">
          <input type="search" placeholder="поиск" aria-label="Поиск" />
          <button type="submit" aria-label="Найти">
            <i class="fa-brands fa-sistrix" aria-hidden="true"></i>
          </button>
        </form>
      </div>

      <ul class="nav-right">
        <li>
          <router-link to="/profile" class="prof-btn" aria-label="Профиль" title="Профиль">
            <i class="fa-regular fa-user icon-outline"></i>
            <i class="fa-solid fa-user icon-filled"></i>
          </router-link>
        </li>
        <li>
          <router-link to="/liked" class="fav-btn" aria-label="Избранное" title="Избранное">
            <i class="fa-regular fa-heart icon-outline"></i>
            <i class="fa-solid fa-heart icon-filled"></i>
          </router-link>
        </li>
        <li>
          <router-link to="/basket" class="cart-btn" aria-label="Корзина" title="Корзина">
            <i class="fa-solid fa-cart-shopping" aria-hidden="true"></i>
          </router-link>
        </li>
        <li>
          <router-link to="/auth" class="login">войти</router-link>
        </li>
      </ul>
    </nav>
  </header>

  <div v-if="product" class="product-page">
    <button class="back-btn" @click="$router.back()"><span>←</span> Назад</button>

    <div class="product-card">
      <div class="gallery-section">
        <div class="product-gallery">
          <img
            v-if="mainPhoto"
            :src="photoUrl(mainPhoto.photoKey)"
            :alt="product.nameProduct"
            class="product-photo"
          />

          <div v-else class="no-photo">Нет фотографии</div>
        </div>

        <div v-if="productPhotos.length > 1" class="all-img">
          <img
            v-for="photo in productPhotos"
            :key="photo.idPhoto"
            :src="photoUrl(photo.photoKey)"
            :alt="product.nameProduct"
            class="thumb"
            :class="{
              'thumb--active': mainPhoto?.idPhoto === photo.idPhoto,
            }"
            @click="selectPhoto(photo)"
          />
        </div>
      </div>

      <div class="info">
        <span class="product-label">Информация о товаре</span>

        <h1>{{ product.nameProduct }}</h1>

        <p class="description">
          {{ product.description }}
        </p>

        <div class="price-block">
          <span class="price-label">Цена</span>
          <p class="price">{{ Number(product.price).toLocaleString('ru-RU') }} ₽</p>
        </div>

        <div class="actions">
          <button
            class="add-to-cart-btn"
            :disabled="
              product.countProduct === 0 ||
              basketQuantity(product.idProduct) >= product.countProduct
            "
            @click="addToCart"
          >
            <span>🛒</span>
            {{
              product.countProduct === 0
                ? 'Нет в наличии'
                : basketQuantity(product.idProduct) >= product.countProduct
                  ? 'Максимум в корзине'
                  : basketQuantity(product.idProduct)
                    ? `В корзине: ${basketQuantity(product.idProduct)}`
                    : 'В корзину'
            }}
          </button>

          <button
            class="favorite-btn"
            :class="{ 'favorite-active': isFavorite }"
            @click="toggleFavorite"
          >
            <span>{{ isFavorite ? '♥' : '♡' }}</span>
            {{ isFavorite ? 'В избранном' : 'В избранное' }}
          </button>
        </div>

        <div class="details">
          <h3>Характеристики</h3>

          <div class="detail-row">
            <span>Артикул</span>
            <strong>{{ product.sku }}</strong>
          </div>

          <div class="detail-row">
            <span>Количество</span>
            <strong>{{ product.countProduct }}</strong>
          </div>

          <div class="detail-row">
            <span>В резерве</span>
            <strong>{{ product.countReserved }}</strong>
          </div>

          <div v-for="(value, key) in product.characteristic" :key="key" class="detail-row">
            <span>{{ key }}</span>
            <strong>{{ value }}</strong>
          </div>
        </div>
      </div>
    </div>
  </div>

  <p v-else class="loading">Загрузка товара...</p>

  <footer class="footer">
    <div class="container">
      <div class="row">
        <div class="col-lg-4 footer-section">
          <div class="footer-logo">Model</div>
          <p class="footer-about">
            Мы стремимся предоставлять нашим клиентам лучший сервис. Наша миссия — создавать
            инновационные решения, которые меняют жизнь людей к лучшему.
          </p>
          <div class="social-links">
            <a href="#" class="social-icon"><i class="fab fa-facebook-f"></i></a>
            <a href="#" class="social-icon"><i class="fab fa-twitter"></i></a>
            <a href="#" class="social-icon"><i class="fab fa-instagram"></i></a>
            <a href="#" class="social-icon"><i class="fab fa-linkedin-in"></i></a>
          </div>
        </div>

        <div class="col-lg-2 col-md-6 footer-section">
          <h5>Быстрые ссылки</h5>
          <ul class="footer-links">
            <li><a href="#">О нас</a></li>
            <li><a href="#">Услуги</a></li>
            <li><a href="#">Продукты</a></li>
            <li><a href="#">Контакты</a></li>
            <li><a href="#">Вакансии</a></li>
          </ul>
        </div>

        <div class="col-lg-2 col-md-6 footer-section">
          <h5>Поддержка</h5>
          <ul class="footer-links">
            <li><a href="#">Частые вопросы</a></li>
            <li><a href="#">Справочный центр</a></li>
            <li><a href="#">Политика конфиденциальности</a></li>
            <li><a href="#">Условия использования</a></li>
            <li><a href="#">Связаться с поддержкой</a></li>
          </ul>
        </div>

        <div class="col-lg-4 footer-section">
          <h5>Рассылка</h5>
          <p class="footer-about">
            Подпишитесь на нашу рассылку, чтобы получать обновления, новости и эксклюзивные
            предложения.
          </p>
          <div class="footer-newsletter">
            <input type="email" placeholder="Введите ваш email" />
            <button class="newsletter-btn">
              <i class="fas fa-paper-plane"></i>
            </button>
          </div>
        </div>
      </div>

      <div class="footer-bottom">
        <ul class="footer-bottom-links">
          <li><a href="#">Политика конфиденциальности</a></li>
          <li><a href="#">Условия использования</a></li>
          <li><a href="#">Политика использования cookie</a></li>
        </ul>
        <p>© 2026 Model. Все права защищены.</p>
      </div>
    </div>
  </footer>
</template>

<style scoped src="../css/style.css"></style>
<style scoped src="../css/foot.css"></style>

<style scoped>
* {
  box-sizing: border-box;
}

.product-page {
  max-width: 1250px;
  margin: 0 auto;
  padding: 35px 25px 60px;
  color: #202124;
}

.back-btn {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  padding: 10px 18px;
  margin-bottom: 25px;
  border: 1px solid #e5e7eb;
  border-radius: 10px;
  background: black;
  color: white;
  font-size: 15px;
  cursor: pointer;
  transition: 0.25s;
}

.back-btn:hover {
  background: #383838;
  transform: translateX(-3px);
}

.product-card {
  display: grid;
  grid-template-columns: 1.1fr 0.9fr;
  gap: 55px;
  padding: 35px;
  background: white;
  border: 1px solid #ececec;
  border-radius: 20px;
  box-shadow: 0 8px 35px rgba(0, 0, 0, 0.045);
}

.gallery-section {
  min-width: 0;
}

.product-gallery {
  width: 100%;
  height: 440px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 25px;
  overflow: hidden;
  background: white;
  border-radius: 16px;
  border: 1px solid #e5e7eb;
}

.product-photo {
  width: 100%;
  height: 100%;
  object-fit: contain;
  transition: transform 0.35s ease;
}

.product-gallery:hover .product-photo {
  transform: scale(1.04);
}

.no-photo {
  color: #999;
  font-size: 16px;
}

.all-img {
  display: flex;
  gap: 12px;
  margin-top: 18px;
  overflow-x: auto;
  padding-bottom: 5px;
}

.thumb {
  width: 85px;
  height: 85px;
  flex-shrink: 0;
  padding: 7px;
  object-fit: contain;
  background: #f8f9fb;
  border: 2px solid transparent;
  border-radius: 12px;
  cursor: pointer;
  transition: 0.25s;
}

.thumb:hover {
  border-color: #b8c5d6;
}

.thumb--active {
  border-color: black;
  background: #eff6ff;
}

.info {
  display: flex;
  flex-direction: column;
  min-width: 0;
}

.product-label {
  color: black;
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 1.2px;
  text-transform: uppercase;
}

.info h1 {
  margin: 14px 0;
  font-size: 32px;
  line-height: 1.25;
  font-weight: 700;
}

.description {
  margin: 0;
  color: #777;
  font-size: 15px;
  line-height: 1.7;
}

.price-block {
  margin-top: 28px;
  padding: 20px;
  background: #f8f9fb;
  border-radius: 14px;
}

.price-label {
  color: #888;
  font-size: 13px;
}

.price {
  margin: 7px 0 0;
  color: #171717;
  font-size: 32px;
  font-weight: 750;
}

.actions {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: 22px;
}

.favorite-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  width: 100%;
  min-height: 52px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: 0.25s;
}

.add-to-cart-btn {
  width: 100%;
  min-height: 52px;
  border: none;
  outline: none;
  color: #fff;
  background: #111;
  cursor: pointer;
  position: relative;
  z-index: 0;
  border-radius: 10px;
}

.add-to-cart-btn:before {
  content: '';
  background: linear-gradient(
    45deg,
    #ff0000,
    #ff7300,
    #fffb00,
    #48ff00,
    #00ffd5,
    #002bff,
    #7a00ff,
    #ff00c8,
    #ff0000
  );
  position: absolute;
  top: -2px;
  left: -2px;
  background-size: 400%;
  z-index: -1;
  filter: blur(5px);
  width: calc(100% + 4px);
  height: calc(100% + 4px);
  animation: glowing 20s linear infinite;
  opacity: 0;
  transition: opacity 0.3s ease-in-out;
  border-radius: 10px;
}

.add-to-cart-btn:active {
  color: #000;
}

.add-to-cart-btn:active:after {
  background: transparent;
}

.add-to-cart-btn:hover:before {
  opacity: 1;
}

.add-to-cart-btn:after {
  z-index: -1;
  content: '';
  position: absolute;
  width: 100%;
  height: 100%;
  background: #111;
  left: 0;
  top: 0;
  border-radius: 10px;
}

@keyframes glowing {
  0% {
    background-position: 0 0;
  }
  50% {
    background-position: 400% 0;
  }
  100% {
    background-position: 0 0;
  }
}

.favorite-btn {
  border: 1px solid #e5e7eb;
  background: white;
  color: #444;
}

.favorite-btn:hover {
  border-color: #ef4444;
  color: #ef4444;
}

.favorite-active {
  border-color: #ef4444;
  background: #fff1f2;
  color: #ef4444;
}

.details {
  margin-top: 32px;
}

.details h3 {
  margin-bottom: 18px;
  font-size: 19px;
}

.detail-row {
  display: flex;
  justify-content: space-between;
  gap: 15px;
  padding: 13px 0;
  border-bottom: 1px solid #eeeeee;
  font-size: 14px;
}

.detail-row span {
  color: #888;
}

.detail-row strong {
  text-align: right;
  overflow-wrap: anywhere;
}

.loading {
  padding: 100px 20px;
  color: #888;
  text-align: center;
  font-size: 18px;
}

@media (max-width: 850px) {
  .product-page {
    padding: 28px 20px 48px;
  }

  .product-card {
    grid-template-columns: 1fr;
    gap: 30px;
    padding: 22px;
  }

  .product-gallery {
    height: 350px;
  }

  .info {
    max-width: 680px;
  }
}

@media (max-width: 500px) {
  .product-page {
    padding: 20px 12px;
  }

  .product-card {
    padding: 15px;
    border-radius: 14px;
  }

  .product-gallery {
    height: clamp(220px, 72vw, 280px);
    padding: 14px;
  }

  .info h1 {
    font-size: 25px;
  }

  .price {
    font-size: 27px;
  }

  .thumb {
    width: 70px;
    height: 70px;
  }

  .price-block {
    margin-top: 20px;
    padding: 16px;
  }

  .detail-row {
    align-items: flex-start;
    gap: 8px;
  }

  .detail-row strong {
    max-width: 60%;
  }
}
</style>
