<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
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
const items = ref([])
const categories = ref([])
const failedPhotoKeys = ref(new Set())
const loading = ref(true)
const error = ref('')
const sliderTrack = ref(null)
let sliderTimer = null
let slideIndex = 0

const searchQuery = ref('')

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return []

  return items.value.filter((p) => {
    const name = String(p.nameProduct || '').toLowerCase()
    const sku = String(p.sku || '').toLowerCase()
    return name.includes(query) || sku.includes(query)
  })
})

async function loadProducts() {
  loading.value = true
  error.value = ''
  try {
    const response = await fetch(`${API_URL}/catalog`)

    if (!response.ok) {
      throw new Error(`Ошибка загрузки товаров: ${response.status}`)
    }

    items.value = shuffle(await response.json())
    failedPhotoKeys.value = new Set()
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'Не удалось загрузить товары'
  } finally {
    loading.value = false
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

function nextSlide() {
  const track = sliderTrack.value
  if (!track) return

  const slides = track.querySelectorAll('.slide')
  if (slides.length === 0) return

  slideIndex = (slideIndex + 1) % slides.length
  track.style.transform = `translateX(-${slideIndex * 100}%)`
}

onMounted(() => {
  loadProducts()
  loadCategories()
  sliderTimer = window.setInterval(nextSlide, 3000)
})

onBeforeUnmount(() => {
  if (sliderTimer !== null) {
    window.clearInterval(sliderTimer)
  }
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

  <section class="news-content">
    <div class="slider">
      <div ref="sliderTrack" class="slider-track">
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/wearables/watch-gt7-pro/img/kv/sellpoint-1-2x.webp"
              alt="Смарт-часы Huawei Watch GT 7 Pro на тёмном фоне со спортивным дизайном и высоким качеством изображения"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Новинка</span>
              <strong>Huawei Watch GT 7 Pro</strong>
              <small>Технологии для активного образа жизни и точного контроля здоровья.</small>
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://storage-asset.msi.com/global/picture/image/feature/PC-Case/mpg-vixta-300r-pz-w/kv/kv-bg.webp"
              alt="Игровой компьютер MSI в стильном корпусе с подсветкой и мощной производительностью"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Спецпредложение</span>
              <strong>Игровые компьютеры от MSI</strong>
              <small>От 200 000 рублей — мощность для работы, стриминга и игр.</small>
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://storage-asset.msi.com/global/picture/banner/banner_1790731708bff59f5bccbdec4c20360a87bd48f39f.jpeg"
              alt="Рекламный баннер MSI с игровой тематикой и яркой цветовой подсветкой"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Эволюция</span>
              <strong>MSI в новой игровой эпохе</strong>
              <small>Скорость, стиль и производительность в одном решении.</small>
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://www.apple.com/v/iphone-18-pro/c/images/overview/aio/hero__elo7tt0mnqy6_large.jpg"
              alt="Новые iPhone Pro на рекламном баннере с премиальным дизайном и современным интерфейсом"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Премиум</span>
              <strong>Новые iPhone Pro</strong>
              <small
                >Идеальная связь технологий, камеры и производительности в одном устройстве.</small
              >
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-17t-pro/pc/screen21-card-1.png?f=webp"
              alt="Смартфон Xiaomi в стильной рекламной кампании с яркими цветовыми акцентами"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Тренд</span>
              <strong>Xiaomi — в центре внимания</strong>
              <small>Передовые функции, стильный дизайн и отличная автономность.</small>
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://storage-asset.msi.com/global/picture/banner/banner_1781771327154ac5faf66cda1a5dc5b67d070c86f8.jpeg"
              alt="Дизайнерский баннер MSI с продукцией для геймеров и творцов"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Эксклюзив</span>
              <strong> для тех, кто любит мощь</strong>
              <small>Смелые решения для игр, работы и креатива.</small>
            </figcaption>
          </figure>
        </div>
      </div>
    </div>
  </section>

  <main class="container">
    <p v-if="loading" class="message">Загружаем товары...</p>

    <p v-else-if="error" class="message error">
      {{ error }}
    </p>

    <p v-else-if="items.length === 0" class="message">Товаров пока нет</p>

    <div v-else class="catalog-grid">
      <router-link
        v-for="item in items"
        :key="item.idProduct"
        :to="`catalog/product/${item.idProduct}`"
        class="item-link"
      >
        <article class="item-card">
          <div class="item-image">
            <img
              v-if="
                item.photos?.length &&
                item.photos[0].photoKey &&
                !failedPhotoKeys.has(item.photos[0].photoKey)
              "
              class="item-photo"
              :src="photoUrl(item.photos[0].photoKey)"
              :alt="item.nameProduct"
              @error="markPhotoUnavailable(item.photos[0].photoKey)"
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
              <span class="favorite-icon">{{ isFavorite(item.idProduct) ? '♥' : '♡' }}</span>
              <span>{{ isFavorite(item.idProduct) ? 'В избранном' : 'В избранное' }}</span>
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
<style scoped src="../css/foot.css"></style>
