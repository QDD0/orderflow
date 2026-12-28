<script setup>
import { computed, onMounted, ref } from 'vue'

const API_URL = '/api'

const clients = ref([])
const loading = ref(true)
const error = ref('')
const actionError = ref('')
const updatingClientId = ref(null)
const searchQuery = ref('')

const filteredClients = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return clients.value

  return clients.value.filter((person) =>
    [person.firstName, person.lastName, person.surname, person.phone, person.email, person.role]
      .filter(Boolean)
      .some((value) => String(value).toLowerCase().includes(query)),
  )
})

function fullName(person) {
  return [person.surname, person.firstName, person.lastName].filter(Boolean).join(' ') || 'Без имени'
}

function roleName(role) {
  return role === 'ROLE_ADMIN' ? 'Администратор' : 'Пользователь'
}

async function apiFetch(url, options = {}) {
  const token = window.localStorage.getItem('token')
  return fetch(url, {
    ...options,
    headers: {
      ...options.headers,
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
  })
}

async function loadClients() {
  loading.value = true
  error.value = ''
  try {
    const response = await apiFetch(`${API_URL}/personal`)
    if (!response.ok) throw new Error(`Ошибка: ${response.status}`)
    clients.value = await response.json()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Не удалось загрузить пользователей'
  } finally {
    loading.value = false
  }
}

async function setEnabled(person, enabled) {
  actionError.value = ''
  updatingClientId.value = person.idClient
  try {
    const response = await apiFetch(
      `${API_URL}/personal/${person.idClient}/enabled?enabled=${enabled}`,
      { method: 'PATCH' },
    )
    if (!response.ok) throw new Error(`Ошибка: ${response.status}`)

    const updated = await response.json()
    const index = clients.value.findIndex((item) => item.idClient === person.idClient)
    if (index !== -1) clients.value[index] = updated
  } catch (err) {
    actionError.value =
      err instanceof Error ? `Не удалось изменить статус: ${err.message}` : 'Не удалось изменить статус'
  } finally {
    updatingClientId.value = null
  }
}

async function setRole(person, role) {
  actionError.value = ''
  updatingClientId.value = person.idClient
  try {
    const response = await apiFetch(
      `${API_URL}/personal/${person.idClient}/role?role=${encodeURIComponent(role)}`,
      { method: 'PATCH' },
    )
    if (!response.ok) throw new Error(`Ошибка: ${response.status}`)

    const updated = await response.json()
    const index = clients.value.findIndex((item) => item.idClient === person.idClient)
    if (index !== -1) clients.value[index] = updated
  } catch (err) {
    actionError.value =
      err instanceof Error
        ? `Не удалось изменить права: ${err.message}`
        : 'Не удалось изменить права'
  } finally {
    updatingClientId.value = null
  }
}

onMounted(loadClients)
</script>

<template>
  <main class="personal-page">
    <header class="personal-page__header">
      <h1>Управление персоналом</h1>
      <router-link to="/profile" class="personal-page__back">Назад</router-link>
    </header>

    <div class="personal-page__search">
      <i class="fa-brands fa-sistrix" aria-hidden="true"></i>
      <input v-model="searchQuery" type="search" placeholder="Поиск по имени, телефону или email" />
    </div>

    <p v-if="loading" class="personal-page__message">Загрузка пользователей...</p>
    <p v-else-if="error" class="personal-page__message personal-page__message--error">{{ error }}</p>
    <p v-else-if="actionError" class="personal-page__message personal-page__message--error">
      {{ actionError }}
    </p>

    <section v-if="!loading && !error" class="personal-page__list">
      <p v-if="filteredClients.length === 0" class="personal-page__message">
        Пользователи не найдены.
      </p>

      <article v-for="person in filteredClients" :key="person.idClient" class="person-card">
        <div class="person-card__avatar">
          <i class="fa-solid fa-user" aria-hidden="true"></i>
        </div>

        <div class="person-card__info">
          <h2>{{ fullName(person) }}</h2>
          <p>{{ person.email || 'Email не указан' }}</p>
          <p>{{ person.phone || 'Телефон не указан' }}</p>
          <div class="person-card__meta">
            <span>{{ roleName(person.role) }}</span>
            <span :class="person.enabled ? 'status status--active' : 'status status--blocked'">
              {{ person.enabled ? 'Активен' : 'Заблокирован' }}
            </span>
          </div>
        </div>

        <div class="person-card__actions">
          <button
            type="button"
            class="person-card__action person-card__action--role"
            :disabled="updatingClientId === person.idClient"
            @click="setRole(person, person.role === 'ROLE_ADMIN' ? 'ROLE_USER' : 'ROLE_ADMIN')"
          >
            {{
              updatingClientId === person.idClient
                ? 'Сохраняем...'
                : person.role === 'ROLE_ADMIN'
                  ? 'Снять права администратора'
                  : 'Назначить администратором'
            }}
          </button>
          <button
            v-if="person.enabled"
            type="button"
            class="person-card__action person-card__action--block"
            :disabled="updatingClientId === person.idClient"
            @click="setEnabled(person, false)"
          >
            Заблокировать
          </button>
          <button
            v-else
            type="button"
            class="person-card__action"
            :disabled="updatingClientId === person.idClient"
            @click="setEnabled(person, true)"
          >
            Разблокировать
          </button>
        </div>
      </article>
    </section>
  </main>
</template>

<style scoped src="../css/personal.css"></style>
