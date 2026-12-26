<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { setAuthenticated, switchToGuestBasket } from '@/stores/shop'

const router = useRouter()
const profile = ref(null)
const loading = ref(true)
const error = ref('')
const saving = ref(false)
const saveError = ref('')
const saveSuccess = ref('')
const editing = ref(false)
const editForm = ref({ firstName: '', lastName: '', surname: '', phone: '' })
const avatarLoadFailed = ref(false)

const fullName = computed(() => {
  if (!profile.value) return 'Загрузка...'
  return (
    [profile.value.surname, profile.value.firstName, profile.value.lastName]
      .filter(Boolean)
      .join(' ') || 'Пользователь'
  )
})

const avatarUrl = computed(() => {
  const key = profile.value?.avatarKey
  if (key) return `/api/files/view?key=${encodeURIComponent(key)}`
  return profile.value?.avatarUrl || ''
})

async function loadProfile() {
  const token = window.localStorage.getItem('token')
  if (!token) {
    setAuthenticated(false)
    await router.replace('/auth/login')
    return
  }

  try {
    const response = await fetch('/api/profile', {
      headers: { Authorization: `Bearer ${token}` },
    })

    if (response.status === 401) {
      window.localStorage.removeItem('token')
      setAuthenticated(false)
      switchToGuestBasket()
      await router.replace('/auth/login')
      return
    }
    if (!response.ok) throw new Error('Не удалось загрузить профиль')

    profile.value = await response.json()
    avatarLoadFailed.value = false
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Не удалось загрузить профиль'
  } finally {
    loading.value = false
  }
}

function startEditing() {
  editForm.value = {
    firstName: profile.value?.firstName || '',
    lastName: profile.value?.lastName || '',
    surname: profile.value?.surname || '',
    phone: profile.value?.phone || '',
  }
  saveError.value = ''
  saveSuccess.value = ''
  editing.value = true
}

function cancelEditing() {
  editing.value = false
  saveError.value = ''
}

async function saveProfile() {
  saveError.value = ''
  saveSuccess.value = ''
  saving.value = true

  try {
    const token = window.localStorage.getItem('token')
    const response = await fetch('/api/profile', {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer ' + token,
      },
      body: JSON.stringify(editForm.value),
    })

    if (response.status === 401) {
      window.localStorage.removeItem('token')
      setAuthenticated(false)
      switchToGuestBasket()
      await router.replace('/auth/login')
      return
    }
    if (response.status === 409) throw new Error('Этот номер телефона уже используется')
    if (response.status === 400) throw new Error('Проверьте правильность заполнения полей')
    if (!response.ok) throw new Error('Не удалось сохранить изменения')

    profile.value = await response.json()
    avatarLoadFailed.value = false
    editing.value = false
    saveSuccess.value = 'Изменения профиля сохранены'
  } catch (err) {
    saveError.value = err instanceof Error ? err.message : 'Не удалось сохранить изменения'
  } finally {
    saving.value = false
  }
}

function logout() {
  window.localStorage.removeItem('token')
  switchToGuestBasket()
  setAuthenticated(false)
  router.push('/auth/login')
}

onMounted(loadProfile)
</script>

<template>
  <main class="profile-page">
    <section class="main-window">
      <header class="profile">
        <h1>Аккаунт</h1>
        <img
          v-if="avatarUrl && !avatarLoadFailed"
          :src="avatarUrl"
          alt="Аватар пользователя"
          class="avatar"
          @error="avatarLoadFailed = true"
        />
        <div v-else class="avatar avatar-placeholder" aria-label="Аватар отсутствует">
          <i class="fa-solid fa-user" aria-hidden="true"></i>
        </div>
        <p class="info">{{ fullName }}</p>
        <p class="info">{{ loading ? 'Загрузка...' : profile?.email || error }}</p>
        <p v-if="profile" class="info">{{ profile.phone || 'Телефон не указан' }}</p>
        <button v-if="profile && !editing" class="btn-edit" type="button" @click="startEditing">
          Редактировать
        </button>
      </header>

      <form v-if="editing" class="profile-edit-form" @submit.prevent="saveProfile">
        <label>
          Имя
          <input v-model.trim="editForm.firstName" type="text" maxlength="50" required />
        </label>
        <label>
          Фамилия
          <input v-model.trim="editForm.lastName" type="text" maxlength="50" required />
        </label>
        <label>
          Отчество
          <input v-model.trim="editForm.surname" type="text" maxlength="60" />
        </label>
        <label>
          Телефон
          <input v-model.trim="editForm.phone" type="tel" maxlength="20" />
        </label>
        <p v-if="saveError" class="profile-form-message profile-form-message--error" role="alert">
          {{ saveError }}
        </p>
        <div class="profile-edit-actions">
          <button class="btn-edit" type="submit" :disabled="saving">
            {{ saving ? 'Сохранение...' : 'Сохранить' }}
          </button>
          <button class="btn-cancel" type="button" :disabled="saving" @click="cancelEditing">
            Отмена
          </button>
        </div>
      </form>
      <p
        v-else-if="saveSuccess"
        class="profile-form-message profile-form-message--success"
        role="status"
      >
        {{ saveSuccess }}
      </p>

      <nav class="menu-group" aria-label="Покупки">
        <router-link to="/history">
          <i class="fa-solid fa-clock-rotate-left" aria-hidden="true"></i>
          История покупок
        </router-link>
        <router-link to="/basket">
          <i class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
          Корзина
        </router-link>
      </nav>

      <nav v-if="profile?.role === 'ROLE_ADMIN'" class="menu-group" aria-label="Управление">
        <router-link to="/personal">
          <i class="fa-solid fa-users-gear" aria-hidden="true"></i>
          Управление персоналом
        </router-link>
        <router-link to="/create">
          <i class="fa-solid fa-cubes" aria-hidden="true"></i>
          Управление товарами
        </router-link>
      </nav>

      <router-link to="/catalog" class="go-back">Назад</router-link>
      <button type="button" class="go-back" @click="logout">Выйти</button>
      <button class="btn-delete">Удалить</button>
    </section>
  </main>
</template>

<style scoped src="../css/profile.css"></style>
