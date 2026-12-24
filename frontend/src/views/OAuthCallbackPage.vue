<script setup>
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { mergeBasketForUser, setAuthenticated } from '@/stores/shop'

const router = useRouter()

onMounted(async () => {
  const hash = new URLSearchParams(window.location.hash.slice(1))
  const token = hash.get('token')
  window.history.replaceState(null, '', window.location.pathname)

  if (!token) {
    await router.replace({ path: '/auth/login', query: { googleError: '1' } })
    return
  }

  try {
    const response = await fetch('/api/profile', {
      headers: { Authorization: `Bearer ${token}` },
    })
    if (!response.ok) throw new Error('Не удалось подтвердить вход через Google')

    const profile = await response.json()
    window.localStorage.setItem('token', token)
    mergeBasketForUser(profile.email)
    setAuthenticated(true)
    await router.replace('/')
  } catch {
    window.localStorage.removeItem('token')
    setAuthenticated(false)
    await router.replace({ path: '/auth/login', query: { googleError: '1' } })
  }
})
</script>

<template>
  <main class="auth-page">
    <p role="status">Завершаем вход через Google…</p>
  </main>
</template>
