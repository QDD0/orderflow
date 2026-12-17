import { createRouter, createWebHistory } from 'vue-router'
import MainPage from '../views/MainPage.vue'
import CreatePage from '../views/CreatePage.vue'
import AuthPage from '../views/AuthPage.vue'
import CatalogPage from '../views/CatalogPage.vue'
import DetailsPage from '../views/DetailsPage.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', name: 'home', component: MainPage },
    { path: '/create', name: 'create', component: CreatePage },
    { path: '/auth', name: 'auth', component: AuthPage },
    { path: '/catalog', name: 'catalog', component: CatalogPage },
    { path: '/catalog/product/:id', name: 'details', component: DetailsPage },
  ],
})

export default router
