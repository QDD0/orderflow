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
let isMounted = false

function setOrderMessage(text, type) {
  orderMessage.value = text
  orderMessageType.value = type
}

function updateAddress(coords) {
  selectedCoords = coords
  selectedAddress = ''

  const requestId = ++geocodeRequestId

  address.value = 'Определяем адрес...'
  mapStatus.value = ''
  mapStatusType.value = ''
  setOrderMessage('', '')
  isGeocoding.value = true

  window.ymaps
    .geocode(coords, { results: 1 })
    .then(function (result) {
      if (requestId !== geocodeRequestId) return

      const object = result.geoObjects.get(0)

      if (!object) {
        address.value = 'Адрес не найден'
        mapStatus.value = 'Попробуй выбрать другую точку на карте.'
        selectedCoords = null
        return
      }

      selectedAddress = object.getAddressLine()

      address.value = selectedAddress || 'Адрес не найден'

      if (selectedAddress) {
        mapStatus.value = 'Адрес определён'
        mapStatusType.value = 'success'
      } else {
        mapStatus.value = 'Не удалось определить адрес. Выбери другую точку.'
        mapStatusType.value = 'error'
        selectedCoords = null
      }
    })
    .catch(function (error) {
      if (requestId !== geocodeRequestId) return
      console.error('Ошибка геокодирования:', error)

      address.value = 'Не удалось определить адрес'
      mapStatus.value = 'Проверь API-ключ и доступность геокодера.'
      mapStatusType.value = 'error'
      selectedCoords = null
    })
    .finally(function () {
      if (requestId === geocodeRequestId) {
        isGeocoding.value = false
      }
    })
}

