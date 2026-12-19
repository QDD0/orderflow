<script setup>
import { ref, onMounted } from 'vue'

const API_URL = '/api'
const loading = ref(true)
const error = ref('')

const selectedPhotos = ref([])
const photoPreviews = ref([])
const currentPhotos = ref([])

const products = ref([])
const brands = ref([])
const categories = ref([])

const modal = ref(null)
const editingProductId = ref(null)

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
const productActionError = ref('')

function photoUrl(fileKey) {
  return `${API_URL}/files/view?key=${encodeURIComponent(fileKey)}`
}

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
  editingProductId.value = null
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
  selectedPhotos.value = []
  currentPhotos.value = []
  photoPreviews.value.forEach((url) => URL.revokeObjectURL(url))
  photoPreviews.value = []
  errorMessage.value = ''
  successMessage.value = ''
  modal.value?.showModal()
}

function openEditModal(product) {
  editingProductId.value = product.idProduct
  currentPhotos.value = product.photos ?? []
  selectedPhotos.value = []
  photoPreviews.value.forEach((url) => URL.revokeObjectURL(url))
  photoPreviews.value = []
  nameProduct.value = product.nameProduct ?? ''
  description.value = product.description ?? ''
  characteristic.value = JSON.stringify(product.characteristic ?? {}, null, 2)
  sku.value = product.sku ?? ''
  price.value = Number(product.price)
  countProduct.value = product.countProduct ?? 0
  countReserved.value = product.countReserved ?? 0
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

async function updateProduct() {
  errorMessage.value = ''
  successMessage.value = ''

  try {
    const parsedCharacteristic = JSON.parse(characteristic.value)
    const photoKeys =
      selectedPhotos.value.length > 0
        ? await Promise.all(selectedPhotos.value.map((file) => uploadPhoto(file)))
        : undefined
    const product = {
      nameProduct: nameProduct.value,
      description: description.value,
      characteristic: parsedCharacteristic,
      sku: sku.value,
      price: Number(price.value),
      countProduct: Number(countProduct.value),
      countReserved: Number(countReserved.value),
      ...(photoKeys ? { photos: photoKeys } : {}),
    }

    const response = await fetch(`${API_URL}/create/${editingProductId.value}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(product),
    })

    if (!response.ok) {
      const errorText = await response.text()
      throw new Error(errorText || `Ошибка сервера: ${response.status}`)
    }

    const updatedProduct = await response.json()
    const index = products.value.findIndex(
      (item) => item.idProduct === Number(editingProductId.value),
    )
    if (index !== -1) products.value[index] = updatedProduct

    successMessage.value = 'Товар успешно обновлён'
    editingProductId.value = null
    photoPreviews.value.forEach((url) => URL.revokeObjectURL(url))
    photoPreviews.value = []
    selectedPhotos.value = []
    currentPhotos.value = []
    closeModal()
  } catch (err) {
    errorMessage.value = err instanceof SyntaxError ? 'Неверный JSON характеристик' : err.message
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

async function deleteProduct(id) {
  productActionError.value = ''
  try {
    const response = await fetch(`${API_URL}/create/${id}`, {
      method: 'DELETE',
    })

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`)
    }

    const product = products.value.find((el) => el.idProduct === Number(id))
    if (product) product.isActive = false
  } catch (err) {
    productActionError.value = `Не удалось скрыть товар: ${err.message}`
  }
}

