<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  addToBasket,
  basketCount,
  basketQuantity,
  favoriteCount,
  isFavorite,
  isLoggedIn,
  toggleFavorite,
} from '@/stores/shop'

const API_URL = '/api'
const route = useRoute()

const products = ref([])
const brands = ref([])
const categories = ref([])
const loading = ref(true)
const error = ref('')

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

function photoUrl(fileKey) {
  return `${API_URL}/files/view?key=${encodeURIComponent(fileKey)}`
}

function markPhotoUnavailable(fileKey) {
  failedPhotoKeys.value = new Set(failedPhotoKeys.value).add(fileKey)
}

function shuffle(items) {
  const shuffled = [...items]
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
  }
  return shuffled
}

function addProductToBasket(item) {
  addToBasket(item)
}

const selectedBrand = ref('')
const selectedModel = ref('')
const selectedCategory = ref(
  typeof route.query.category === 'string' ? route.query.category : '',
)
const sortDirection = ref('')

function scrollToProducts() {
  requestAnimationFrame(() => {
    document.getElementById('container-items')?.scrollIntoView({
      behavior: 'smooth',
      block: 'start',
    })
  })
}

watch(
  () => route.query.category,
  (category) => {
    selectedCategory.value = typeof category === 'string' ? category : ''
    if (selectedCategory.value) scrollToProducts()
  },
)

const sortedProducts = computed(() => {
  const items = products.value.filter((product) => {
    const matchesBrand =
      !selectedBrand.value || String(product.brand?.idBrand) === selectedBrand.value
    const matchesModel = !selectedModel.value || String(product.idProduct) === selectedModel.value
    const matchesCategory =
      !selectedCategory.value || String(product.category?.idCategory) === selectedCategory.value

    return matchesBrand && matchesModel && matchesCategory
  })

  switch (sortDirection.value) {
    case 'asc':
      return items.sort((a, b) => Number(a.price) - Number(b.price))

    case 'desc':
      return items.sort((a, b) => Number(b.price) - Number(a.price))

    default:
      return items
  }
})

