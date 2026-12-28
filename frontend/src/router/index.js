import { createRouter, createWebHistory } from 'vue-router'
import MainPage from '../views/MainPage.vue'
import ManagePage from '../views/ManagePage.vue'
import LoginPage from '../views/LoginPage.vue'
import CatalogPage from '../views/CatalogPage.vue'
import DetailsPage from '../views/DetailsPage.vue'
import LikedPage from '@/views/LikedPage.vue'
import BasketPage from '@/views/BasketPage.vue'
import ProfilePage from '@/views/ProfilePage.vue'
import SoonPage from '@/views/SoonPage.vue'
import RegisterPage from '@/views/RegisterPage.vue'
import OAuthCallbackPage from '@/views/OAuthCallbackPage.vue'
import PersonalPage from '@/views/PersonalPage.vue'
import HistoryPage from '@/views/HistoryPage.vue'
import PaymentReturnPage from '@/views/PaymentReturnPage.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', name: 'home', component: MainPage },
    { path: '/create', name: 'create', component: ManagePage },
    { path: '/auth/login', name: 'login', component: LoginPage },
    { path: '/auth/oauth2/callback', name: 'oauth2-callback', component: OAuthCallbackPage },
    { path: '/auth/register', name: 'register', component: RegisterPage },
    { path: '/catalog', name: 'catalog', component: CatalogPage },
    { path: '/catalog/product/:id', name: 'details', component: DetailsPage },
    { path: '/review', name: 'review', component: DetailsPage },
    { path: '/liked', name: 'liked', component: LikedPage },
    { path: '/basket', name: 'basket', component: BasketPage },
    { path: '/profile', name: 'profile', component: ProfilePage },
    { path: '/history', name: 'history', component: HistoryPage },
    { path: '/payment/return', name: 'payment-return', component: PaymentReturnPage },
    { path: '/soon', name: 'soon', component: SoonPage },
    { path: '/personal', name: 'personal', component: PersonalPage },
  ],
})

export default router
