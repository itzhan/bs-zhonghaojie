import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getCurrentUser } from '@/api'

export interface UserInfo {
  id: number
  username: string
  nickname: string
  email: string
  phone: string
  avatar: string
}

export const useUserStore = defineStore('user', () => {
  const token = ref<string>(localStorage.getItem('token') || '')
  const userInfo = ref<UserInfo | null>(null)

  function setToken(t: string) {
    token.value = t
    localStorage.setItem('token', t)
  }

  function clearToken() {
    token.value = ''
    userInfo.value = null
    localStorage.removeItem('token')
  }

  async function fetchUser() {
    try {
      const res: any = await getCurrentUser()
      if (res.code === 200 && res.data) {
        userInfo.value = res.data
      }
    } catch {
      // Don't clear token here — 401 is already handled by the response interceptor.
      // Clearing token here causes a redirect loop when called right after login.
    }
  }

  return { token, userInfo, setToken, clearToken, fetchUser }
})