onMounted(async () => {
  try {
    const response = await fetch(`${API_URL}/catalog`)
    const responseBrand = await fetch(`${API_URL}/brand`)
    const responseCategory = await fetch(`${API_URL}/category`)

    if (!response.ok) {
      throw new Error('Ошибка сервера: ${response.status}')
    }
    products.value = shuffle(await response.json())
    brands.value = await responseBrand.json()
    categories.value = await responseCategory.json()
  } catch (e) {
    error.value = 'Не удалось загрузить клиентов. Проверь, запущен ли backend.'
    console.error(e)
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <header>
    <nav class="nav-bar">
      <div class="nav-left">
        <router-link to="/" class="logo">
          <a href="" style="font-size: 35px">MoDel</a>
        </router-link>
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
              <header class="catalog-dropdown__header">
                <div class="catalog-dropdown__icon">
                  <i class="fa-solid fa-layer-group" aria-hidden="true"></i>
                </div>
                <div>
                  <h2>Каталог товаров</h2>
                  <p>Выберите категорию, чтобы посмотреть товары</p>
                </div>
              </header>
              <div class="catalog-category-links">
                <router-link
                  v-for="category in categories"
                  :key="category.idCategory"
                  :to="{ name: 'catalog', query: { category: String(category.idCategory) } }"
                  class="catalog-category-link"
                >
                  <span>{{ category.nameCategory }}</span>
                  <i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
                </router-link>
                <p v-if="!categories.length" class="catalog-dropdown__empty">
                  Категории пока не добавлены
                </p>
              </div>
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

  <main class="catalog-page">
    <div class="promo-video-wrap">
      <video
        class="promo-video"
        src="https://images.samsung.com/is/content/samsung/assets/us/offer/samsung-week/20261010/n26_sw_2h_f01_ft03_scenariokv_01_work_pc_1440x500.mp4"
        autoplay
        muted
        playsinline
        loop
        preload="auto"
      ></video>

      <div class="promo-overlay">
        <h2 class="promo-title">Samsung Week</h2>
        <p class="promo-subtitle">Скидки до 40% на технику</p>
        <router-link to="/catalog" class="promo-button">Смотреть</router-link>
      </div>
    </div>

    <section class="search-section">
      <div class="search-container">
        <form class="search-form" @submit.prevent>
          <div class="search-fields">
            <div class="search-field">
              <i class="fas fa-copyright field-icon"></i>
              <select v-model="selectedBrand" id="brands" name="brands" aria-label="Бренд">
                <option value="">Бренды</option>
                <option v-for="brand in brands" :key="brand.idBrand" :value="String(brand.idBrand)">
                  {{ brand.nameBrand }}
                </option>
              </select>
            </div>

            <div class="search-field">
              <i class="fas fa-box field-icon"></i>
              <select
                v-model="selectedCategory"
                id="category"
                name="category"
                aria-label="Категория"
                @change="scrollToProducts"
              >
                <option value="">Категории</option>
                <option
                  v-for="category in categories"
                  :key="category.idCategory"
                  :value="String(category.idCategory)"
                >
                  {{ category.nameCategory }}
                </option>
              </select>
            </div>

            <div class="search-field">
              <i class="fas fa-ruble-sign field-icon"></i>
              <select v-model="sortDirection" id="price-sort" aria-label="Сортировка по цене">
                <option value="">Без сортировки</option>
                <option value="asc">По возрастанию</option>
                <option value="desc">По убыванию</option>
              </select>
            </div>
          </div>
        </form>
      </div>
    </section>

    <section id="container-items">
      <p v-if="loading" class="catalog-status">Загрузка...</p>

      <p v-else-if="error" class="catalog-status error">{{ error }}</p>

      <p v-else-if="products.length === 0" class="catalog-status">Товаров нет</p>

      <p v-else-if="sortedProducts.length === 0" class="catalog-status">
        По выбранным фильтрам товаров нет
      </p>

      <div v-else class="catalog-grid" style="padding-top: 5%">
        <router-link
          v-for="item in sortedProducts"
          :key="item.idProduct"
          :to="`catalog/product/${item.idProduct}`"
          class="item-link"
        >
          <article class="item-card">
            <div class="item-image">
              <img
                v-if="item.photos?.length && item.photos[0].photoKey"
                class="item-photo"
                :src="photoUrl(item.photos[0].photoKey)"
                :alt="item.nameProduct"
              />
              <i v-else class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
            </div>

            <div class="item-body">
              <h2 class="item-title">{{ item.nameProduct }}</h2>

              <p class="item-description">
                {{ item.description || 'Описание отсутствует' }}
              </p>

              <div class="item-meta">
                <p class="item-price">{{ item.price.toLocaleString('ru-RU') }} ₽</p>

                <p class="item-stock" :class="{ out: item.countProduct === 0 }">
                  {{
                    item.countProduct > 0 ? `В наличии: ${item.countProduct} шт.` : 'Нет в наличии'
                  }}
                </p>
              </div>

              <button
                class="favorite-btn"
                :class="{ 'favorite-active': isFavorite(item.idProduct) }"
                @click.stop.prevent="toggleFavorite(item)"
                type="button"
              >
                <span>{{ isFavorite(item.idProduct) ? '♥' : '♡' }}</span>
                {{ isFavorite(item.idProduct) ? 'В избранном' : 'В избранное' }}
              </button>

              <button
                class="buy-button"
                :disabled="
                  item.countProduct === 0 || basketQuantity(item.idProduct) >= item.countProduct
                "
                type="button"
                @click.stop.prevent="addProductToBasket(item)"
              >
                {{
                  item.countProduct === 0
                    ? 'Нет в наличии'
                    : basketQuantity(item.idProduct) >= item.countProduct
                      ? 'Максимум в корзине'
                      : basketQuantity(item.idProduct)
                        ? `В корзине: ${basketQuantity(item.idProduct)}`
                        : 'В корзину'
                }}
              </button>
            </div>
          </article>
        </router-link>
      </div>
    </section>
  </main>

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
<style scoped src="../css/catalog.css"></style>
<style scoped src="../css/foot.css"></style>
