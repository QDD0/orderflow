<script setup>
import { ref, onMounted } from 'vue'

const API_URL = '/api'
const loading = ref(true)
const error = ref('')

const selectedPhotos = ref([])
const photoPreviews = ref([])

const products = ref([])
const brands = ref([])
const categories = ref([])

const modal = ref(null)

const selectedBrand = ref('')
const selectedCategory = ref('')

const newBrandName = ref('')
const newCategoryName = ref('')
const newCategoryDescription = ref('')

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
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'Не удалось загрузить товары'
  } finally {
    loading.value = false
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

function handlePhotos(event) {
  selectedPhotos.value = Array.from(event.target.files)
  photoPreviews.value.forEach((url) => URL.revokeObjectURL(url))
  photoPreviews.value = selectedPhotos.value.map((file) => URL.createObjectURL(file))
}

async function uploadPhoto(file) {
  const formData = new FormData()
  formData.append('file', file)

  const response = await fetch(`${API_URL}/files/upload`, {
    method: 'POST',
    body: formData,
  })

  if (!response.ok) {
    throw new Error('Не удалось загрузить фотографию')
  }

  const data = await response.json()
  return data.fileKey
}

async function createProduct() {
  errorMessage.value = ''
  successMessage.value = ''

  try {
    const parsedCharacteristic = JSON.parse(characteristic.value)

    const brandId =
      selectedBrand.value === 'new' ? await createBrand() : Number(selectedBrand.value)

    const categoryId =
      selectedCategory.value === 'new' ? await createCategory() : Number(selectedCategory.value)

    const photoKeys = await Promise.all(selectedPhotos.value.map((file) => uploadPhoto(file)))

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
        idBrand: brandId,
      },
      category: {
        idCategory: categoryId,
      },
      photos: photoKeys,
    }

    const response = await fetch(`${API_URL}/create`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(product),
    })

    if (!response.ok) {
      const errorText = await response.text()
      console.error('Ошибка backend:', errorText)
      throw new Error(`Не удалось создать товар: ${response.status}`)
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

    newBrandName.value = ''
    newCategoryName.value = ''
    newCategoryDescription.value = ''

    selectedBrand.value = ''
    selectedCategory.value = ''

    selectedPhotos.value = []

    photoPreviews.value.forEach((url) => URL.revokeObjectURL(url))
    photoPreviews.value = []
  } catch (err) {
    errorMessage.value = err instanceof SyntaxError ? 'Неверный JSON характеристик' : err.message
    console.error(err)
  }
}

async function createBrand() {
  const response = await fetch(`${API_URL}/brand`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      nameBrand: newBrandName.value.trim(),
    }),
  })

  if (!response.ok) {
    throw new Error('Не удалось создать бренд')
  }

  const brand = await response.json()

  brands.value.push(brand)

  return brand.idBrand
}

async function createCategory() {
  const response = await fetch(`${API_URL}/category`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      nameCategory: newCategoryName.value.trim(),
      descriptionCategory: newCategoryDescription.value.trim(),
    }),
  })

  if (!response.ok) {
    throw new Error('Не удалось создать категорию')
  }

  const category = await response.json()

  categories.value.push(category)

  return category.idCategory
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
      <input type="file" accept="image/*" multiple @change="handlePhotos" />

      <div class="photo-preview">
        <img
          v-for="(photo, index) in photoPreviews"
          :key="index"
          :src="photo"
          alt="Предпросмотр фотографии"
        />
      </div>

      <label>Бренд</label>
      <select v-model="selectedBrand" required>
        <option value="" disabled>Выберите бренд</option>

        <option v-for="brand in brands" :key="brand.idBrand" :value="brand.idBrand">
          {{ brand.nameBrand }}
        </option>

        <option value="new">+ Создать новый бренд</option>
      </select>

      <div v-if="selectedBrand === 'new'">
        <label>Название нового бренда</label>
        <input type="text" v-model.trim="newBrandName" placeholder="Например, Samsung" required />
      </div>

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

        <option value="new">+ Создать новую категорию</option>
      </select>

      <div v-if="selectedCategory === 'new'">
        <label>Название новой категории</label>
        <input
          type="text"
          v-model.trim="newCategoryName"
          placeholder="Например, Смартфоны"
          required
        />

        <label>Описание категории</label>
        <textarea v-model.trim="newCategoryDescription" placeholder="Описание категории"></textarea>
      </div>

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

.photo-preview {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.photo-preview img {
  width: 100px;
  height: 100px;
  object-fit: cover;
  border-radius: 8px;
}
</style>
