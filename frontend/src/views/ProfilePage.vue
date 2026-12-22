<script setup></script>

<template>
  <main class="profile-page">
    <section class="main-window">
      <header class="profile">
        <h1>Аккаунт</h1>
        <img
          src="https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRBfP45M1iHnWF9lzdranxUiSDodPZvb2B7Smh8LoynGQ&s=10"
          alt="Аватар пользователя"
          class="avatar"
        />
        <p class="info">Your name</p>
        <p class="info">your email</p>
        <button class="btn-edit">Редактировать</button>
      </header>

      <nav class="menu-group" aria-label="Покупки">
        <a href="">
          <i class="fa-solid fa-clock-rotate-left" aria-hidden="true"></i>
          История покупок
        </a>
        <router-link to="/basket">
          <i class="fa-solid fa-bag-shopping" aria-hidden="true"></i>
          Корзина
        </router-link>
      </nav>

      <nav class="menu-group" aria-label="Управление">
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
      <router-link to="/" class="go-back">Выйти</router-link>
      <button class="btn-delete">Удалить</button>
    </section>
  </main>
</template>

<style scoped>
* {
  box-sizing: border-box;
}

.profile-page {
  display: grid;
  place-items: center;
  min-height: 100vh;
  padding: 40px 24px;
}

.main-window {
  --bg-color: #ffffff;
  --text-color: #1e293b;
  --surface-color: rgba(255, 255, 255, 0.94);
  --menu-color: rgba(241, 245, 249, 0.75);
  --button-color: #171717;
  --button-text-color: #ffffff;
  color: var(--text-color);
  font-family: Arial, sans-serif;
  position: relative;
  z-index: 1;
  width: min(100%, 500px);
  padding: 32px;
  border: 1px solid rgba(0, 0, 0, 0.04);
  border-radius: 24px;
  background: var(--surface-color);
  box-shadow:
    0 24px 52px rgba(0, 0, 0, 0.06),
    0 4px 12px rgba(0, 0, 0, 0.025);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
}

.profile {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
  margin-bottom: 28px;
  text-align: center;
}

.profile h1 {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  letter-spacing: -0.5px;
}

.avatar {
  width: 100px;
  height: 100px;
  border-radius: 50%;
  object-fit: cover;
  border: 3px solid #f1f1f1;
  box-shadow: 0 4px 14px rgba(0, 0, 0, 0.08);
  transition:
    transform 0.3s ease,
    box-shadow 0.3s ease;
}

.avatar:hover {
  transform: scale(1.05);
  box-shadow: 0 6px 22px rgba(0, 0, 0, 0.12);
}

.info {
  margin: 0;
  font-size: 1rem;
  line-height: 1.4;
  font-weight: 500;
  color: rgba(30, 41, 59, 0.82);
}

.btn-edit {
  padding: 10px 18px;
  border: none;
  border-radius: 10px;
  color: var(--button-text-color);
  background: var(--button-color);
  font: inherit;
  font-weight: 500;
  cursor: pointer;
  transition:
    background-color 0.25s ease,
    transform 0.25s ease,
    box-shadow 0.25s ease;
}

.btn-edit:hover {
  background: #404040;
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(0, 0, 0, 0.15);
}

.btn-edit:active {
  transform: scale(0.97);
}

.btn-edit:focus-visible {
  outline: 3px solid rgba(0, 0, 0, 0.25);
  outline-offset: 3px;
}

.menu-group {
  display: flex;
  flex-direction: column;
  gap: 4px;
  padding: 8px;
  border-radius: 15px;
  background: var(--menu-color);
}

.menu-group + .menu-group {
  margin-top: 16px;
}

.menu-group a {
  display: flex;
  align-items: center;
  gap: 12px;

  min-height: 44px;
  padding: 10px 12px;

  border-radius: 10px;
  color: var(--text-color);
  text-decoration: none;
  transition:
    background-color 0.25s ease,
    transform 0.25s ease;
}

.menu-group a i {
  width: 18px;
  text-align: center;
  color: #64748b;
  transition:
    color 0.25s ease,
    transform 0.25s ease;
}

.menu-group a:hover,
.menu-group a:focus-visible {
  background: rgba(0, 0, 0, 0.06);
  transform: translateX(3px);
}

.menu-group a:hover i {
  color: #171717;
  transform: scale(1.1);
}

.go-back {
  display: flex;
  justify-content: center;
  align-items: center;
  width: 100%;
  min-height: 44px;
  margin: 20px 0 0;
  padding: 10px 16px;
  border: 1px solid rgba(100, 116, 139, 0.25);
  border-radius: 10px;
  color: var(--text-color);
  text-decoration: none;
  transition:
    color 0.25s ease,
    background-color 0.25s ease,
    border-color 0.25s ease,
    box-shadow 0.25s ease,
    transform 0.25s ease;
}

.go-back + .go-back {
  margin-top: 8px;
  border-color: transparent;
  color: var(--button-text-color);
  background: var(--button-color);
}

.go-back:hover {
  border-color: #171717;
  background-color: rgba(0, 0, 0, 0.04);
  transform: translateY(-2px);
}

.go-back + .go-back:hover {
  border-color: transparent;
  background-color: #404040;
}

.btn-delete {
  display: block;
  width: 100%;
  min-height: 44px;
  margin-top: 8px;
  padding: 10px 16px;
  border: 1px solid #dc2626;
  border-radius: 10px;
  color: #ffffff;
  background: #dc2626;
  font: inherit;
  cursor: pointer;
  transition:
    background-color 0.25s ease,
    border-color 0.25s ease,
    box-shadow 0.25s ease,
    transform 0.25s ease;
}

.btn-delete:hover {
  border-color: #b91c1c;
  background-color: #b91c1c;
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(220, 38, 38, 0.15);
}

.btn-delete:active {
  transform: scale(0.98);
}

.go-back:focus-visible,
.btn-delete:focus-visible {
  outline: 3px solid #171717;
  outline-offset: 3px;
}

@media (max-width: 600px) {
  .profile-page {
    padding: 24px 16px;
  }

  .main-window {
    padding: 24px;
    border-radius: 20px;
  }

  .profile h1 {
    font-size: 22px;
  }

  .avatar {
    width: 90px;
    height: 90px;
  }
}
</style>
