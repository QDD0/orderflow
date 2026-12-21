<script setup>
const titleLetters = [...'СКОРО...']
const particleLetters = [...'unt sabcdefgh']
const particles = Array.from({ length: 120 }, (_, index) => {
  const isDot = Math.random() >= 0.5
  const size = 1 + Math.random() * 3

  return {
    id: index,
    isDot,
    text: isDot ? '' : particleLetters[Math.floor(Math.random() * particleLetters.length)],
    style: {
      left: `${Math.random() * 100}%`,
      animationDuration: `${6 + Math.random() * 10}s`,
      animationDelay: `${Math.random() * 10}s`,
      opacity: 0.2 + Math.random() * 0.6,
      ...(isDot
        ? {
            width: `${size}px`,
            height: `${size}px`,
            filter: Math.random() < 0.3 ? `blur(${Math.random() * 2}px)` : undefined,
          }
        : { fontSize: `${10 + Math.random() * 8}px` }),
    },
  }
})
</script>

<template>
  <main class="soon-page">
    <div class="txt-content">
      <router-link to="/">
        <h1 id="title">
          <span v-for="(letter, index) in titleLetters" :key="index" :style="{ '--i': index }">
            {{ letter }}
          </span>
        </h1>
      </router-link>
    </div>

    <div class="particles-container" id="container">
      <div
        v-for="particle in particles"
        :key="particle.id"
        class="particle"
        :class="{ dot: particle.isDot }"
        :style="particle.style"
      >
        {{ particle.text }}
      </div>
    </div>
  </main>
</template>

<style scoped>
.soon-page,
.soon-page * {
  box-sizing: border-box;
}

.soon-page {
  position: fixed;
  inset: 0;
  width: 100%;
  min-height: 100vh;
  overflow: hidden;
  color-scheme: dark;
  --bg: #050505;
  --text: #ffffff;
  --particle: rgba(255, 255, 255, 0.7);
  --glow: rgba(255, 255, 255, 0.5);
  --particle-dot: #ffffff;
  background: var(--bg);
  font-family: monospace, sans-serif;
  transition: background 0.6s ease;
}

@media (prefers-color-scheme: light) {
  .soon-page {
    color-scheme: light;
    --bg: #f8f8f8;
    --text: #111111;
    --particle: rgba(0, 0, 0, 0.65);
    --glow: rgba(0, 0, 0, 0.25);
    --particle-dot: #111111;
  }
}

.txt-content {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2;
}

.txt-content a {
  text-decoration: none;
  color: var(--text);
  cursor: pointer;
  pointer-events: auto;
}

.txt-content h1 {
  display: flex;
  gap: 3px;
  margin: 0;
  font-size: clamp(35px, 7vw, 75px);
  font-weight: 700;
  letter-spacing: 8px;
  cursor: pointer;
  transition: transform 0.4s ease;
}

.txt-content h1 span {
  display: inline-block;
  opacity: 0;
  transform: translateY(35px) scale(0.7);
  filter: blur(10px);
  animation: letterAppear 0.8s cubic-bezier(0.2, 0.8, 0.2, 1) forwards;
  animation-delay: calc(var(--i) * 0.12s);
}

@keyframes letterAppear {
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
    filter: blur(0);
  }
}

.txt-content h1 span {
  animation:
    letterAppear 0.8s cubic-bezier(0.2, 0.8, 0.2, 1) forwards,
    textGlow 3s ease-in-out infinite;
  animation-delay: calc(var(--i) * 0.12s), calc(1.5s + var(--i) * 0.12s);
}

@keyframes textGlow {
  0%,
  100% {
    text-shadow: 0 0 0 transparent;
  }
  50% {
    text-shadow: 0 0 18px var(--glow);
  }
}

.txt-content h1:hover {
  transform: scale(1.08);
}

.particles-container {
  position: relative;
  width: 100%;
  height: 100%;
}

.particle {
  position: absolute;
  bottom: -10%;
  color: var(--particle);
  font-size: 14px;
  pointer-events: none;
  animation: floatUp linear infinite;
  text-shadow: 0 0 5px var(--glow);
}

.particle.dot {
  width: 4px;
  height: 4px;
  background-color: var(--particle-dot);
  border-radius: 50%;
  box-shadow: 0 0 8px 2px var(--glow);
}

@keyframes floatUp {
  0% {
    transform: translateY(0) translateX(0);
    opacity: 0;
  }

  10% {
    opacity: 1;
  }

  90% {
    opacity: 1;
  }

  100% {
    transform: translateY(-110vh) translateX(20px);
    opacity: 0;
  }
}

@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }

  .txt-content h1 span {
    opacity: 1;
    transform: none;
    filter: none;
  }
}
</style>
