<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { basket as basketItems, removeFromBasket, setBasketQuantity } from '@/stores/shop'

const router = useRouter()
const address = ref('Выбери точку на карте')
const mapStatus = ref('')
const mapStatusType = ref('')
const orderMessage = ref('')
const orderMessageType = ref('')
const selectedPayment = ref('')
const isGeocoding = ref(false)
const items = basketItems
const itemCount = computed(() => items.value.reduce((sum, item) => sum + item.quantity, 0))
const productsTotal = computed(() =>
  items.value.reduce((sum, item) => sum + Number(item.product.price) * item.quantity, 0),
)
let selectedCoords = null
let selectedAddress = ''
let geocodeRequestId = 0
let mapInstance = null
let marker = null
let isMounted = false

function setOrderMessage(text, type) {
  orderMessage.value = text
  orderMessageType.value = type
}

async function updateAddress(coords) {
  selectedCoords = coords
  selectedAddress = ''

  const requestId = ++geocodeRequestId

  address.value = 'Определяем адрес...'
  mapStatus.value = ''
  mapStatusType.value = ''
  setOrderMessage('', '')
  isGeocoding.value = true

  try {
    const token = import.meta.env.VITE_MAPBOX_TOKEN
    const query = new URLSearchParams({
      longitude: String(coords[0]),
      latitude: String(coords[1]),
      language: 'ru',
      access_token: token,
    })
    const response = await fetch(`https://api.mapbox.com/search/geocode/v6/reverse?${query}`)

    if (!response.ok) {
      throw new Error(`Mapbox Geocoding API вернул статус ${response.status}`)
    }

    const result = await response.json()
    if (requestId !== geocodeRequestId) return

    const properties = result.features?.[0]?.properties
    selectedAddress =
      properties?.full_address ||
      [properties?.name, properties?.place_formatted].filter(Boolean).join(', ')

    if (!selectedAddress) {
      address.value = 'Адрес не найден'
      mapStatus.value = 'Попробуй выбрать другую точку на карте.'
      mapStatusType.value = 'error'
      selectedCoords = null
      return
    }

    address.value = selectedAddress
    mapStatus.value = 'Адрес определён'
    mapStatusType.value = 'success'
  } catch (error) {
    if (requestId !== geocodeRequestId) return
    console.error('Ошибка геокодирования Mapbox:', error)
    address.value = 'Не удалось определить адрес'
    mapStatus.value = 'Проверь токен Mapbox и доступность Geocoding API.'
    mapStatusType.value = 'error'
    selectedCoords = null
  } finally {
    if (requestId === geocodeRequestId) {
      isGeocoding.value = false
    }
  }
}

async function init() {
  const token = import.meta.env.VITE_MAPBOX_TOKEN
  if (!token) {
    throw new Error('Не задан VITE_MAPBOX_TOKEN в frontend/.env')
  }

  const [{ default: mapboxgl }] = await Promise.all([
    import('mapbox-gl'),
    import('mapbox-gl/dist/mapbox-gl.css'),
  ])
  if (!isMounted) return

  const center = [37.618423, 55.751244]
  mapInstance = new mapboxgl.Map({
    accessToken: token,
    container: 'map',
    style: 'mapbox://styles/mapbox/streets-v12',
    center,
    zoom: 12,
  })
  mapInstance.addControl(new mapboxgl.NavigationControl(), 'top-right')

  marker = new mapboxgl.Marker({ color: '#d93025', draggable: true })
    .setLngLat(center)
    .addTo(mapInstance)

  mapInstance.on('click', (event) => {
    const coords = [event.lngLat.lng, event.lngLat.lat]
    marker.setLngLat(coords)
    updateAddress(coords)
  })

  marker.on('dragend', () => {
    const { lng, lat } = marker.getLngLat()
    updateAddress([lng, lat])
  })

  mapInstance.on('error', (event) => {
    console.error('Ошибка загрузки Mapbox:', event.error)
    mapStatus.value = 'Не удалось загрузить карту Mapbox. Проверь токен и подключение.'
    mapStatusType.value = 'error'
  })
}

function placeOrder() {
  if (isGeocoding.value) return

  if (!selectedCoords || !selectedAddress) {
    setOrderMessage('Сначала укажи адрес доставки на карте.', 'error')
    return
  }

  if (!selectedPayment.value) {
    setOrderMessage('Выбери один способ оплаты.', 'error')
    return
  }

  const [longitude, latitude] = selectedCoords
  const paymentLabels = {
    card: 'Картой',
    cash: 'Наличными',
    usdc: 'USDC',
  }
  setOrderMessage(
    'Проверки пройдены! Адрес: ' +
      selectedAddress +
      '. Оплата: ' +
      paymentLabels[selectedPayment.value] +
      '. Координаты: ' +
      latitude.toFixed(6) +
      ', ' +
      longitude.toFixed(6) +
      '. Для создания заказа подключи отправку данных на сервер.',
    'success',
  )
}

function goBack() {
  if (history.length > 1) {
    router.back()
  } else {
    router.push('/')
  }
}

