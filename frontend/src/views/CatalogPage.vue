<script setup>
import { onMounted, ref } from 'vue'
import { addToBasket, basketQuantity, isFavorite, toggleFavorite } from '@/stores/shop'

const API_URL = '/api'

const products = ref([])
const loading = ref(true)
const error = ref('')

function photoUrl(fileKey) {
  return `${API_URL}/files/view?key=${encodeURIComponent(fileKey)}`
}

function addProductToBasket(item) {
  addToBasket(item)
}

onMounted(async () => {
  try {
    const response = await fetch(`${API_URL}/catalog`)

    if (!response.ok) {
      throw new Error('Ошибка сервера: ${response.status}')
    }
    products.value = await response.json()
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
              <i class="fas fa-store field-icon"></i>
              <select id="store-type" name="store-type" aria-label="Тип магазина">
                <option value="">Все типы</option>
                <option value="online">Онлайн-магазин</option>
                <option value="offline">Офлайн-магазин</option>
              </select>
            </div>

            <div class="search-field">
              <i class="fas fa-copyright field-icon"></i>
              <select id="brands" name="brands" aria-label="Бренд">
                <option value="">Все бренды</option>
                <option value="nike">Nike</option>
                <option value="adidas">Adidas</option>
                <option value="puma">Puma</option>
              </select>
            </div>

            <div class="search-field">
              <i class="fas fa-box field-icon"></i>
              <select id="category" name="category" aria-label="Категория">
                <option value="">Все категории</option>
                <option value="shoes">Обувь</option>
                <option value="clothes">Одежда</option>
                <option value="accessories">Аксессуары</option>
              </select>
            </div>

            <div class="search-field">
              <i class="fas fa-location-dot field-icon"></i>
              <select id="city" name="city" aria-label="Город">
                <option value="">Любой город</option>
                <option value="msc">Москва</option>
                <option value="sch">Сочи</option>
                <option value="spb">Питер</option>
                <option value="rs">Ростов</option>
              </select>
            </div>

            <button type="submit" class="search-button">
              <i class="fas fa-magnifying-glass" aria-hidden="true"></i>
              <span>Найти</span>
            </button>
          </div>
        </form>
      </div>
    </section>

    <section>
      <p v-if="loading" class="catalog-status">Загрузка...</p>

      <p v-else-if="error" class="catalog-status error">{{ error }}</p>

      <p v-else-if="products.length === 0" class="catalog-status">Товаров нет</p>

      <div v-else class="catalog-grid" style="padding-top: 5%">
        <router-link
          v-for="item in products"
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
.item-photo {
  width: 100%;
  height: 100%;
  border-radius: 16px;
  object-fit: contain;
}

.catalog-page {
  max-width: 1200px;
  margin: 32px auto 64px;
  padding: 0 24px;
}

.catalog-status {
  font-size: 1rem;
  color: #444;
  padding: 20px 0;
}

.catalog-status.error {
  color: #b12727;
}

.catalog-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 24px;
}

.item-link {
  display: block;
  color: inherit;
  text-decoration: none;
}

.promo-video-wrap {
  position: relative;
  width: 100%;
  aspect-ratio: 1440 / 500;
  margin-bottom: 32px;
  border-radius: 22px;
  overflow: hidden;
  clip-path: inset(0 round 22px);
  isolation: isolate;
  background: #000;
  box-shadow: 0 14px 30px rgb(17 17 17 / 8%);
  line-height: 0;
}

.promo-video {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  border-radius: inherit;
  object-fit: cover;
  transform: translateZ(0);
  backface-visibility: hidden;
}

.promo-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  gap: 12px;
  padding: 0 60px;
  border-radius: inherit;
  line-height: normal;
  color: #fff;
  background: linear-gradient(
    90deg,
    rgba(0, 0, 0, 0.55) 0%,
    rgba(0, 0, 0, 0.15) 50%,
    rgba(0, 0, 0, 0) 100%
  );
}

.promo-title {
  margin: 0;
  font-size: 2.4rem;
  font-weight: 800;
  letter-spacing: -0.03em;
}

.promo-subtitle {
  margin: 0;
  font-size: 1.1rem;
  opacity: 0.9;
}

.promo-button {
  margin-top: 8px;
  padding: 12px 24px;
  background: #fff;
  color: #111;
  border-radius: 999px;
  font-weight: 700;
  text-decoration: none;
  transition:
    transform 0.2s ease,
    background 0.2s ease;
}

.promo-button:hover {
  background: #f0f0f0;
  transform: translateY(-1px);
}

.search-section {
  position: relative;
  z-index: 10;
  margin: 24px 0 32px;
}

.search-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 16px;
  border: 1px solid #edf0f3;
  border-radius: 18px;
  background: #fff;
  box-shadow:
    0 10px 28px rgba(15, 23, 42, 0.07),
    0 2px 5px rgba(15, 23, 42, 0.04);
}

