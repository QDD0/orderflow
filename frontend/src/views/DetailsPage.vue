<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  addToBasket,
  basketCount,
  basketQuantity,
  favoriteCount,
  isFavorite as isProductFavorite,
  isLoggedIn,
  toggleFavorite as toggleProductFavorite,
} from '@/stores/shop'

const API_URL = '/api'

const product = ref(null)
const products = ref([])
const route = useRoute()
const activePhoto = ref(null)

const productPhotos = computed(() => product.value?.photos?.filter((p) => p.photoKey) ?? [])

const mainPhoto = computed(() => activePhoto.value ?? productPhotos.value[0] ?? null)

const searchQuery = ref('')
const failedPhotoKeys = ref(new Set())

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return []

  return products.value.filter((p) => {
    const name = String(p.nameProduct || '').toLowerCase()
    const sku = String(p.sku || '').toLowerCase()
    return name.includes(query) || sku.includes(query)
  })
})

function markPhotoUnavailable(fileKey) {
  failedPhotoKeys.value = new Set(failedPhotoKeys.value).add(fileKey)
}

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

async function loadProducts() {
  try {
    const response = await fetch(`${API_URL}/catalog`)

    if (!response.ok) {
      throw new Error(`Ошибка загрузки товаров: ${response.status}`)
    }

    products.value = await response.json()
  } catch (err) {
    console.error(err)
  }
}

onMounted(() => {
  loadProduct()
  loadProducts()
})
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

        <form action="/search" @submit.prevent class="find-item">
          <input
            v-model="searchQuery"
            id="search"
            type="text"
            placeholder="Поиск по названию или артикулу"
          />

          <button type="submit" aria-label="Найти">
            <i class="fa-brands fa-sistrix" aria-hidden="true"></i>
          </button>

          <ul v-if="searchQuery.trim() && filteredItems.length">
            <li v-for="item in filteredItems" :key="item.idProduct">
              <router-link :to="`/catalog/product/${item.idProduct}`" class="item-link">
                <img
                  v-if="
                    item.photos?.length &&
                    item.photos[0].photoKey &&
                    !failedPhotoKeys.has(item.photos[0].photoKey)
                  "
                  class="search-photo"
                  :src="photoUrl(item.photos[0].photoKey)"
                  :alt="item.nameProduct"
                  @error="markPhotoUnavailable(item.photos[0].photoKey)"
                />
                <span v-else class="search-photo-placeholder" aria-hidden="true">
                  <i class="fa-solid fa-bag-shopping"></i>
                </span>

                <span class="search-result-info">
                  <strong class="search-result-name">{{ item.nameProduct }}</strong>
                  <span class="search-result-price"
                    >{{ item.price.toLocaleString('ru-RU') }} ₽</span
                  >
                </span>
              </router-link>
            </li>
          </ul>

          <p v-else-if="searchQuery.trim()">Ничего не найдено</p>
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
          <router-link
            to="/liked"
            class="fav-btn nav-badge-link"
            :aria-label="`Избранное, ${favoriteCount} товаров`"
            title="Избранное"
          >
            <i class="fa-regular fa-heart icon-outline"></i>
            <i class="fa-solid fa-heart icon-filled"></i>
            <span v-if="favoriteCount" class="nav-badge">{{ favoriteCount }}</span>
          </router-link>
        </li>
        <li>
          <router-link
            to="/basket"
            class="cart-btn nav-badge-link"
            :aria-label="`Корзина, ${basketCount} товаров`"
            title="Корзина"
          >
            <i class="fa-solid fa-cart-shopping" aria-hidden="true"></i>
            <span v-if="basketCount" class="nav-badge">{{ basketCount }}</span>
          </router-link>
        </li>
        <li v-if="!isLoggedIn">
          <router-link to="/auth/login" class="login">войти</router-link>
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
            <a href="https://facebook.com" class="social-icon"><i class="fab fa-facebook-f"></i></a>
            <a href="https://x.com" class="social-icon"><i class="fab fa-twitter"></i></a>
            <a href="https://instagram.com" class="social-icon"><i class="fab fa-instagram"></i></a>
            <a href="https://linkedin.com" class="social-icon"
              ><i class="fab fa-linkedin-in"></i
            ></a>
          </div>
        </div>

        <div class="col-lg-2 col-md-6 footer-section">
          <h5>Быстрые ссылки</h5>
          <ul class="footer-links">
            <li><router-link to="/soon">О нас</router-link></li>
            <li><router-link to="/soon">Услуги</router-link></li>
            <li><router-link to="/soon">Продукты</router-link></li>
            <li><router-link to="/soon">Контакты</router-link></li>
            <li><router-link to="/soon">Вакансии</router-link></li>
          </ul>
        </div>

        <div class="col-lg-2 col-md-6 footer-section">
          <h5>Поддержка</h5>
          <ul class="footer-links">
            <li><router-link to="/soon">Частые вопросы</router-link></li>
            <li><router-link to="/soon">Справочный центр</router-link></li>
            <li><router-link to="/soon">Политика конфиденциальности</router-link></li>
            <li><router-link to="/soon">Условия использования</router-link></li>
            <li><router-link to="/soon">Связаться с поддержкой</router-link></li>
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
          <li><router-link to="/soon">Политика конфиденциальности</router-link></li>
          <li><router-link to="/soon">Условия использования</router-link></li>
          <li><router-link to="/soon">Политика использования cookie</router-link></li>
        </ul>
        <p>© 2026 Model. Все права защищены.</p>
      </div>
    </div>
  </footer>
</template>

<style scoped src="../css/style.css"></style>
<style scoped src="../css/detail.css"></style>
<style scoped src="../css/foot.css"></style>
