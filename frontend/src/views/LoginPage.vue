<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import router from '@/router/index.js'
import { mergeBasketForUser, setAuthenticated } from '@/stores/shop'

const API_URL = '/api/auth/login'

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
const credentials = ref({ email: '', password: '' })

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

const error = ref('')
const loading = ref(false)

const showPassword = ref(false)

function startGoogleLogin() {
  window.location.assign('/api/oauth2/authorization/google')
}

async function onSubmit() {
  error.value = ''
  loading.value = true

  try {
    const response = await fetch(API_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(credentials.value),
    })

    if (!response.ok) {
      throw new Error(
        response.status === 401
          ? 'Неверная почта или пароль'
          : `Не удалось войти (HTTP ${response.status})`,
      )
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

onMounted(() => {
  if (new URLSearchParams(window.location.search).has('googleError')) {
    error.value = 'Не удалось войти через Google. Попробуйте ещё раз.'
  }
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
        <div class="subtitle">С возвращением.</div>

        <form @submit.prevent="onSubmit">
          <div class="input-group">
            <label for="email">Почта</label>
            <input
              id="email"
              type="email"
              placeholder="example@email.com"
              autocomplete="email"
              required
              v-model="credentials.email"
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
                autocomplete="current-password"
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

          <a href="#" class="forgot">Забыли пароль?</a>
          <p v-if="error" class="error-message" role="alert">{{ error }}</p>
          <button type="submit" class="login-btn" :disabled="loading">
            {{ loading ? 'Входим…' : 'Войти' }}
          </button>
        </form>

        <div class="divider"><span>или</span></div>

        <button type="button" class="google-btn" @click="startGoogleLogin">
          <svg class="google-icon" viewBox="0 0 48 48" aria-hidden="true">
            <path
              fill="#FFC107"
              d="M43.611 20.083H42V20H24v8h11.303c-1.649 4.657-6.08 8-11.303 8-6.627 0-12-5.373-12-12s5.373-12 12-12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 12.955 4 4 12.955 4 24s8.955 20 20 20 20-8.955 20-20c0-1.341-.138-2.65-.389-3.917z"
            />
            <path
              fill="#FF3D00"
              d="M6.306 14.691l6.571 4.819C14.655 15.108 18.961 12 24 12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 16.318 4 9.656 8.337 6.306 14.691z"
            />
            <path
              fill="#4CAF50"
              d="M24 44c5.166 0 9.86-1.977 13.409-5.192l-6.19-5.238A11.91 11.91 0 0 1 24 36c-5.202 0-9.619-3.317-11.283-7.946l-6.522 5.025C9.505 39.556 16.227 44 24 44z"
            />
            <path
              fill="#1976D2"
              d="M43.611 20.083H42V20H24v8h11.303a12.04 12.04 0 0 1-4.087 5.571l.003-.002 6.19 5.238C36.971 39.205 44 34 44 24c0-1.341-.138-2.65-.389-3.917z"
            />
          </svg>
          <span>Продолжить с Google</span>
        </button>

        <div class="register">
          Нет аккаунта? <router-link to="/auth/register">Создать аккаунт</router-link>
        </div>
        <div class="back">Вернуться <router-link to="/">Назад</router-link></div>
      </div>
    </div>
  </div>
</template>

<style scoped src="../css/auth.css"></style>
