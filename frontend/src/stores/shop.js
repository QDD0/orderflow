import { computed, ref, watch } from 'vue'

const FAVORITES_KEY = 'orderflow-favorites'
const BASKET_KEY = 'orderflow-basket'

function readItems(key) {
  if (typeof window === 'undefined') return []

  try {
    const storedItems = JSON.parse(window.localStorage.getItem(key) || '[]')
    return Array.isArray(storedItems) ? storedItems : []
  } catch (error) {
    console.error(`Не удалось прочитать данные ${key} из localStorage:`, error)
    return []
  }
}

function saveItems(key, items) {
  try {
    window.localStorage.setItem(key, JSON.stringify(items))
  } catch (error) {
    console.error(`Не удалось сохранить данные ${key} в localStorage:`, error)
  }
}

export const favorites = ref(readItems(FAVORITES_KEY))
export const basket = ref(readItems(BASKET_KEY))
export const favoriteCount = computed(() => favorites.value.length)
export const basketCount = computed(() =>
  basket.value.reduce((total, item) => total + (Number(item.quantity) || 0), 0),
)

watch(favorites, (items) => saveItems(FAVORITES_KEY, items), { deep: true })
watch(basket, (items) => saveItems(BASKET_KEY, items), { deep: true })

export function isFavorite(productId) {
  return favorites.value.some((item) => item.idProduct === productId)
}

export function toggleFavorite(product) {
  const index = favorites.value.findIndex((item) => item.idProduct === product.idProduct)

  if (index >= 0) {
    favorites.value.splice(index, 1)
    return false
  }

  favorites.value.push(product)
  return true
}

export function removeFavorite(productId) {
  favorites.value = favorites.value.filter((item) => item.idProduct !== productId)
}

export function basketQuantity(productId) {
  return basket.value.find((item) => item.product.idProduct === productId)?.quantity || 0
}

export function addToBasket(product, quantity = 1) {
  const available = Number(product.countProduct) || 0
  if (!product.idProduct || available <= 0 || quantity <= 0) return false

  const existingItem = basket.value.find((item) => item.product.idProduct === product.idProduct)
  const currentQuantity = existingItem?.quantity || 0
  if (currentQuantity + quantity > available) return false

  if (existingItem) {
    existingItem.quantity += quantity
  } else {
    basket.value.push({ product, quantity })
  }

  return true
}

export function setBasketQuantity(productId, quantity) {
  const item = basket.value.find((entry) => entry.product.idProduct === productId)
  if (!item) return

  if (quantity <= 0) {
    basket.value = basket.value.filter((entry) => entry.product.idProduct !== productId)
    return
  }

  item.quantity = Math.min(quantity, Number(item.product.countProduct) || quantity)
}

export function removeFromBasket(productId) {
  basket.value = basket.value.filter((item) => item.product.idProduct !== productId)
}
