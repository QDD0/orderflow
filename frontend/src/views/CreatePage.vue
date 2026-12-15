<!--<script setup>-->
<!--import { ref, onMounted } from 'vue'-->

<!--const URL = 'http://localhost:8080/create'-->
<!--const items = ref([])-->
<!--const modal = ref(null)-->

<!--async function loadProducts() {-->
<!--  try {-->
<!--    const response = await fetch(URL)-->
<!--    if (!response.ok) throw new Error(response.status)-->
<!--    items.value = await response.json()-->
<!--  } catch (err) {-->
<!--    console.error(err)-->
<!--  }-->
<!--}-->

<!--const nameBrand = ref('')-->
<!--const nameCategory = ref('')-->
<!--const descriptionCategory = ref('')-->
<!--const nameProduct = ref('')-->
<!--const description = ref('')-->
<!--const characteristic = ref('')-->
<!--const sku = ref('')-->
<!--const price = ref(0)-->
<!--const countProduct = ref(0)-->
<!--const countReserved = ref(0)-->

<!--function openModal() {-->
<!--  modal.value?.showModal()-->
<!--}-->

<!--onMounted(loadProducts)-->
<!--</script>-->

<!--<template>-->
<!--  <h1>Управление</h1>-->
<!--  <input type="search" /><br /><br />-->

<!--  <button @click="openModal">добавить</button>-->

<!--  <dialog ref="modal" class="modal-window">-->
<!--    <form action="/create" method="post">-->
<!--      <h3>Создание товара</h3>-->
<!--      <input type="file" multiple /><br />-->

<!--      <select v-for="item in items" :key="item.idBrand">-->
<!--        <option>{{ item.nameBrand }}</option>-->
<!--      </select>-->
<!--      <label>Если нет, то создание нового бренда</label>-->
<!--      <input type="text" placeholder="Название бренда" v-model="nameBrand" /><br />-->

<!--      <select v-for="item in items" :key="item.idCategory">-->
<!--        <option>{{ item.nameCategory }}</option>-->
<!--      </select>-->
<!--      <label>Если нет, то создание новой категории</label>-->
<!--      <input type="text" placeholder="Название категории" v-model="nameCategory" /><br />-->

<!--      <select v-for="item in items" :key="item.idCategory">-->
<!--        <option>{{ item.descriptionCategory }}</option>-->
<!--      </select>-->
<!--      <label>Если нет, то создание нового описания категории</label>-->
<!--      <input type="text" placeholder="Описание категории" v-model="descriptionCategory" /><br />-->

<!--      <input type="text" placeholder="Название товара" v-model="nameProduct" /><br />-->
<!--      <input type="text" placeholder="Описание товара" v-model="description" /><br />-->
<!--      <input type="text" placeholder="Характеристики" v-model="characteristic" /><br />-->
<!--      <input type="text" placeholder="Артикул товара" v-model="sku" /><br />-->
<!--      <input type="number" placeholder="Цена" v-model="price" /><br />-->
<!--      <input type="number" placeholder="Количество товаров" v-model="countProduct" /><br />-->
<!--      <input type="number" placeholder="Количество в резерве" v-model="countReserved" /><br />-->
<!--      <router-link to="/create"><button type="submit">Добавить</button></router-link>-->
<!--      <br />-->
<!--      <form method="dialog">-->
<!--        <button>Закрыть</button>-->
<!--      </form>-->
<!--    </form>-->
<!--  </dialog>-->

<!--  <ul>-->
<!--    <li v-for="item in items" :key="item.idProduct">{{ item.nameProduct }}</li>-->
<!--  </ul>-->
<!--</template>-->

<!--<style scoped>-->
<!--.modal-window {-->
<!--  border-radius: 20px;-->
<!--  border: none;-->
<!--}-->
<!--</style>-->

<script setup>
import { ref, onMounted } from 'vue'

const API_URL = 'http://localhost:8080'

const products = ref([])
const brands = ref([])
const categories = ref([])

const modal = ref(null)

const selectedBrand = ref('')
const selectedCategory = ref('')

const nameProduct = ref('')
const description = ref('')
const characteristic = ref('')
const sku = ref('')
const price = ref(0)
const countProduct = ref(0)
const countReserved = ref(0)

const errorMessage = ref('')
const successMessage = ref('')

async function loadProducts() {
  try {
    const response = await fetch(`${API_URL}/create`)

    if (!response.ok) {
      throw new Error(`Ошибка: ${response.status}`)
    }

    products.value = await response.json()
  } catch (err) {
    console.error(err)
  }
}

