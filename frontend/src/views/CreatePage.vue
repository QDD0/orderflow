<script setup>
import {ref, onMounted} from "vue";

const URL = "http://localhost:8080/create";
const items = ref([]);
const modal = ref(null);

async function loadProducts() {
  try {
    const response = await fetch(URL);
    if (!response.ok) throw new Error(response.status);
    items.value = await response.json();
  } catch (err) {
    console.error(err);
  }
}

function openModal() {
  modal.value?.showModal();
}

onMounted(loadProducts);
</script>

<template>
  <h1>Управление</h1>
  <input type="search"><br><br>

  <button @click="openModal">добавить</button>

  <dialog ref="modal" class="modal-window">
    <form action="" method="post">
      <h3>Создание товара</h3>
      <input type="file" multiple><br>
      <input type="text" placeholder="Название бренда"><br>
      <input type="text" placeholder="Название категории"><br>
      <input type="text" placeholder="Описание категории"><br>
      <input type="text" placeholder="Название товара"><br>
      <input type="text" placeholder="Описание товара"><br>
      <input type="text" placeholder="Характеристики"><br>
      <input type="text" placeholder="Артикул товара"><br>
      <input type="number" placeholder="Цена"><br>
      <input type="number" placeholder="Количество товаров"><br>
      <input type="number" placeholder="Количество в резерве"><br>
      <button type="submit" placeholder="">Добавить</button>
      <br>
      <form method="dialog">
        <button>Закрыть</button>
      </form>
    </form>
  </dialog>

  <ul>
    <li v-for="item in items" :key="item.idProduct">{{ item.nameProduct }}</li>
  </ul>
</template>

<style scoped>
.modal-window {
  border-radius: 20px;
  border: none;
}
</style>