.search-form {
  width: 100%;
}

.search-fields {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr)) auto;
  align-items: center;
  gap: 10px;
}

.search-field {
  position: relative;
  display: flex;
  flex-direction: column;
}

.search-field .field-icon {
  position: absolute;
  top: 50%;
  left: 14px;
  transform: translateY(-50%);
  color: #94a3b8;
  font-size: 0.9rem;
  pointer-events: none;
  transition: color 0.2s ease;
}

.search-field select {
  width: 100%;
  height: 46px;
  padding: 0 38px 0 36px;
  appearance: none;
  border: 1px solid #e1e5ea;
  border-radius: 10px;
  background-color: #fff;
  background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2394a3b8' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 9 12 15 18 9'/></svg>");
  background-repeat: no-repeat;
  background-position: right 14px center;
  color: #1f2937;
  font-family: inherit;
  font-size: 0.95rem;
  cursor: pointer;
  transition: border-color 0.2s ease;
}

.search-field select:hover {
  border-color: #cbd5e1;
}

.search-field select:focus {
  outline: none;
  border-color: #111;
}

.search-field:hover .field-icon {
  color: #111;
}

.search-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  height: 46px;
  padding: 0 22px;
  border: 0;
  border-radius: 10px;
  background: linear-gradient(135deg, #d7263d 0%, #b81e33 100%);
  box-shadow: 0 6px 16px rgba(215, 38, 61, 0.25);
  color: #fff;
  font-family: inherit;
  font-size: 0.95rem;
  font-weight: 600;
  white-space: nowrap;
  cursor: pointer;
  transition:
    transform 0.25s ease,
    box-shadow 0.25s ease,
    background 0.25s ease;
}

.search-button:hover {
  transform: translateY(-2px);
  background: linear-gradient(135deg, #e0304a 0%, #c81f36 100%);
  box-shadow: 0 10px 24px rgba(215, 38, 61, 0.35);
}

@media (max-width: 600px) {
  .catalog-page {
    margin: 20px auto 44px;
    padding: 0 16px;
  }

  .promo-video-wrap {
    aspect-ratio: 4 / 3;
    border-radius: 16px;
  }

  .promo-video,
  .promo-overlay {
    border-radius: inherit;
  }

  .promo-overlay {
    gap: 8px;
    padding: 0 20px;
  }

  .promo-title {
    font-size: clamp(1.1rem, 5vw, 1.6rem);
  }

  .promo-subtitle {
    font-size: 0.85rem;
  }

  .promo-button {
    margin-top: 2px;
    padding: 8px 16px;
    font-size: 0.85rem;
  }

  .search-section {
    margin: 16px 0 24px;
  }

  .search-container {
    padding: 12px;
    border-radius: 14px;
  }

  .search-fields {
    grid-template-columns: 1fr;
  }

  .search-button {
    width: 100%;
  }
}

@media (min-width: 601px) and (max-width: 900px) {
  .search-fields {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .search-button {
    width: 100%;
    grid-column: 1 / -1;
  }
}
</style>
