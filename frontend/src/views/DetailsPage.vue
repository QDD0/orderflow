<script setup>
import { onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'

const API_URL = 'http://localhost:8080'

const product = ref(null)
const route = useRoute()

function photoUrl(fileKey) {
  return `${API_URL}/files/view?key=${encodeURIComponent(fileKey)}`
}

async function loadProduct() {
  try {
    const id = route.params.id
    const response = await fetch(`${API_URL}/catalog/product/${id}`)

    if (!response.ok) {
      throw new Error(response.status)
    }

    product.value = await response.json()
  } catch (err) {
    console.error(err)
  }
}

onMounted(loadProduct)
</script>

<template>
  <div v-if="product">
    <div class="product-gallery">
      <template v-for="photo in product.photos" :key="photo.idPhoto">
        <img
          v-if="photo.photoKey"
          :src="photoUrl(photo.photoKey)"
          :alt="product.nameProduct"
          class="product-photo"
        />
      </template>
    </div>
    <h1>{{ product.nameProduct }}</h1>

    <p>{{ product.description }}</p>
    <p>Цена: {{ product.price }}</p>
    <p>Характеристики: {{ product.characteristic }}</p>
    <p>Артикул: {{ product.sku }}</p>
    <p>Количество: {{ product.countProduct }}</p>
    <p>В резерве: {{ product.countReserved }}</p>
  </div>

  <p v-else>Загрузка товара...</p>
</template>

<style scoped></style>
