<script setup>
import {onBeforeUnmount, onMounted, ref} from 'vue'

const API_URL = 'http://localhost:8080/'
const items = ref([])
const loading = ref(true)
const error = ref('')
const sliderTrack = ref(null)
let sliderTimer = null
let slideIndex = 0

async function loadProducts() {
  loading.value = true
  error.value = ''

  try {
    const response = await fetch(API_URL)

    if (!response.ok) {
      throw new Error(`Ошибка загрузки товаров: ${response.status}`)
    }

    items.value = await response.json()
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'Не удалось загрузить товары'
  } finally {
    loading.value = false
  }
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
  sliderTimer = window.setInterval(nextSlide, 3000)
})

onBeforeUnmount(() => {
  if (sliderTimer !== null) {
    window.clearInterval(sliderTimer)
  }
})
</script>
<template>
  <link
    rel="stylesheet"
    href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css"
  />

  <header>
    <nav class="nav-bar">
      <div class="nav-left">
        <h3 class="logo">
          <router-link to="/" style="font-size: 35px;">MoDel</router-link>
          <!--          <a href="" style="font-size: 35px;">MoDel</a>-->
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
          <input type="search" placeholder="поиск" aria-label="Поиск"/>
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
          <a
            href="#"
            class="fav-btn"
            aria-label="Избранное"
            title="Избранное"
          >
            <i class="fa-regular fa-heart icon-outline"></i>
            <i class="fa-solid fa-heart icon-filled"></i>
          </a>
        </li>
        <li>
          <a href="#" class="cart-btn" aria-label="Корзина" title="Корзина">
            <i class="fa-solid fa-cart-shopping" aria-hidden="true"></i>
          </a>
        </li>
        <li>
          <router-link to="/auth" class="login">войти</router-link>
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
              src="https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/homepage-x/new/0902-2026-huawei-innovative-product-launch/herobanner/watch-gt7-pro-pc.jpg"
              alt="Смарт-часы Huawei Watch GT 7 Pro на тёмном фоне со спортивным дизайном и высоким качеством изображения"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Новинка</span>
              <strong>Huawei Watch GT 7 Pro</strong>
              <small
              >Технологии для активного образа жизни и точного контроля
                здоровья.</small
              >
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
              <small
              >От 200 000 рублей — мощность для работы, стриминга и
                игр.</small
              >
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
              <small
              >Скорость, стиль и производительность в одном
                решении.</small
              >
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
              >Идеальная связь технологий, камеры и производительности в
                одном устройстве.</small
              >
            </figcaption>
          </figure>
        </div>
        <div class="slide">
          <figure class="slide-figure">
            <img
              src="https://i02.appmifile.com/335_operator_global/31/08/2026/2517c2befb6a0a7d355a42658f74fcf2.jpg"
              alt="Смартфон Xiaomi в стильной рекламной кампании с яркими цветовыми акцентами"
            />
            <figcaption class="slide-caption">
              <span class="slide-tag">Тренд</span>
              <strong>Xiaomi — в центре внимания</strong>
              <small
              >Передовые функции, стильный дизайн и отличная
                автономность.</small
              >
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
    <p v-if="loading" class="message">
      Загружаем товары...
    </p>

    <p v-else-if="error" class="message error">
      {{ error }}
    </p>

    <section v-else class="products">
      <article
        v-for="item in items"
        :key="item.idProduct"
        class="product-card"
      >
        <div class="product-image">
          <img
            v-if="item.photos.length"
            :src="item.photos[0].photoKey"
            :alt="item.name"
          />
        </div>

        <div class="product-info">
          <h2>{{ item.nameProduct }}</h2>

          <p class="description">
            {{ item.description || 'Описание отсутствует' }}
          </p>

          <p class="price">
            {{ item.price.toLocaleString('ru-RU') }} ₽
          </p>

          <p class="stock">
            {{
              item.countProduct > 0
                ? `В наличии: ${item.countProduct} шт.`
                : 'Нет в наличии'
            }}
          </p>

          <button
            class="buy-button"
            :disabled="item.countProduct === 0"
          >
            {{ item.countProduct > 0 ? 'В корзину' : 'Нет в наличии' }}
          </button>
        </div>
      </article>

      <p v-if="items.length === 0" class="message">
        Товаров пока нет
      </p>
    </section>
  </main>
