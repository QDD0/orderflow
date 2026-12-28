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
const categories = ref([])
const reviews = ref([])
const reviewsLoading = ref(false)
const reviewsError = ref('')
const reviewDescription = ref('')
const reviewRating = ref(5)
const reviewPhotos = ref([])
const showReviewForm = ref(false)
const hasReviewed = ref(false)
const isAdmin = ref(false)
const reviewSubmitting = ref(false)
const reviewSubmitError = ref('')
const reviewSubmitSuccess = ref('')
const reviewActionError = ref('')
const deletingReviewIds = ref(new Set())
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

async function loadReview() {
  const productId = route.params.id
  reviewsLoading.value = true
  reviewsError.value = ''
  reviews.value = []
  hasReviewed.value = false
  isAdmin.value = false

  try {
    const response = await fetch(`${API_URL}/review?productId=${encodeURIComponent(productId)}`)
    if (!response.ok) {
      throw new Error(response.status)
    }

    reviews.value = await response.json()

    const token = window.localStorage.getItem('token')
    if (token) {
      const headers = { Authorization: `Bearer ${token}` }
      const [statusResponse, profileResponse] = await Promise.all([
        fetch(
          `${API_URL}/review/has-reviewed?productId=${encodeURIComponent(productId)}`,
          { headers },
        ),
        fetch(`${API_URL}/profile`, { headers }),
      ])
      if (!statusResponse.ok) {
        throw new Error(`Не удалось проверить статус отзыва: ${statusResponse.status}`)
      }
      if (!profileResponse.ok) {
        throw new Error(`Не удалось проверить права пользователя: ${profileResponse.status}`)
      }
      hasReviewed.value = await statusResponse.json()
      const profile = await profileResponse.json()
      isAdmin.value = profile.role === 'ROLE_ADMIN'
    } else {
      hasReviewed.value = false
    }
  } catch {
    reviewsError.value = 'Не удалось загрузить отзывы'
  } finally {
    reviewsLoading.value = false
  }
}

