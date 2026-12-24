<script setup>
import { computed, onBeforeUnmount, ref } from 'vue'
import { useRouter } from 'vue-router'
import { addToBasket, favorites, removeFavorite as removeFromFavorites } from '@/stores/shop'

const router = useRouter()
const items = favorites
const message = ref('')
const messageType = ref('')
const itemCount = computed(() => items.value.length)
const total = computed(() => items.value.reduce((sum, item) => sum + item.price, 0))
let messageTimer

function formatPrice(value) {
  return value.toLocaleString('ru-RU') + ' ₽'
}

function pluralize(n, one, few, many) {
  const mod10 = n % 10
  const mod100 = n % 100
  if (mod10 === 1 && mod100 !== 11) return one
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) return few
  return many
}

function showMessage(text, type) {
  message.value = text
  messageType.value = type || ''
  clearTimeout(messageTimer)
  messageTimer = setTimeout(() => {
    message.value = ''
    messageType.value = ''
  }, 3200)
}

function removeFavorite(item) {
  removeFromFavorites(item.idProduct)
  showMessage(`«${item.nameProduct}» удалён из избранного`, 'success')
}

function addItemToBasket(item) {
  if (addToBasket(item)) {
    showMessage(`«${item.nameProduct}» добавлен в корзину`, 'success')
  } else {
    showMessage(`Не удалось добавить «${item.nameProduct}»: проверь остаток товара`, 'error')
  }
}

function addAllToBasket() {
  if (!items.value.length) return

  const addedCount = items.value.filter((item) => addToBasket(item)).length
  if (addedCount === 0) {
    showMessage('Не удалось добавить товары: проверь остатки', 'error')
    return
  }

  showMessage(
    `Добавлено в корзину товаров: ${addedCount} из ${itemCount.value}`,
    addedCount === itemCount.value ? 'success' : 'error',
  )
}

function goBack() {
  if (history.length > 1) {
    history.back()
  } else {
    router.push('/')
  }
}

onBeforeUnmount(() => clearTimeout(messageTimer))
</script>

<template>
  <main class="page">
    <section class="basket">
      <div class="basket-items">
        <div class="section-heading">
          <h2>Избранное</h2>
          <span class="items-count"
            >{{ itemCount }} {{ pluralize(itemCount, 'товар', 'товара', 'товаров') }}</span
          >
        </div>

        <div v-if="itemCount" class="favorites-list">
          <article v-for="item in items" :key="item.idProduct" class="favorite-item">
            <div class="favorite-image">
              <img
                v-if="item.photos?.[0]?.photoKey"
                class="favorite-photo"
                :src="`/api/files/view?key=${encodeURIComponent(item.photos[0].photoKey)}`"
                :alt="item.nameProduct"
              />
              <i v-else class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
            </div>
            <div class="favorite-info">
              <h3>{{ item.nameProduct }}</h3>
              <p class="favorite-meta">Товар</p>
              <strong class="favorite-price">{{ formatPrice(Number(item.price)) }}</strong>
            </div>
            <div class="favorite-actions">
              <button class="favorite-add" type="button" @click="addItemToBasket(item)">
                <i class="fa-solid fa-cart-plus"></i>
                В корзину
              </button>
              <button
                class="favorite-remove"
                type="button"
                aria-label="Удалить из избранного"
                @click="removeFavorite(item)"
              >
                <i class="fa-solid fa-xmark"></i>
              </button>
            </div>
          </article>
        </div>

        <div v-else class="empty-cart">
          <i class="fa-solid fa-heart"></i>
          <h3>В избранном пока пусто</h3>
          <p>Добавляй товары в избранное, чтобы вернуться к ним позже.</p>
        </div>
      </div>

      <aside class="order-summary">
        <div class="info">
          <h2>Сводка</h2>

          <div class="price-row">
            <span><i class="fa-solid fa-heart"></i> Товаров в избранном</span>
            <strong>{{ itemCount }}</strong>
          </div>

          <div class="total-row">
            <span>Итого</span>
            <strong>{{ formatPrice(total) }}</strong>
          </div>

          <div class="separator"></div>

          <p class="hint">
            Добавляй понравившиеся товары в корзину или удаляй их из избранного — список сохранится
            до следующего визита.
          </p>

          <button
            class="glow-on-hover"
            type="button"
            :disabled="!itemCount"
            @click="addAllToBasket"
          >
            Добавить всё в корзину
            <i class="fa-solid fa-cart-plus"></i>
          </button>

          <button class="glow-on-hover secondary" type="button" @click="goBack">
            <i class="fa-solid fa-arrow-left"></i>
            Вернуться назад
          </button>

          <p class="order-message" :class="messageType" aria-live="polite">{{ message }}</p>
        </div>
      </aside>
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

<style scoped src="../css/liked.css"></style>
<style scoped src="../css/foot.css"></style>
