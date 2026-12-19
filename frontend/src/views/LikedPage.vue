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
</template>

<style scoped>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

[hidden] {
  display: none !important;
}

.page {
  --text: #1a1a1a;
  --muted: #777;
  --border: #e8e8e8;
  --surface: #fff;
  --background: #f5f6f8;
  --accent: #171717;
  --success: #16834a;
  --danger: #d93025;

  max-width: 1440px;
  margin: 0 auto;
  padding: 40px 32px 60px;
  min-height: 100vh;
  color: var(--text);
  font-family: 'Segoe UI', Roboto, Arial, sans-serif;
  line-height: 1.5;
}

.basket {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 400px;
  gap: 28px;
  align-items: start;
  width: 100%;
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

.favorites-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding-top: 18px;
}

.favorite-item {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 14px;
  border: 1px solid var(--border);
  border-radius: 16px;
  background: #fff;
  transition:
    border-color 0.2s ease,
    box-shadow 0.2s ease,
    transform 0.15s ease;
}

.favorite-item:hover {
  border-color: #d6d6d6;
  box-shadow: 0 6px 20px rgba(25, 35, 50, 0.07);
}

.favorite-image {
  display: grid;
  place-items: center;
  width: 72px;
  height: 72px;
  flex-shrink: 0;
  border-radius: 14px;
  background: #f2f3f5;
  color: #555;
  font-size: 26px;
}

.favorite-image img {
  width: 100%;
  height: 100%;
  padding: 6px;
  border-radius: inherit;
  object-fit: contain;
}

.favorite-info {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.favorite-info h3 {
  font-size: 15px;
  font-weight: 700;
  line-height: 1.3;
}

.favorite-meta {
  font-size: 12px;
  color: var(--muted);
}

.favorite-price {
  margin-top: 4px;
  font-size: 16px;
  font-weight: 800;
  letter-spacing: -0.3px;
}

.favorite-actions {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}

.favorite-add {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  padding: 10px 14px;
  border: 1px solid var(--border);
  border-radius: 10px;
  background: #fff;
  color: var(--text);
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  white-space: nowrap;
  transition:
    background 0.2s ease,
    border-color 0.2s ease,
    color 0.2s ease;
}

.favorite-add:hover {
  border-color: var(--accent);
  background: var(--accent);
  color: #fff;
}

.favorite-remove {
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border: 1px solid var(--border);
  border-radius: 10px;
  background: #fff;
  color: #999;
  cursor: pointer;
  transition:
    color 0.2s ease,
    border-color 0.2s ease,
    background 0.2s ease;
}

.favorite-remove:hover {
  border-color: #f3c6c2;
  background: #fff5f4;
  color: var(--danger);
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
  margin-top: -8px;
  font-size: 12px;
  line-height: 1.6;
  color: var(--muted);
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
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  font-weight: 600;
  transition: opacity 0.2s ease;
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

.glow-on-hover:active {
  color: white;
}

.glow-on-hover:active:after {
  background: rgb(32, 32, 32);
}

.glow-on-hover:hover:before {
  opacity: 1;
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

.glow-on-hover:disabled {
  opacity: 0.45;
  cursor: not-allowed;
}

.glow-on-hover:disabled:hover:before {
  opacity: 0;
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

.order-message.success {
  color: var(--success);
}

.order-message.error {
  color: var(--danger);
}

@media (max-width: 980px) {
  .page {
    padding: 24px 16px 40px;
  }

  .basket {
    grid-template-columns: 1fr;
  }

  .basket-items {
    min-height: auto;
  }

  .favorite-item {
    flex-wrap: wrap;
  }

  .favorite-actions {
    width: 100%;
    justify-content: flex-end;
  }
}

@media (max-width: 600px) {
  .page {
    padding: 20px 12px 32px;
  }

  .basket-items,
  .order-summary {
    padding: 20px;
  }

  .section-heading {
    align-items: flex-start;
    flex-direction: column;
    gap: 6px;
  }

  .favorite-item {
    align-items: flex-start;
    gap: 12px;
  }

  .favorite-image {
    width: 58px;
    height: 58px;
    font-size: 22px;
  }

  .favorite-info {
    flex-basis: calc(100% - 74px);
  }

  .favorite-actions {
    justify-content: flex-start;
  }
}
</style>
