<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { mergeBasketForUser, setAuthenticated } from '@/stores/shop'

const router = useRouter()
const API_URL = '/api/auth/register'
const credentials = ref({
  email: '',
  password: '',
  firstName: '',
  lastName: '',
  surname: '',
  phone: '',
})

const error = ref('')
const loading = ref(false)

async function onSubmit() {
  error.value = ''
  loading.value = true

  try {
    const formData = new FormData()
    formData.append(
      'request',
      new Blob([JSON.stringify(credentials.value)], { type: 'application/json' }),
    )
    if (avatarFile.value) {
      formData.append('avatar', avatarFile.value)
    }

    const response = await fetch(API_URL, {
      method: 'POST',
      body: formData,
    })

    if (!response.ok) {
      const message = await response.text()
      throw new Error(message || `Ошибка регистрации: ${response.status}`)
    }

    const result = await response.json()
    if (!result.token) throw new Error('Сервер не вернул токен авторизации')

    window.localStorage.setItem('token', result.token)
    mergeBasketForUser(result.email)
    setAuthenticated(true)
    await router.push('/')
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Не удалось войти'
  } finally {
    loading.value = false
  }
}

const VANTA_THEMES = {
  light: {
    backgroundColor: 0xf4f4fa,
    color1: 0x7c3aed,
    color2: 0xd946ef,
    birdSize: 1,
    wingSpan: 18,
  },
  dark: {
    backgroundColor: 0x050505,
    color1: 0xa000ff,
    color2: 0xe000ff,
    birdSize: 0.9,
    wingSpan: 12,
  },
}

const themeQuery = window.matchMedia('(prefers-color-scheme: dark)')
let vantaEffect = null

function startVanta(isDark) {
  vantaEffect?.destroy()
  vantaEffect = null
  if (typeof window.VANTA === 'undefined') return

  vantaEffect = window.VANTA.BIRDS({
    el: '#your-element-selector',
    mouseControls: true,
    touchControls: true,
    gyroControls: false,
    minHeight: 200,
    minWidth: 200,
    scale: 1,
    scaleMobile: 1,
    colorMode: 'lerp',
    speedLimit: 2,
    separation: 100,
    alignment: 33,
    cohesion: 80,
    ...(isDark ? VANTA_THEMES.dark : VANTA_THEMES.light),
  })
}

const onThemeChange = (e) => startVanta(e.matches)

const fileInput = ref(null)
const avatarSrc = ref('')
const avatarFile = ref(null)
const avatarHint = ref('Фото профиля (необязательно)')
const draggedOver = ref(false)

const hasImage = computed(() => !!avatarSrc.value)

const MAX_SIZE = 5 * 1024 * 1024
const ALLOWED = ['image/png', 'image/jpeg', 'image/webp']
const HINT_DEFAULT = 'Фото профиля (необязательно)'

function setAvatar(file) {
  if (!file) return

  if (!ALLOWED.includes(file.type)) {
    alert('Допустимые форматы: PNG, JPG, WEBP')
    if (fileInput.value) fileInput.value.value = ''
    return
  }
  if (file.size > MAX_SIZE) {
    alert('Максимальный размер файла — 5 МБ')
    if (fileInput.value) fileInput.value.value = ''
    return
  }

  avatarFile.value = file
  avatarHint.value = file.name

  const reader = new FileReader()
  reader.onload = (e) => {
    avatarSrc.value = e.target.result
  }
  reader.readAsDataURL(file)
}

function clearAvatar() {
  if (fileInput.value) fileInput.value.value = ''
  avatarSrc.value = ''
  avatarFile.value = null
  avatarHint.value = HINT_DEFAULT
}

function onFileChange() {
  setAvatar(fileInput.value?.files?.[0])
}

function onDragOver(e) {
  e.preventDefault()
  e.stopPropagation()
  draggedOver.value = true
}

function onDragLeave(e) {
  e.preventDefault()
  draggedOver.value = false
}

function onDrop(e) {
  e.preventDefault()
  e.stopPropagation()
  draggedOver.value = false

  const file = e.dataTransfer?.files?.[0]
  if (!file) return

  if (fileInput.value) {
    try {
      fileInput.value.files = e.dataTransfer.files
    } catch {
      console.error()
    }
  }
  setAvatar(file)
}

const phone = ref('')

function formatPhone(digits) {
  let d = digits
  if (d[0] === '8') d = '7' + d.slice(1)
  if (d[0] !== '7') d = '7' + d
  d = d.slice(0, 11)

  let res = '+7'
  if (d.length > 1) res += ' (' + d.slice(1, 4)
  if (d.length >= 4) res += ')'
  if (d.length >= 5) res += ' ' + d.slice(4, 7)
  if (d.length >= 8) res += '-' + d.slice(7, 9)
  if (d.length >= 10) res += '-' + d.slice(9, 11)
  return res
}

function onPhoneInput(e) {
  const digits = e.target.value.replace(/\D/g, '')
  if (!digits) {
    phone.value = ''
    credentials.value.phone = ''
    return
  }
  phone.value = formatPhone(digits)
  credentials.value.phone = phone.value
}

