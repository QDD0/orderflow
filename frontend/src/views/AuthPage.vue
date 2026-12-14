<script setup>
import { onMounted, onUnmounted } from 'vue'

const API_URL = import.meta.env.VITE_AUTH_URL ?? 'http://localhost:8080/auth'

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

async function loadPage() {
  try {
    const response = await fetch(API_URL)
    if (!response.ok) throw new Error(`HTTP ${response.status} ${response.statusText}`)
    console.log(await response.json())
  } catch (err) {
    console.error(err)
  }
}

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

function onSubmit() {
  alert('Login form submitted!')
}

onMounted(() => {
  loadPage()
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
            />
          </div>
          <div class="input-group">
            <label for="password">Пароль</label>
            <input
              id="password"
              type="password"
              placeholder="Enter your password"
              autocomplete="current-password"
              required
            />
          </div>
          <a href="#" class="forgot">Забыли пароль?</a>
          <button type="submit" class="login-btn">Войти</button>
        </form>

        <div class="register">Нет аккаунта? <a href="#">Создать аккаунт</a></div>
        <div class="back">Вернуться <router-link to="/">Назад</router-link></div>
      </div>
    </div>
  </div>
</template>

<style scoped src="../css/auth.css"></style>
