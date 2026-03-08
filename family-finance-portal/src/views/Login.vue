<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { Message } from '@arco-design/web-vue'
import { login } from '@/api'
import { useUserStore } from '@/stores/user'
import { IconUser, IconLock } from '@arco-design/web-vue/es/icon'
import { House } from 'lucide-vue-next'

const router = useRouter()
const userStore = useUserStore()

const loading = ref(false)
const form = reactive({
  username: '',
  password: '',
})

const rules = {
  username: [{ required: true, message: '请输入用户名' }],
  password: [{ required: true, message: '请输入密码' }],
}

async function handleLogin() {
  loading.value = true
  try {
    const res: any = await login(form.username, form.password)
    if (res.code === 200) {
      userStore.setToken(res.data.token || res.data)
      Message.success('登录成功，欢迎回来！')
      // Navigate first, then fetch user info in background
      await router.push('/dashboard')
      userStore.fetchUser()
    } else {
      Message.error(res.message || '登录失败')
    }
  } catch (e: any) {
    // Only show error if not already handled by interceptor
    if (!e?.response) {
      Message.error('网络异常，请检查网络连接')
    }
  } finally {
    loading.value = false
  }
}

function goRegister() {
  router.push('/register')
}
</script>

<template>
  <div class="login-page">
    <!-- Decorative blobs -->
    <div class="deco-blob deco-blob--1" />
    <div class="deco-blob deco-blob--2" />
    <div class="deco-blob deco-blob--3" />

    <div class="login-card">
      <!-- Header -->
      <div class="login-header">
        <div class="login-logo">
          <House :size="44" :stroke-width="2.2" />
        </div>
        <h1 class="login-title">家庭智能财务管理</h1>
        <p class="login-subtitle">温暖每一笔，记录好生活</p>
      </div>

      <!-- Form -->
      <a-form
        :model="form"
        :rules="rules"
        layout="vertical"
        @submit-success="handleLogin"
        class="login-form"
      >
        <a-form-item field="username" hide-label>
          <a-input
            v-model="form.username"
            placeholder="请输入用户名"
            size="large"
            allow-clear
          >
            <template #prefix><icon-user /></template>
          </a-input>
        </a-form-item>

        <a-form-item field="password" hide-label>
          <a-input-password
            v-model="form.password"
            placeholder="请输入密码"
            size="large"
            allow-clear
          >
            <template #prefix><icon-lock /></template>
          </a-input-password>
        </a-form-item>

        <a-form-item>
          <a-button
            type="primary"
            html-type="submit"
            long
            size="large"
            :loading="loading"
            class="login-btn"
          >
            {{ loading ? '登录中...' : '登 录' }}
          </a-button>
        </a-form-item>
      </a-form>

      <!-- Footer -->
      <div class="login-footer">
        <span class="login-footer-text">还没有账号？</span>
        <a-link @click="goRegister" class="login-footer-link">立即注册</a-link>
      </div>
    </div>
  </div>
</template>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #FFF8F0 0%, #FFE8D0 50%, #FFF8F0 100%);
  position: relative;
  overflow: hidden;
}

/* Decorative blobs */
.deco-blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(80px);
  opacity: 0.4;
  pointer-events: none;
}
.deco-blob--1 {
  width: 400px;
  height: 400px;
  background: #FF8C42;
  top: -100px;
  right: -100px;
}
.deco-blob--2 {
  width: 300px;
  height: 300px;
  background: #4CACBC;
  bottom: -60px;
  left: -60px;
}
.deco-blob--3 {
  width: 200px;
  height: 200px;
  background: #FFB07A;
  top: 50%;
  left: 10%;
}

.login-card {
  width: 420px;
  background: rgba(255, 255, 255, 0.92);
  backdrop-filter: blur(20px);
  border-radius: 24px;
  padding: 48px 40px 36px;
  box-shadow: 0 20px 60px rgba(255, 140, 66, 0.15),
              0 0 0 1px rgba(255, 255, 255, 0.6) inset;
  position: relative;
  z-index: 1;
}

.login-header {
  text-align: center;
  margin-bottom: 36px;
}
.login-logo {
  color: #FF8C42;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 12px;
}
.login-title {
  font-size: 24px;
  font-weight: 700;
  color: #333;
  margin-bottom: 8px;
}
.login-subtitle {
  font-size: 14px;
  color: #999;
  letter-spacing: 2px;
}

.login-form :deep(.arco-input-wrapper) {
  height: 46px;
  border-radius: 12px !important;
  background: #FFF8F0 !important;
  border-color: #F0E6DA !important;
}
.login-form :deep(.arco-input-wrapper:hover),
.login-form :deep(.arco-input-wrapper.arco-input-focus) {
  border-color: #FF8C42 !important;
  background: #fff !important;
}
.login-form :deep(.arco-input-prefix) {
  color: #FF8C42;
  font-size: 18px;
}

.login-btn {
  height: 46px !important;
  border-radius: 12px !important;
  font-size: 16px !important;
  font-weight: 600 !important;
  letter-spacing: 4px;
}

.login-footer {
  text-align: center;
  margin-top: 20px;
}
.login-footer-text {
  font-size: 14px;
  color: #999;
}
.login-footer-link {
  font-size: 14px;
  color: #4CACBC !important;
  font-weight: 500;
}
.login-footer-link:hover {
  color: #3A8F9E !important;
}

@media (max-width: 768px) {
  .login-card {
    width: calc(100vw - 32px);
    max-width: 420px;
    padding: 32px 24px 28px;
    border-radius: 18px;
  }
  .login-title {
    font-size: 20px;
  }
  .deco-blob--1 {
    width: 250px;
    height: 250px;
  }
  .deco-blob--2 {
    width: 200px;
    height: 200px;
  }
  .deco-blob--3 {
    width: 140px;
    height: 140px;
  }
}
</style>