function formatPrice(value) {
  return `${value.toLocaleString('ru-RU')} ₽`
}

onMounted(async () => {
  isMounted = true
  try {
    await init()
  } catch (error) {
    console.error('Ошибка инициализации Mapbox:', error)
    mapStatus.value = error instanceof Error ? error.message : 'Не удалось загрузить карту Mapbox.'
    mapStatusType.value = 'error'
  }
})

onBeforeUnmount(() => {
  isMounted = false
  geocodeRequestId++
  mapInstance?.remove()
})
</script>

<template>
  <main class="page">
    <section class="basket">
      <div class="basket-items">
        <div class="section-heading">
          <h2>Твои товары</h2>
          <span class="items-count">{{ itemCount }} товаров</span>
        </div>

        <div v-if="!items.length" class="item">
          <div class="empty-cart">
            <i class="fa-solid fa-basket-shopping"></i>
            <h3>Корзина пока пуста</h3>
            <p>Добавь товары, чтобы перейти к оформлению заказа.</p>
          </div>
        </div>
        <div v-else class="basket-list">
          <article v-for="entry in items" :key="entry.product.idProduct" class="basket-product">
            <div class="basket-product-image">
              <img
                v-if="entry.product.photos?.[0]?.photoKey"
                :src="`/api/files/view?key=${encodeURIComponent(entry.product.photos[0].photoKey)}`"
                :alt="entry.product.nameProduct"
              />
              <i v-else class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
            </div>
            <div class="basket-product-info">
              <h3>{{ entry.product.nameProduct }}</h3>
              <strong>{{ formatPrice(Number(entry.product.price)) }}</strong>
            </div>
            <div class="basket-product-actions">
              <button
                type="button"
                :aria-label="`Уменьшить количество ${entry.product.nameProduct}`"
                @click="setBasketQuantity(entry.product.idProduct, entry.quantity - 1)"
              >
                −
              </button>
              <span>{{ entry.quantity }}</span>
              <button
                type="button"
                :aria-label="`Увеличить количество ${entry.product.nameProduct}`"
                :disabled="entry.quantity >= entry.product.countProduct"
                @click="setBasketQuantity(entry.product.idProduct, entry.quantity + 1)"
              >
                +
              </button>
              <button
                class="basket-product-remove"
                type="button"
                @click="removeFromBasket(entry.product.idProduct)"
              >
                Удалить
              </button>
            </div>
          </article>
        </div>
      </div>

      <aside class="order-summary">
        <div class="info">
          <h2>Оформление заказа</h2>

          <div class="price-row">
            <span><i class="fa-solid fa-cube"></i> Сумма товаров</span>
            <strong id="products-price">{{ formatPrice(productsTotal) }}</strong>
          </div>

          <div class="price-row">
            <span><i class="fa-solid fa-truck"></i> Доставка</span>
            <strong id="delivery-price">Бесплатно</strong>
          </div>

          <div class="total-row">
            <span>Итого</span>
            <strong id="total-price">{{ formatPrice(productsTotal) }}</strong>
          </div>

          <div class="separator"></div>

          <h3>Адрес доставки</h3>
          <p class="hint">Нажми на карту или передвинь метку, чтобы указать адрес.</p>

          <div id="map"></div>

          <div class="address-panel">
            <i class="fa-solid fa-location-dot"></i>
            <div class="address-content">
              <strong>Адрес</strong>
              <span aria-live="polite">{{ address }}</span>
            </div>
          </div>

          <p class="map-status" :class="mapStatusType" aria-live="polite">{{ mapStatus }}</p>

          <h3>Способ оплаты</h3>

          <div class="type-order">
            <label class="btn-checkbox" :class="{ selected: selectedPayment === 'card' }">
              <input v-model="selectedPayment" type="radio" name="payment" value="card" />
              <span>
                <i class="fa-regular fa-credit-card"></i>
                Картой
              </span>
            </label>

            <label class="btn-checkbox" :class="{ selected: selectedPayment === 'cash' }">
              <input v-model="selectedPayment" type="radio" name="payment" value="cash" />
              <span>
                <i class="fa-solid fa-money-bill-wave"></i>
                Наличными
              </span>
            </label>

            <label class="btn-checkbox" :class="{ selected: selectedPayment === 'usdc' }">
              <input v-model="selectedPayment" type="radio" name="payment" value="usdc" />
              <span>
                <i class="fa-brands fa-bitcoin"></i>
                USDC
              </span>
            </label>
          </div>

          <button class="glow-on-hover" type="button" :disabled="isGeocoding" @click="placeOrder">
            Оформить заказ
            <i class="fa-solid fa-arrow-right"></i>
          </button>

          <button class="glow-on-hover secondary" type="button" @click="goBack">
            <i class="fa-solid fa-arrow-left"></i>
            Вернуться назад
          </button>

          <p class="order-message" :class="orderMessageType" aria-live="polite">
            {{ orderMessage }}
          </p>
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

<style scoped src="../css/basket.css"></style>
<style scoped src="../css/foot.css"></style>
