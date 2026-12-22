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
</template>

<style scoped src="../css/basket.css"></style>