async function loadBrands() {
  try {
    const response = await fetch(`${API_URL}/brand`)

    if (!response.ok) throw new Error(response.status)

    brands.value = await response.json()
  } catch (err) {
    console.error('Ошибка загрузки брендов:', err)
  }
}

async function loadCategories() {
  try {
    const response = await fetch(`${API_URL}/category`)

    if (!response.ok) throw new Error(response.status)

    categories.value = await response.json()
  } catch (err) {
    console.error('Ошибка загрузки категорий:', err)
  }
}

function openModal() {
  errorMessage.value = ''
  successMessage.value = ''
  modal.value?.showModal()
}

function closeModal() {
  modal.value?.close()
}

async function createProduct() {
  errorMessage.value = ''
  successMessage.value = ''

  try {
    const parsedCharacteristic = JSON.parse(characteristic.value)

    const product = {
      nameProduct: nameProduct.value,
      description: description.value,
      characteristic: parsedCharacteristic,
      sku: sku.value,
      price: Number(price.value),
      countProduct: Number(countProduct.value),
      countReserved: Number(countReserved.value),
      isActive: true,

      brand: {
        idBrand: Number(selectedBrand.value),
      },

      category: {
        idCategory: Number(selectedCategory.value),
      },
    }

    const response = await fetch(`${API_URL}/create`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(product),
    })

    if (!response.ok) {
      throw new Error(`Ошибка создания товара: ${response.status}`)
    }

    const savedProduct = await response.json()

    products.value.push(savedProduct)

    successMessage.value = 'Товар успешно создан!'

    nameProduct.value = ''
    description.value = ''
    characteristic.value = ''
    sku.value = ''
    price.value = 0
    countProduct.value = 0
    countReserved.value = 0
    selectedBrand.value = ''
    selectedCategory.value = ''
  } catch (err) {
    errorMessage.value = err instanceof SyntaxError ? 'Неверный JSON характеристик' : err.message

    console.error(err)
  }
}

onMounted(() => {
  loadProducts()
  loadBrands()
  loadCategories()
})
</script>

<template>
  <h1>Управление товарами</h1>

  <input type="search" placeholder="Поиск товара" />

  <button @click="openModal">Добавить товар</button>

  <dialog ref="modal" class="modal-window">
    <form @submit.prevent="createProduct">
      <h3>Создание товара</h3>

      <label>Бренд</label>
      <select v-model="selectedBrand" required>
        <option value="" disabled>Выберите бренд</option>

        <option v-for="brand in brands" :key="brand.idBrand" :value="brand.idBrand">
          {{ brand.nameBrand }}
        </option>
      </select>

      <label>Категория</label>
      <select v-model="selectedCategory" required>
        <option value="" disabled>Выберите категорию</option>

        <option
          v-for="category in categories"
          :key="category.idCategory"
          :value="category.idCategory"
        >
          {{ category.nameCategory }}
        </option>
      </select>

      <label>Название товара</label>
      <input type="text" v-model.trim="nameProduct" required />

      <label>Описание товара</label>
      <textarea v-model="description"></textarea>

      <label>Характеристики (JSON)</label>
      <textarea
        v-model="characteristic"
        placeholder='{"ram":"12 GB","storage":"256 GB"}'
        required
      ></textarea>

      <label>Артикул</label>
      <input type="text" v-model.trim="sku" required />

      <label>Цена</label>
      <input type="number" v-model.number="price" min="0.01" step="0.01" required />

      <label>Количество товаров</label>
      <input type="number" v-model.number="countProduct" min="0" required />

      <label>Количество в резерве</label>
      <input type="number" v-model.number="countReserved" min="0" required />

      <p v-if="errorMessage">{{ errorMessage }}</p>
      <p v-if="successMessage">{{ successMessage }}</p>

      <button type="submit">Добавить</button>
      <button type="button" @click="closeModal">Закрыть</button>
    </form>
  </dialog>

  <ul>
    <li v-for="product in products" :key="product.idProduct">
      {{ product.nameProduct }}
    </li>
  </ul>
</template>

<style scoped>
.modal-window {
  border-radius: 20px;
  border: none;
  padding: 25px;
  max-width: 500px;
  width: 90%;
}

.modal-window form {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.modal-window input,
.modal-window select,
.modal-window textarea {
  padding: 8px;
}

.modal-window textarea {
  min-height: 70px;
}
</style>