</template>

<style scoped>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

.nav-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 100%;
  max-width: 1200px;
  height: 100px;
  margin: 0 auto;
  padding: 0 24px;
  gap: 24px;
}

.nav-left,
.nav-right {
  display: flex;
  align-items: center;
}

.nav-left {
  justify-content: flex-start;
}

.nav-right {
  justify-content: flex-end;
  gap: 28px;
  list-style: none;
}

.nav-center {
  display: flex;
  align-items: center;
  gap: 24px;
  flex-shrink: 0;
}

a {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  color: #000;
  text-decoration: none;
  transition: color 0.2s ease;
}

a:hover {
  color: grey;
}

a i {
  font-size: 18px;
}

.catalog {
  background-color: #dcdcdc;
  padding: 10px 20px;
  border-radius: 10px;
}

.catalog-menu {
  position: relative;
}

.catalog img {
  width: 22px;
  height: 22px;
}

.catalog-dropdown {
  position: absolute;
  z-index: 10;
  top: 100%;
  left: 0;
  display: grid;
  grid-template-columns: repeat(4, minmax(140px, 1fr));
  gap: 28px;
  width: min(820px, calc(100vw - 32px));
  padding: 28px;
  border: 1px solid #e8e8e8;
  border-radius: 14px;
  background: #fff;
  box-shadow: 0 12px 32px rgb(0 0 0 / 14%);
  opacity: 0;
  visibility: hidden;
  transform: translateY(8px);
  transition: opacity 0.2s ease,
  transform 0.2s ease,
  visibility 0.2s ease;
}

.catalog-menu:hover .catalog-dropdown,
.catalog-menu:focus-within .catalog-dropdown {
  opacity: 1;
  visibility: visible;
  transform: translateY(0);
}

.catalog-column {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 12px;
}

.catalog-column h2 {
  margin-bottom: 4px;
  font-size: 16px;
}

.catalog-column a {
  color: #555;
  font-size: 14px;
}

.catalog-column a:hover,
.catalog-column a:focus-visible {
  color: #000;
}

.find-item {
  display: flex;
  align-items: center;
  gap: 25px;
  padding: 6px 20px;
  border: 1px solid #ccc;
  border-radius: 8px;
  background: #fff;
}

.find-item input {
  border: none;
  outline: none;
  font-size: 14px;
  background: transparent;
  width: 50vh;
  height: 25px;
}

.find-item button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border: 10px;
  background: none;
  cursor: pointer;
  font-size: 16px;
  color: #333;
}

.find-item button:hover {
  color: grey;
}

.login {
  font-weight: 500;
  background-color: #dcdcdc;
  padding: 10px 20px;
  border-radius: 10px;
  transition: color 0.2s ease,
  background-color 0.2s ease,
  box-shadow 0.2s ease,
  transform 0.2s ease;
}

.login:hover,
.login:focus-visible {
  color: #fff;
  background-color: #222;
  box-shadow: 0 5px 12px rgb(0 0 0 / 18%);
  transform: translateY(-2px);
}

.login:active {
  transform: translateY(0);
}

.icon-filled {
  display: none;
}

.fav-btn:hover .icon-outline {
  display: none;
}

.fav-btn:hover .icon-filled {
  display: inline-block;
  color: red;
}

.prof-btn:hover .icon-outline {
  display: none;
}

.prof-btn:hover .icon-filled {
  display: inline-block;
  color: #000;
}

.cart-btn:hover i {
  color: black;
  -webkit-text-stroke: 1px black;
}