async function restoreProduct(id) {
  productActionError.value = ''
  try {
    const response = await fetch(`${API_URL}/create/${id}/restore`, {
      method: 'PUT',
    })

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`)
    }

    const product = products.value.find((el) => el.idProduct === Number(id))
    if (product) product.isActive = true
  } catch (err) {
    productActionError.value = `Не удалось вернуть товар в каталог: ${err.message}`
  }
}

onMounted(() => {
  loadProducts()
  loadBrands()
  loadCategories()
})
</script>

<template>
  <main class="create-page">
    <h1 class="create-page__title">Управление товарами</h1>

    <input class="create-page__search" type="search" placeholder="Поиск товара" />

    <button class="add-page__button" type="button" @click="openModal">Добавить товар</button>
    <router-link to="/"
      ><button class="back-page__button" type="button" @click="openModal">
        Назад
      </button></router-link
    >

    <dialog ref="modal" class="create-page__modal">
      <form @submit.prevent="editingProductId ? updateProduct() : createProduct()">
        <h3>{{ editingProductId ? 'Редактирование товара' : 'Создание товара' }}</h3>
        <label>
          Фото
          <span v-if="editingProductId">
            (новые фотографии заменят текущие; оставьте поле пустым, чтобы сохранить текущие)
          </span>
        </label>
        <input type="file" accept="image/*" multiple @change="handlePhotos" />

        <div v-if="editingProductId && currentPhotos.length" class="create-page__photo-preview">
          <p>Текущие фотографии (выбор новых заменит их):</p>
          <img
            v-for="photo in currentPhotos"
            :key="photo.idPhoto"
            :src="photoUrl(photo.photoKey)"
            alt="Текущая фотография товара"
          />
        </div>

        <div v-if="photoPreviews.length" class="create-page__photo-preview">
          <img
            v-for="(photo, index) in photoPreviews"
            :key="index"
            :src="photo"
            alt="Предпросмотр новой фотографии"
          />
        </div>

        <template v-if="!editingProductId">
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
            <input
              type="text"
              v-model.trim="newBrandName"
              placeholder="Например, Samsung"
              required
            />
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
            <textarea
              v-model.trim="newCategoryDescription"
              placeholder="Описание категории"
            ></textarea>
          </div>
        </template>

        <label>Название товара</label>
        <input type="text" v-model.trim="nameProduct" required />

        <label>Описание товара</label>
        <textarea v-model="description"></textarea>

        <label>Характеристики (JSON)</label>
        <textarea
          v-model="characteristic"
          placeholder='{"ram":"12 GB","storage":"256 GB"}'
          required
        />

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

        <div class="create-page__form-actions">
          <button class="create-page__button" type="submit">
            {{ editingProductId ? 'Сохранить изменения' : 'Добавить' }}
          </button>
          <button
            class="create-page__button create-page__button--secondary"
            type="button"
            @click="closeModal"
          >
            Закрыть
          </button>
        </div>
      </form>
    </dialog>

    <section class="create-page__products">
      <p v-if="productActionError" class="create-page__error" role="alert">
        {{ productActionError }}
      </p>
      <div v-for="item in products" :key="item.idProduct">
        <article class="create-product-card">
          <div class="create-product-card__image">
            <img
              v-if="item.photos?.length && item.photos[0].photoKey"
              :src="photoUrl(item.photos[0].photoKey)"
              :alt="item.nameProduct"
            />
            <i v-else class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
          </div>

          <div class="create-product-card__body">
            <h2 class="create-product-card__title">{{ item.nameProduct }}</h2>

            <p class="create-product-card__description">
              {{ item.description || 'Описание отсутствует' }}
            </p>

            <div class="create-product-card__meta">
              <p class="create-product-card__price">{{ item.price.toLocaleString('ru-RU') }} ₽</p>
              <p
                :class="{ 'create-product-card__stock--out': item.countProduct === 0 }"
                class="create-product-card__stock"
              >
                {{
                  item.countProduct > 0 ? `В наличии: ${item.countProduct} шт.` : 'Нет в наличии'
                }}
              </p>
            </div>

            <div class="create-product-card__actions">
              <button class="create-page__button" type="button" @click="openEditModal(item)">
                Редактировать
              </button>
              <button
                v-if="item.isActive"
                class="create-page__button create-page__button--secondary"
                type="button"
                @click="deleteProduct(item.idProduct)"
              >
                Скрыть из каталога
              </button>
              <button
                v-else
                class="create-page__button create-page__button--secondary"
                type="button"
                @click="restoreProduct(item.idProduct)"
              >
                Вернуть в каталог
              </button>
            </div>
          </div>
        </article>
      </div>
    </section>
  </main>
</template>

<style scoped>
.create-page {
  width: min(1200px, calc(100% - 32px));
  margin: 32px auto;
}

.create-page__title {
  margin-bottom: 20px;
}

.create-page__search {
  width: min(100%, 360px);
  margin-right: 12px;
  padding: 10px 12px;
  border: 1px solid #ccc;
  border-radius: 8px;
}

.create-page__button {
  padding: 10px 14px;
  border: 0;
  border-radius: 8px;
  background: black;
  color: #fff;
  cursor: pointer;
  max-width: 100%;
}

.back-page__button {
  padding: 10px 14px;
  border: 0;
  border-radius: 8px;
  background: #d7d7d7;
  color: black;
  cursor: pointer;
  width: 150px;
}

.add-page__button {
  padding: 10px 14px;
  border: 0;
  border-radius: 8px;
  background: black;
  color: #fff;
  cursor: pointer;
  width: 150px;
  margin-right: 20px;
}

.create-page__button:hover {
  background: #444;
}

.back-page__button:hover {
  background: #aaa;
  color: white;
}

.add-page__button:hover {
  background: #444;
}

.create-page__button--secondary {
  background: #e8e8e8;
  color: #222;
}

.create-page__button--secondary:hover {
  background: #d7d7d7;
}

.create-page__products {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 20px;
  margin-top: 24px;
}

.create-product-card {
  display: flex;
  height: 100%;
  min-height: 390px;
  flex-direction: column;
  padding: 14px;
  border: 1px solid #e7e7e7;
  border-radius: 16px;
  background: #fff;
  box-shadow: 0 8px 24px rgb(17 17 17 / 8%);
}

.create-product-card__image {
  display: flex;
  height: 190px;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  border: 1px solid #e5e7eb;
  border-radius: 12px;
  color: #aaa;
}

.create-product-card__image img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.create-product-card__body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 12px;
  margin-top: 14px;
}

.create-product-card__title,
.create-product-card__description,
.create-product-card__price,
.create-product-card__stock {
  margin: 0;
}

.create-product-card__title {
  font-size: 1.1rem;
}

.create-product-card__description {
  color: #666;
}

.create-product-card__meta {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  margin-top: auto;
}

.create-product-card__price {
  font-size: 1.3rem;
  font-weight: 700;
}

.create-product-card__stock {
  color: #1d7a4f;
  text-align: right;
}

.create-product-card__stock--out {
  color: #888;
}

.create-product-card__actions,
.create-page__form-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.create-page__error {
  grid-column: 1 / -1;
  color: #b42318;
}

.create-page__modal {
  box-sizing: border-box;
  max-height: 90vh;
  max-height: 90dvh;
  border-radius: 20px;
  border: none;
  padding: 25px;
  max-width: 500px;
  width: 90%;
  overflow-y: auto;
}

.create-page__modal form {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.create-page__modal input,
.create-page__modal select,
.create-page__modal textarea {
  padding: 8px;
}

.create-page__modal textarea {
  min-height: 70px;
}

.create-page__photo-preview {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.create-page__photo-preview img {
  width: 100px;
  height: 100px;
  object-fit: cover;
  border-radius: 8px;
}

@media (max-width: 600px) {
  .create-page {
    width: calc(100% - 24px);
    margin: 20px auto;
  }

  .create-page__search {
    display: block;
    margin: 0 0 12px;
  }

  .create-page__products {
    grid-template-columns: minmax(0, 1fr);
    gap: 16px;
  }

  .create-product-card__actions {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .create-product-card__actions .create-page__button {
    min-width: 0;
    width: 100%;
    padding: 10px;
    overflow-wrap: anywhere;
  }

  .create-page__modal {
    width: calc(100% - 24px);
    max-width: none;
    padding: 20px;
  }

  .create-page__form-actions {
    position: sticky;
    bottom: -20px;
    padding: 12px 0 0;
    background: #fff;
  }
}

@media (max-width: 380px) {
  .create-product-card__actions {
    grid-template-columns: minmax(0, 1fr);
  }

  .create-page__form-actions {
    flex-direction: column;
  }
}
</style>
