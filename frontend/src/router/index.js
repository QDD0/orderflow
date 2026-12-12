import {createRouter, createWebHistory} from 'vue-router'
import MainPage from "@/views/MainPage.vue";
import CreatePage from "@/views/CreatePage.vue";

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {path: '/', name: 'home', component: MainPage},
    {path: '/create', name: 'create', component: CreatePage,}
  ],
})

export default router