async function deleteReview(reviewId) {
  if (!window.confirm('Удалить этот отзыв?')) return

  const token = window.localStorage.getItem('token')
  if (!token) {
    reviewActionError.value = 'Войдите в аккаунт, чтобы удалить отзыв.'
    return
  }

  deletingReviewIds.value = new Set(deletingReviewIds.value).add(reviewId)
  reviewActionError.value = ''

  try {
    const response = await fetch(`${API_URL}/review/${encodeURIComponent(reviewId)}`, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${token}` },
    })

    if (response.status === 401) {
      throw new Error('Сессия истекла. Войдите в аккаунт заново.')
    }
    if (response.status === 403) {
      throw new Error('Удалять отзывы может только администратор.')
    }
    if (!response.ok) {
      throw new Error(`Не удалось удалить отзыв (HTTP ${response.status}).`)
    }

    await loadReview()
  } catch (error) {
    reviewActionError.value =
      error instanceof Error ? error.message : 'Не удалось удалить отзыв.'
  } finally {
    const remainingIds = new Set(deletingReviewIds.value)
    remainingIds.delete(reviewId)
    deletingReviewIds.value = remainingIds
  }
}

function formatReviewDate(value) {
  if (!value) return ''

  const date = new Date(value)
  return Number.isNaN(date.getTime()) ? '' : date.toLocaleDateString('ru-RU')
}

function selectReviewPhoto(event) {
  reviewPhotos.value = Array.from(event.target.files ?? [])
  reviewSubmitError.value = ''
  reviewSubmitSuccess.value = ''
}

async function submitReview() {
  const token = window.localStorage.getItem('token')
  if (!token) {
    reviewSubmitError.value = 'Войдите в аккаунт, чтобы оставить отзыв'
    return
  }

  reviewSubmitting.value = true
  reviewSubmitError.value = ''
  reviewSubmitSuccess.value = ''

  try {
    const formData = new FormData()
    formData.append(
      'request',
      new Blob(
        [
          JSON.stringify({
            description: reviewDescription.value.trim(),
            rating: Number(reviewRating.value),
          }),
        ],
        { type: 'application/json' },
      ),
    )
    reviewPhotos.value.forEach((photo) => formData.append('photos', photo))

    const response = await fetch(
      `${API_URL}/review?productId=${encodeURIComponent(route.params.id)}`,
      {
        method: 'POST',
        headers: { Authorization: `Bearer ${token}` },
        body: formData,
      },
    )

    if (response.status === 401) {
      throw new Error('Сервер не принял сессию. Войдите в аккаунт заново, чтобы оставить отзыв.')
    }
    if (response.status === 403) {
      throw new Error('У вашего аккаунта нет прав, чтобы оставить отзыв.')
    }
    if (response.status === 409) {
      hasReviewed.value = true
      showReviewForm.value = false
      throw new Error('Вы уже оставили отзыв на этот товар.')
    }
    if (!response.ok) {
      throw new Error('Не удалось отправить отзыв. Проверьте текст и фотографию')
    }

    reviewDescription.value = ''
    reviewRating.value = 5
    reviewPhotos.value = []
    const fileInput = document.querySelector('#review-photos')
    if (fileInput) fileInput.value = ''
    reviewSubmitSuccess.value = 'Отзыв добавлен'
    hasReviewed.value = true
    showReviewForm.value = false
    await loadReview()
  } catch (error) {
    reviewSubmitError.value =
      error instanceof Error ? error.message : 'Не удалось отправить отзыв'
  } finally {
    reviewSubmitting.value = false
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

async function loadCategories() {
  try {
    const response = await fetch(`${API_URL}/category`)
    if (!response.ok) {
      throw new Error(`Ошибка загрузки категорий: ${response.status}`)
    }
    categories.value = await response.json()
  } catch (err) {
    console.error(err)
  }
}

watch(
  () => route.params.id,
  () => {
    loadProduct()
    loadReview()
  },
  { immediate: true },
)

onMounted(() => {
  loadProducts()
  loadCategories()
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

    <section class="reviews" aria-labelledby="reviews-title">
      <h2 id="reviews-title">Отзывы</h2>
      <button
        v-if="isLoggedIn && !hasReviewed"
        class="review-open-button"
        type="button"
        :aria-expanded="showReviewForm"
        aria-controls="review-form"
        @click="showReviewForm = !showReviewForm"
      >
        {{ showReviewForm ? 'Закрыть форму' : 'Написать отзыв' }}
      </button>
      <p v-else-if="isLoggedIn && hasReviewed" class="reviews-message">
        Вы уже оставили отзыв на этот товар.
      </p>
      <form
        v-if="isLoggedIn && showReviewForm"
        id="review-form"
        class="review-form"
        @submit.prevent="submitReview"
      >
        <h3>Оставить отзыв</h3>
        <label class="review-form__field">
          Оценка
          <select v-model="reviewRating" required>
            <option :value="5">5 — Отлично</option>
            <option :value="4">4 — Хорошо</option>
            <option :value="3">3 — Нормально</option>
            <option :value="2">2 — Плохо</option>
            <option :value="1">1 — Очень плохо</option>
          </select>
        </label>
        <label class="review-form__field">
          Комментарий
          <textarea
            v-model="reviewDescription"
            required
            maxlength="5000"
            rows="4"
            placeholder="Поделитесь впечатлениями о товаре"
          ></textarea>
        </label>
        <label class="review-form__field">
          Фото товара (можно выбрать несколько; PNG/JPG/WEBP до 5 МБ каждое, до 100 МБ за отправку)
          <input
            id="review-photos"
            type="file"
            accept="image/png,image/jpeg,image/webp"
            multiple
            @change="selectReviewPhoto"
          />
        </label>
        <p v-if="reviewPhotos.length" class="review-photo-count">
          Выбрано фото: {{ reviewPhotos.length }}
        </p>
        <button class="review-submit" type="submit" :disabled="reviewSubmitting">
          {{ reviewSubmitting ? 'Отправляем...' : 'Опубликовать отзыв' }}
        </button>
        <p v-if="reviewSubmitError" class="reviews-message reviews-message--error" role="alert">
          {{ reviewSubmitError }}
        </p>
        <p v-if="reviewSubmitSuccess" class="reviews-message reviews-message--success" role="status">
          {{ reviewSubmitSuccess }}
        </p>
      </form>
      <p v-if="!isLoggedIn" class="reviews-message">
        <router-link to="/auth/login">Войдите</router-link>, чтобы оставить отзыв.
      </p>

      <p v-if="reviewsLoading" class="reviews-message">Загружаем отзывы...</p>
      <p v-else-if="reviewsError" class="reviews-message reviews-message--error">
        {{ reviewsError }}
      </p>
      <p v-if="reviewActionError" class="reviews-message reviews-message--error" role="alert">
        {{ reviewActionError }}
      </p>
      <p v-if="!reviewsLoading && !reviewsError && !reviews.length" class="reviews-message">
        Пока нет отзывов
      </p>

      <article v-for="item in reviews" :key="item.id" class="review-card">
        <header class="review-header">
          <strong>{{ item.authorName || 'Покупатель' }}</strong>
          <div class="review-header__actions">
            <time v-if="formatReviewDate(item.createdAt)" :datetime="item.createdAt">
              {{ formatReviewDate(item.createdAt) }}
            </time>
            <button
              v-if="isAdmin"
              class="review-delete-button"
              type="button"
              :disabled="deletingReviewIds.has(item.id)"
              @click="deleteReview(item.id)"
            >
              {{ deletingReviewIds.has(item.id) ? 'Удаляем…' : 'Удалить отзыв' }}
            </button>
          </div>
        </header>
        <p class="review-rating" :aria-label="`Оценка: ${item.rating} из 5`">
          {{ '★'.repeat(Math.max(0, Math.min(5, Number(item.rating) || 0))) }}
          <span>{{ item.rating }}/5</span>
        </p>
        <p v-if="item.description" class="review-description">{{ item.description }}</p>
        <div v-if="item.photoKeys?.length" class="review-photos">
          <img
            v-for="(photoKey, index) in item.photoKeys"
            :key="photoKey"
            class="review-photo"
            :src="photoUrl(photoKey)"
            :alt="`Фото ${index + 1} к отзыву`"
            loading="lazy"
          />
        </div>
      </article>
    </section>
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