.cart-btn i {
  color: #fff;
  -webkit-text-stroke: 1px #000;
}

.news-content {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 60vh;
}

.slider {
  box-sizing: border-box;
  border-radius: 30px;
  width: 60%;
  height: 400px;
  padding: 3px;

  background: linear-gradient(
    135deg,
    #ff3b3b,
    #ffb13b,
    #f5ed35,
    #42ed70,
    #35d5ed,
    #465cff,
    #c13bff,
    #ff3b9d,
    #ff3b3b
  );

  background-size: 300% 300%;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.35);
  overflow: hidden;
  animation: rgb-slide 10s ease-in-out infinite;
}

@keyframes rgb-slide {
  0%,
  100% {
    background-position: 0% 50%;
  }

  50% {
    background-position: 100% 50%;
  }
}

.slider-track {
  display: flex;
  width: 100%;
  height: 100%;
  transition: transform 0.5s ease-in-out;
}

.slide {
  flex: 0 0 100%;
  min-width: 0;
  height: 100%;
  box-sizing: border-box;
  overflow: hidden;
}

.slide-figure {
  position: relative;
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: 27px;
}

.slide img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: 27px;
  filter: saturate(1.05) contrast(1.04);
}

.slide-caption {
  position: absolute;
  left: 28px;
  right: 28px;
  bottom: 26px;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 8px;
  padding: 16px 18px 18px;
  border: 1px solid rgba(255, 255, 255, 0.25);
  border-radius: 18px;
  background: rgba(15, 18, 28, 0.48);
  backdrop-filter: blur(10px);
  color: #fff;
  box-shadow: 0 16px 30px rgba(0, 0, 0, 0.2);
}

.slide-tag {
  display: inline-flex;
  align-items: center;
  padding: 6px 10px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.16);
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.08em;
  text-transform: uppercase;
}

.slide-caption strong {
  font-size: clamp(1.5rem, 2vw, 2.4rem);
  line-height: 1.1;
  font-weight: 700;
}

.slide-caption small {
  max-width: 46ch;
  font-size: 0.9rem;
  line-height: 1.5;
  color: rgba(255, 255, 255, 0.85);
}

@media (prefers-reduced-motion: reduce) {
  .slider {
    animation: none;
  }

  .slider-track {
    transition: none;
  }
}

.container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 40px 24px;
}

.header {
  margin-bottom: 32px;
}

.header h1 {
  margin-bottom: 8px;
  font-size: 32px;
}

.header p,
.description,
.stock {
  color: #777;
}

.products {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 24px;
}

.product-card {
  overflow: hidden;
  border-radius: 16px;
  background: white;
  box-shadow: 0 4px 16px #0000000a;
  transition: transform 0.2s, box-shadow 0.2s;
}

.product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 24px #00000012;
}

.product-image {
  height: 190px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #eeeeF2;
  color: #888;
}

.product-info {
  padding: 18px;
}

.product-info h2 {
  margin: 0 0 10px;
  font-size: 18px;
}

.description {
  min-height: 40px;
  font-size: 14px;
  line-height: 1.5;
}

.price {
  margin: 16px 0 8px;
  font-size: 22px;
  font-weight: 700;
}

.stock {
  font-size: 13px;
}

.buy-button {
  width: 100%;
  padding: 12px;
  border: none;
  border-radius: 10px;
  background: #1b1a1a;
  color: white;
  cursor: pointer;
  font-size: 14px;
}

.buy-button:hover:not(:disabled) {
  background: #383636;
}

.icon-filled {
  display: none;
}

.icon-filled {
  display: none;
}

.fav-btn .icon-filled,
.prof-btn .icon-filled {
  display: none;
}

.buy-button:disabled {
  background: #aaa;
  cursor: not-allowed;
}

.message {
  padding: 24px 0;
}

.error {
  color: #d32f2f;
}
</style>
