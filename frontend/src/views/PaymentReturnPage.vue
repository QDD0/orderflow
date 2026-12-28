<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { basket, setAuthenticated, switchToGuestBasket } from '@/stores/shop'

const route = useRoute()
const router = useRouter()
const status = ref('PENDING')
const error = ref('')
const attempts = ref(0)
let pollTimer = null
let active = true

const paymentId = Number(route.query.payment_id)
const wasCancelled = route.query.status === 'cancelled'

async function checkPayment() {
  const token = window.localStorage.getItem('token')
  if (!token) {
    setAuthenticated(false)
    await router.replace('/auth/login')
    return
  }

  try {
    const response = await fetch(`/api/payments/${paymentId}`, {
      headers: { Authorization: `Bearer ${token}` },
    })
    if (response.status === 401) {
      window.localStorage.removeItem('token')
      setAuthenticated(false)
      switchToGuestBasket()
      await router.replace('/auth/login')
      return
    }
    if (!response.ok) throw new Error('Не удалось проверить статус платежа')

    const payment = await response.json()
    status.value = payment.status
    error.value = ''
    if (payment.status === 'SUCCESS') {
      basket.value = []
      return
    }
    if (payment.status === 'FAILED') return
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Не удалось проверить статус платежа'
  }

  attempts.value++
  if (active && attempts.value < 30) {
    pollTimer = window.setTimeout(checkPayment, 2000)
  }
}

onMounted(() => {
  if (wasCancelled) {
    status.value = 'CANCELLED'
  } else if (!Number.isInteger(paymentId) || paymentId <= 0) {
    status.value = 'INVALID'
  } else {
    checkPayment()
  }
})

onBeforeUnmount(() => {
  active = false
  if (pollTimer !== null) window.clearTimeout(pollTimer)
})
</script>

<template>
  <main class="payment-return">
    <section class="payment-return__card" aria-live="polite">
      <i
        class="fa-solid"
        :class="{
          'fa-circle-check': status === 'SUCCESS',
          'fa-circle-xmark': status === 'FAILED' || status === 'CANCELLED' || status === 'INVALID',
          'fa-spinner fa-spin': status === 'PENDING',
        }"
        aria-hidden="true"
      ></i>
      <h1 v-if="status === 'SUCCESS'">Оплата подтверждена</h1>
      <h1 v-else-if="status === 'FAILED'">Оплата не завершена</h1>
      <h1 v-else-if="status === 'CANCELLED'">Оплата отменена</h1>
      <h1 v-else-if="status === 'INVALID'">Не удалось найти платёж</h1>
      <h1 v-else>Проверяем оплату</h1>
      <p v-if="status === 'SUCCESS'">Оплата получена, заказ подтверждён.</p>
      <p v-else-if="status === 'FAILED'">Заказ отменён. Остатки товаров освобождены.</p>
      <p v-else-if="status === 'CANCELLED'">
        Платёж не подтверждён. Незавершённый заказ можно открыть в истории покупок.
      </p>
      <p v-else-if="status === 'PENDING'">
        Проверяем статус платежа у Stripe. Обычно подтверждение занимает несколько секунд.
      </p>
      <p v-if="error" class="payment-return__error" role="alert">{{ error }}</p>
      <nav>
        <router-link to="/history">История покупок</router-link>
        <router-link to="/catalog">В каталог</router-link>
      </nav>
    </section>
  </main>
</template>

<style scoped>
.payment-return {
  display: grid;
  min-height: 65vh;
  place-items: center;
  padding: 32px 20px;
  color: #1e293b;
}

.payment-return__card {
  width: min(100%, 520px);
  padding: 36px;
  border: 1px solid #e8ebf0;
  border-radius: 18px;
  background: #fff;
  box-shadow: 0 8px 28px rgba(25, 35, 50, 0.06);
  text-align: center;
}

.payment-return__card > i {
  margin-bottom: 16px;
  font-size: 34px;
}

.payment-return__card h1 {
  margin: 0 0 12px;
  font-size: 24px;
}

.payment-return__card p {
  color: #64748b;
  line-height: 1.6;
}

.payment-return__error {
  color: #b91c1c !important;
}

.payment-return__card nav {
  display: flex;
  justify-content: center;
  gap: 20px;
  margin-top: 24px;
}

.payment-return__card a {
  color: #1e293b;
  font-weight: 600;
}
</style>