function init() {
  mapInstance = new window.ymaps.Map('map', {
    center: [55.751244, 37.618423],
    zoom: 12,
    controls: ['zoomControl', 'searchControl', 'geolocationControl'],
  })

  const placemark = new window.ymaps.Placemark(
    mapInstance.getCenter(),
    {},
    {
      draggable: true,
      preset: 'islands#redIcon',
    },
  )

  mapInstance.geoObjects.add(placemark)

  mapInstance.events.add('click', function (event) {
    const coords = event.get('coords')

    placemark.geometry.setCoordinates(coords)
    updateAddress(coords)
  })

  placemark.events.add('dragend', function () {
    updateAddress(placemark.geometry.getCoordinates())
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

  const [latitude, longitude] = selectedCoords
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

async function loadYandexMaps() {
  if (window.ymaps) {
    return window.ymaps
  }

  const apiKey = import.meta.env.VITE_YANDEX_MAPS_API_KEY
  if (!apiKey) {
    throw new Error('Не задан VITE_YANDEX_MAPS_API_KEY')
  }

  await new Promise((resolve, reject) => {
    const script = document.createElement('script')
    script.src = `https://api-maps.yandex.ru/2.1/?apikey=${encodeURIComponent(apiKey)}&lang=ru_RU`
    script.async = true
    script.onload = resolve
    script.onerror = () => reject(new Error('Не удалось загрузить API Яндекс.Карт'))
    document.head.append(script)
  })

  if (!window.ymaps) {
    throw new Error('API Яндекс.Карт загрузилось без объекта ymaps')
  }

  return window.ymaps
}

onMounted(async () => {
  isMounted = true

  try {
    const maps = await loadYandexMaps()
    maps.ready(() => {
      if (isMounted) init()
    })
  } catch (error) {
    console.error('Ошибка загрузки Яндекс.Карт:', error)
    mapStatus.value = error instanceof Error ? error.message : 'Не удалось загрузить Яндекс.Карты.'
    mapStatusType.value = 'error'
  }
})

onBeforeUnmount(() => {
  isMounted = false
  geocodeRequestId++
  mapInstance?.destroy()
})
</script>

<template>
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

        <p class="order-message" :class="orderMessageType" aria-live="polite">{{ orderMessage }}</p>
      </div>
    </aside>
  </section>
</template>

<style scoped>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

button,
input {
  font: inherit;
}

.page {
  max-width: 1440px;
  margin: 0 auto;
  padding: 40px 32px 60px;
}

.page-title {
  font-size: 30px;
  font-weight: 750;
  margin-bottom: 28px;
  letter-spacing: -0.8px;
}

.basket {
  --text: #1a1a1a;
  --muted: #777;
  --border: #e8e8e8;
  --surface: #fff;
  --background: #f5f6f8;
  --accent: #171717;
  --success: #16834a;
  --danger: #d93025;

  display: grid;
  grid-template-columns: minmax(0, 1fr) 400px;
  gap: 28px;
  align-items: start;
  width: min(1440px, 100%);
  margin: 0 auto;
  padding: 40px 32px 60px;
}

.basket-items,
.order-summary {
  background: var(--surface);
  border: 1px solid rgba(0, 0, 0, 0.035);
  border-radius: 20px;
  box-shadow: 0 8px 35px rgba(25, 35, 50, 0.055);
}

.basket-items {
  min-height: 650px;
  padding: 28px;
}

.section-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding-bottom: 22px;
  border-bottom: 1px solid var(--border);
}

.section-heading h2,
.order-summary h2 {
  font-size: 22px;
  font-weight: 750;
}

.items-count {
  color: var(--muted);
  font-size: 13px;
}

.empty-cart {
  min-height: 470px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 30px 16px;
}

.empty-cart > i {
  display: grid;
  place-items: center;
  width: 82px;
  height: 82px;
  margin-bottom: 22px;
  border-radius: 24px;
  background: #f2f3f5;
  color: #555;
  font-size: 30px;
}

.empty-cart h3 {
  font-size: 19px;
  margin-bottom: 8px;
}

.empty-cart p {
  max-width: 300px;
  color: var(--muted);
  font-size: 14px;
}

.order-summary {
  padding: 26px;
}

.order-summary .info {
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.order-summary h2 {
  margin-bottom: 2px;
}

.order-summary h3 {
  font-size: 15px;
  font-weight: 700;
  margin-bottom: -10px;
}

.price-row,
.total-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.price-row {
  font-size: 14px;
  color: #626262;
}

.price-row span {
  display: flex;
  align-items: center;
  gap: 9px;
}

.price-row i {
  width: 17px;
  color: #777;
  text-align: center;
}

.price-row strong {
  color: var(--text);
  font-weight: 600;
  white-space: nowrap;
}

.total-row {
  margin-top: -3px;
  font-size: 16px;
  font-weight: 650;
}

.total-row strong {
  font-size: 23px;
  font-weight: 800;
  letter-spacing: -0.5px;
}

.separator {
  width: 100%;
  height: 1px;
  background: var(--border);
}

.hint {
  margin-top: -10px;
  font-size: 12px;
  line-height: 1.6;
  color: var(--muted);
}

#map {
  width: 100%;
  height: 230px;
  border-radius: 13px;
  overflow: hidden;
  background: #eceef1;
  border: 1px solid var(--border);
}

.basket-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding-top: 18px;
}

.basket-product {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 14px;
  border: 1px solid var(--border);
  border-radius: 16px;
}

.basket-product-image {
  display: grid;
  place-items: center;
  width: 72px;
  height: 72px;
  flex-shrink: 0;
  border-radius: 14px;
  background: #f2f3f5;
  color: #555;
  font-size: 24px;
}

.basket-product-image img {
  width: 100%;
  height: 100%;
  padding: 6px;
  object-fit: contain;
}

.basket-product-info {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 6px;
  min-width: 0;
}

.basket-product-info h3 {
  font-size: 15px;
  overflow-wrap: anywhere;
}

.basket-product-actions {
  display: flex;
  align-items: center;
  gap: 8px;
}

.basket-product-actions button {
  min-width: 34px;
  min-height: 34px;
  border: 1px solid var(--border);
  border-radius: 8px;
  background: #fff;
  cursor: pointer;
}

.basket-product-actions button:disabled {
  cursor: not-allowed;
  opacity: 0.45;
}

.basket-product-actions .basket-product-remove {
  padding: 0 10px;
}

.address-panel {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 13px;
  background: #f7f8fa;
  border: 1px solid #ebedf0;
  border-radius: 12px;
  overflow-wrap: anywhere;
}

.address-panel > i {
  display: grid;
  place-items: center;
  flex-shrink: 0;
  width: 35px;
  height: 35px;
  border-radius: 10px;
  background: #fff;
  color: #333;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}

.address-content {
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 0;
}

.address-content strong {
  font-size: 12px;
  color: #777;
}

.address-content span {
  font-size: 13px;
  font-weight: 550;
  line-height: 1.5;
}

.map-status {
  margin-top: -12px;
  font-size: 12px;
  color: var(--muted);
}

.map-status.success,
.order-message.success {
  color: var(--success);
}

.map-status.error,
.order-message.error {
  color: var(--danger);
}

.type-order {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 8px;
}

.btn-checkbox {
  position: relative;
  min-width: 0;
  cursor: pointer;
}

.btn-checkbox input[type='radio'] {
  position: absolute;
  width: 1px;
  height: 1px;
  opacity: 0;
}

.btn-checkbox span {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  min-height: 76px;
  padding: 10px 4px;
  border: 1px solid var(--border);
  border-radius: 12px;
  background: #fff;
  color: #555;
  font-size: 12px;
  font-weight: 600;
  text-align: center;
  transition:
    border-color 0.2s ease,
    background 0.2s ease,
    color 0.2s ease,
    box-shadow 0.2s ease;
}

.btn-checkbox span i {
  font-size: 18px;
}

.btn-checkbox:hover span {
  border-color: #aaa;
  background: #fafafa;
}

.btn-checkbox.selected span,
.btn-checkbox input:checked + span {
  border-color: var(--accent);
  background: #f2f2f2;
  color: var(--accent);
  box-shadow: inset 0 0 0 1px var(--accent);
}

.btn-checkbox input:focus-visible + span {
  outline: 2px solid #777;
  outline-offset: 3px;
}

.glow-on-hover {
  width: 100%;
  height: 50px;
  border: none;
  outline: none;
  color: #fff;
  background: #111;
  cursor: pointer;
  position: relative;
  z-index: 0;
  border-radius: 10px;
}

.glow-on-hover:before {
  content: '';
  background: linear-gradient(
    45deg,
    #ff0000,
    #ff7300,
    #fffb00,
    #48ff00,
    #00ffd5,
    #002bff,
    #7a00ff,
    #ff00c8,
    #ff0000
  );
  position: absolute;
  top: -2px;
  left: -2px;
  background-size: 400%;
  z-index: -1;
  filter: blur(5px);
  width: calc(100% + 4px);
  height: calc(100% + 4px);
  animation: glowing 20s linear infinite;
  opacity: 0;
  transition: opacity 0.3s ease-in-out;
  border-radius: 10px;
}

/* анимация при нажатии */
.glow-on-hover:active {
  color: #000;
}

.glow-on-hover:active:after {
  background: transparent;
}

.glow-on-hover:hover:before {
  opacity: 1;
}

.glow-on-hover.secondary {
  color: var(--text);
  background: #fff;
}

.glow-on-hover.secondary:after {
  background: #fff;
  border: 1px solid var(--border);
}

.glow-on-hover.secondary:active:after {
  background: #f2f2f2;
}

.glow-on-hover:after {
  z-index: -1;
  content: '';
  position: absolute;
  width: 100%;
  height: 100%;
  background: #111;
  left: 0;
  top: 0;
  border-radius: 10px;
}

@keyframes glowing {
  0% {
    background-position: 0 0;
  }
  50% {
    background-position: 400% 0;
  }
  100% {
    background-position: 0 0;
  }
}

.order-message {
  font-size: 12px;
  line-height: 1.6;
  overflow-wrap: anywhere;
}

@media (max-width: 980px) {
  .basket {
    grid-template-columns: 1fr;
    padding: 24px 16px 40px;
  }

  .basket-items {
    min-height: auto;
  }

  .basket-product {
    flex-wrap: wrap;
  }

  .basket-product-actions {
    width: 100%;
    justify-content: flex-end;
  }
}
</style>
