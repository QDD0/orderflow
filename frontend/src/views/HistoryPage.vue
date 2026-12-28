<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { setAuthenticated, switchToGuestBasket } from '@/stores/shop'

const router = useRouter()
const orders = ref([])
const loading = ref(true)
const error = ref('')
const failedPhotoIds = ref(new Set())
const paymentErrorByOrderId = ref({})
const payingOrderId = ref(null)

const statusLabels = {
  PENDING: 'Ожидает подтверждения',
  CONFIRMED: 'Подтверждён',
  PROCESSING: 'В обработке',
  SHIPPED: 'Отправлен',
  DELIVERED: 'Доставлен',
  CANCELLED: 'Отменён',
}
const paymentStatusLabels = {
  PENDING: 'Ожидает оплаты',
  SUCCESS: 'Оплачен',
  FAILED: 'Не оплачен',
  REFUNDED: 'Возвращён',
}

function formatPrice(value) {
  return `${Number(value || 0).toLocaleString('ru-RU')} ₽`
}

function formatDate(value) {
  const date = new Date(value)
  return Number.isNaN(date.getTime())
    ? 'Дата не указана'
    : new Intl.DateTimeFormat('ru-RU', {
        dateStyle: 'medium',
        timeStyle: 'short',
      }).format(date)
}

function deliveryAddress(order) {
  return [
    order.deliveryCountry,
    order.deliveryCity,
    order.deliveryStreet,
    order.deliveryHouse,
    order.deliveryApartment ? `кв. ${order.deliveryApartment}` : '',
  ]
    .filter(Boolean)
    .join(', ')
}

function markPhotoUnavailable(itemId) {
  failedPhotoIds.value = new Set(failedPhotoIds.value).add(itemId)
}

async function continuePayment(order) {
  const token = window.localStorage.getItem('token')
  if (!token || payingOrderId.value !== null) return

  payingOrderId.value = order.id
  paymentErrorByOrderId.value = { ...paymentErrorByOrderId.value, [order.id]: '' }
  try {
    const response = await fetch(`/api/payments/orders/${order.id}/checkout`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Idempotency-Key': crypto.randomUUID(),
      },
    })
    if (response.status === 401) {
      window.localStorage.removeItem('token')
      setAuthenticated(false)
      switchToGuestBasket()
      await router.replace('/auth/login')
      return
    }
    if (!response.ok) {
      const body = await response.json().catch(() => null)
      throw new Error(body?.detail || 'Не удалось открыть оплату')
    }

    const payment = await response.json()
    window.location.assign(payment.checkoutUrl)
  } catch (err) {
    paymentErrorByOrderId.value = {
      ...paymentErrorByOrderId.value,
      [order.id]: err instanceof Error ? err.message : 'Не удалось открыть оплату',
    }
  } finally {
    payingOrderId.value = null
  }
}

async function loadOrders() {
  const token = window.localStorage.getItem('token')
  if (!token) {
    setAuthenticated(false)
    await router.replace('/auth/login')
    return
  }

  try {
    const response = await fetch('/api/history', {
      headers: { Authorization: `Bearer ${token}` },
    })

    if (response.status === 401) {
      window.localStorage.removeItem('token')
      setAuthenticated(false)
      switchToGuestBasket()
      await router.replace('/auth/login')
      return
    }
    if (!response.ok) throw new Error('Не удалось загрузить историю покупок')

    orders.value = await response.json()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Не удалось загрузить историю покупок'
  } finally {
    loading.value = false
  }
}

onMounted(loadOrders)
</script>

<template>
  <main class="history-page">
    <header class="history-page__header">
      <div>
        <h1>История покупок</h1>
        <p>Ваши заказы, от новых к старым</p>
      </div>
      <router-link to="/profile" class="history-page__back">
        <i class="fa-solid fa-arrow-left" aria-hidden="true"></i>
        В профиль
      </router-link>
    </header>

    <p v-if="loading" class="history-page__message" role="status">Загружаем заказы...</p>
    <p v-else-if="error" class="history-page__message history-page__message--error" role="alert">
      {{ error }}
    </p>
    <section v-else-if="orders.length" class="history-list" aria-label="Список заказов">
      <article v-for="order in orders" :key="order.id" class="history-order">
        <header class="history-order__header">
          <div>
            <h2>Заказ №{{ order.id }}</h2>
            <time :datetime="order.createdAt">{{ formatDate(order.createdAt) }}</time>
          </div>
          <span class="history-order__status">
            {{ statusLabels[order.status] || order.status || 'Статус неизвестен' }}
          </span>
        </header>

        <ul v-if="order.items?.length" class="history-order__items">
          <li v-for="item in order.items" :key="item.id">
            <img
              v-if="item.photoKey && !failedPhotoIds.has(item.id)"
              class="history-order__item-image"
              :src="`/api/files/view?key=${encodeURIComponent(item.photoKey)}`"
              :alt="item.productName"
              loading="lazy"
              @error="markPhotoUnavailable(item.id)"
            />
            <div v-else class="history-order__item-image history-order__item-placeholder">
              <i class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
            </div>
            <span>
              {{ item.productName }}
              <small v-if="item.productSku">Артикул: {{ item.productSku }}</small>
              <small>Количество: {{ item.quantity }}</small>
            </span>
            <strong>{{ formatPrice(item.subtotal ?? item.price * item.quantity) }}</strong>
          </li>
        </ul>

        <div class="history-order__details">
          <div>
            <span>Доставка</span>
            <strong>{{ deliveryAddress(order) || 'Адрес не указан' }}</strong>
          </div>
          <div>
            <span>Оплата</span>
            <strong>{{ paymentStatusLabels[order.paymentStatus] || 'Не создана' }}</strong>
          </div>
          <div class="history-order__total">
            <span>Сумма заказа</span>
            <strong>{{ formatPrice(order.totalPrice) }}</strong>
          </div>
        </div>
        <div v-if="order.status === 'PENDING'" class="history-order__payment-actions">
          <p v-if="paymentErrorByOrderId[order.id]" role="alert">
            {{ paymentErrorByOrderId[order.id] }}
          </p>
          <button
            type="button"
            :disabled="payingOrderId !== null"
            @click="continuePayment(order)"
          >
            {{ payingOrderId === order.id ? 'Открываем Stripe...' : 'Продолжить оплату в EUR' }}
          </button>
        </div>
      </article>
    </section>
    <section v-else class="history-empty">
      <i class="fa-solid fa-clock-rotate-left" aria-hidden="true"></i>
      <h2>Заказов пока нет</h2>
      <p>Оформленные заказы появятся здесь.</p>
      <router-link to="/catalog">Перейти в каталог</router-link>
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

<style scoped src="../css/history.css"></style>
<style scoped src="../css/foot.css"></style>