function onPhoneFocus() {
  if (!phone.value) phone.value = '+7 '
}

function onPhoneBlur() {
  if (phone.value.replace(/\D/g, '').length <= 1) phone.value = ''
}

const showPassword = ref(false)

onMounted(() => {
  startVanta(themeQuery.matches)
  if (themeQuery.addEventListener) {
    themeQuery.addEventListener('change', onThemeChange)
  } else {
    themeQuery.addListener(onThemeChange)
  }
})

onUnmounted(() => {
  themeQuery.removeEventListener?.('change', onThemeChange)
  themeQuery.removeListener?.(onThemeChange)
  vantaEffect?.destroy()
  vantaEffect = null
})
</script>

<template>
  <div id="your-element-selector"></div>

  <div class="auth-page">
    <div class="login-wrapper">
      <div class="login-card">
        <div class="logo">MoDel<span>.</span></div>
        <div class="subtitle">Создайте аккаунт.</div>

        <form @submit.prevent="onSubmit">
          <div class="avatar-field">
            <label
              class="avatar-box"
              :class="{ 'has-image': hasImage, dragover: draggedOver }"
              for="avatar-input"
              title="Загрузить фото"
              @dragover="onDragOver"
              @dragleave="onDragLeave"
              @drop="onDrop"
            >
              <img v-if="hasImage" :src="avatarSrc" alt="Предпросмотр аватара" />
              <span class="avatar-placeholder">
                <svg
                  width="26"
                  height="26"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.6"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path
                    d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"
                  />
                  <circle cx="12" cy="13" r="4" />
                </svg>
                Загрузить
              </span>
            </label>

            <input
              id="avatar-input"
              ref="fileInput"
              name="avatar"
              type="file"
              accept="image/png,image/jpeg,image/webp"
              hidden
              @change="onFileChange"
            />

            <div class="avatar-actions">
              <span class="avatar-hint">{{ avatarHint }}</span>
              <button v-if="hasImage" type="button" class="avatar-remove" @click="clearAvatar">
                Удалить
              </button>
            </div>
          </div>

          <div class="name-grid">
            <div class="input-group">
              <label for="lastname">Фамилия</label>
              <input
                id="lastname"
                v-model="credentials.surname"
                type="text"
                placeholder="Иванов"
                autocomplete="family-name"
                required
              />
            </div>
            <div class="input-group">
              <label for="firstname">Имя</label>
              <input
                id="firstname"
                v-model="credentials.firstName"
                type="text"
                placeholder="Иван"
                autocomplete="given-name"
                required
              />
            </div>
            <div class="input-group input-group--full">
              <label for="middlename">Отчество</label>
              <input
                id="middlename"
                v-model="credentials.lastName"
                type="text"
                placeholder="Иванович"
                autocomplete="additional-name"
              />
            </div>
          </div>

          <div class="input-group">
            <label for="email">Почта</label>
            <input
              id="email"
              v-model="credentials.email"
              type="email"
              placeholder="example@email.com"
              autocomplete="email"
              required
            />
          </div>

          <div class="input-group">
            <label for="phone">Номер телефона</label>
            <input
              id="phone"
              :value="phone"
              type="tel"
              inputmode="tel"
              placeholder="+7 (___) ___-__-__"
              autocomplete="tel"
              pattern="\+7 \(\d{3}\) \d{3}-\d{2}-\d{2}"
              title="+7 (999) 123-45-67"
              required
              @input="onPhoneInput"
              @focus="onPhoneFocus"
              @blur="onPhoneBlur"
            />
          </div>

          <div class="input-group">
            <label for="password">Пароль</label>
            <div class="password-wrap">
              <input
                id="password"
                v-model="credentials.password"
                :type="showPassword ? 'text' : 'password'"
                placeholder="Минимум 8 символов"
                autocomplete="new-password"
                minlength="8"
                required
              />

              <button
                type="button"
                class="toggle-pass"
                :class="{ 'is-visible': showPassword }"
                :aria-label="showPassword ? 'Скрыть пароль' : 'Показать пароль'"
                :title="showPassword ? 'Скрыть пароль' : 'Показать пароль'"
                :aria-pressed="showPassword"
                @click="showPassword = !showPassword"
              >
                <svg
                  class="icon-eye"
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8S1 12 1 12z" />
                  <circle cx="12" cy="12" r="3" />
                </svg>
                <svg
                  class="icon-eye-off"
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path
                    d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"
                  />
                  <line x1="1" y1="1" x2="23" y2="23" />
                </svg>
              </button>
            </div>
          </div>

          <p v-if="error" class="error-message" role="alert">{{ error }}</p>

          <button type="submit" class="login-btn" :disabled="loading">
            {{ loading ? 'Регистрируем…' : 'Зарегистрироваться' }}
          </button>
        </form>

        <div class="register">
          Уже есть аккаунт? <router-link to="/auth/login">Войти</router-link>
        </div>
        <div class="back">Вернуться <router-link to="/">Назад</router-link></div>
      </div>
    </div>
  </div>
</template>

<style scoped src="../css/auth.css"></style>
