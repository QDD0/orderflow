import { computed, ref, watch } from 'vue'

const FAVORITES_KEY = 'orderflow-favorites'
const BASKET_KEY = 'orderflow-basket'

function getBasketKey(email) {
  return email ? `orderflow-basket:${email.toLowerCase()}` : BASKET_KEY
}

function getEmailFromToken() {
  if (typeof window === 'undefined') return null

  const token = window.localStorage.getItem('token')
  if (!token) return null

  try {
    const base64 = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')
    const padded = base64.padEnd(base64.length + ((4 - (base64.length % 4)) % 4), '=')
    const payload = JSON.parse(window.atob(padded))
    return payload.sub || null
  } catch {
    return null
  }
}

function readItems(key) {
  if (typeof window === 'undefined') return []

  try {
    const storedItems = JSON.parse(window.localStorage.getItem(key) || '[]')
    if (!Array.isArray(storedItems)) return []

    const normalized = []
    for (const item of storedItems) {
      const productId = item?.product?.idProduct
      if (!productId) continue

      const available = Number(item.product.countProduct) || 0
      if (available <= 0) continue

      const existing = normalized.find((entry) => entry.product?.idProduct === productId)
      if (existing) {
        existing.quantity = Math.min(
          Math.max(Number(existing.quantity) || 0, Number(item.quantity) || 0),
          available,
        )
      } else {
        normalized.push({
          ...item,
          quantity: Math.min(Math.max(Number(item.quantity) || 1, 1), available),
        })
      }
    }

    return normalized
  } catch (error) {
    console.error(`Не удалось прочитать данные ${key} из localStorage:`, error)
    return []
  }
}

function readFavorites() {
  if (typeof window === 'undefined') return []

  try {
    const storedFavorites = JSON.parse(window.localStorage.getItem(FAVORITES_KEY) || '[]')
    if (!Array.isArray(storedFavorites)) return []

    const normalized = []
    const productIds = new Set()
    for (const product of storedFavorites) {
      const productId = product?.idProduct
      if (productId == null || productIds.has(productId)) continue

      productIds.add(productId)
      normalized.push(product)
    }

    return normalized
  } catch (error) {
    console.error(`Не удалось прочитать данные ${FAVORITES_KEY} из localStorage:`, error)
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

const initialEmail = getEmailFromToken()
let activeBasketKey = getBasketKey(initialEmail)

export const isLoggedIn = ref(typeof window !== 'undefined' && !!window.localStorage.getItem('token'))
export const favorites = ref(readFavorites())
export const basket = ref(readItems(activeBasketKey))
export const favoriteCount = computed(() => favorites.value.length)
export const basketCount = computed(() =>
  basket.value.reduce((total, item) => total + (Number(item.quantity) || 0), 0),
)

watch(favorites, (items) => saveItems(FAVORITES_KEY, items), { deep: true })
watch(basket, (items) => saveItems(activeBasketKey, items), { deep: true })

export function mergeBasketForUser(email) {
  if (!email) return

  const guestItems = readItems(BASKET_KEY)
  const accountItems = readItems(getBasketKey(email))
  const merged = [...accountItems]

  for (const guestItem of guestItems) {
    const id = guestItem.product?.idProduct
    if (!id) continue

    const existing = merged.find((item) => item.product?.idProduct === id)
    if (existing) {
      existing.quantity = Math.min(
        Math.max(Number(existing.quantity) || 0, Number(guestItem.quantity) || 0),
        Number(existing.product?.countProduct) || Infinity,
      )
    } else {
      merged.push(guestItem)
    }
  }

  activeBasketKey = getBasketKey(email)
  basket.value = merged
  saveItems(activeBasketKey, merged)
  saveItems(BASKET_KEY, [])
}

export function setAuthenticated(value) {
  isLoggedIn.value = Boolean(value)
}

export function switchToGuestBasket() {
  activeBasketKey = BASKET_KEY
  basket.value = readItems(BASKET_KEY)
}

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
  return basket.value.find((item) => item.product?.idProduct === productId)?.quantity || 0
}

export function addToBasket(product, quantity = 1) {
  const available = Number(product.countProduct) || 0
  if (!product.idProduct || available <= 0 || quantity <= 0) return false

  const existingItem = basket.value.find((item) => item.product?.idProduct === product.idProduct)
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
  const item = basket.value.find((entry) => entry.product?.idProduct === productId)
  if (!item) return

  if (quantity <= 0) {
    basket.value = basket.value.filter((entry) => entry.product?.idProduct !== productId)
    return
  }

  item.quantity = Math.min(quantity, Number(item.product.countProduct) || quantity)
}

export function removeFromBasket(productId) {
  basket.value = basket.value.filter((item) => item.product?.idProduct !== productId)
}
