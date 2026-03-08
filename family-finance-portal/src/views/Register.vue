<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { Message } from '@arco-design/web-vue'
import { register } from '@/api'
import {
  IconUser,
  IconLock,
  IconEmail,
  IconPhone,
  IconIdcard,
} from '@arco-design/web-vue/es/icon'
import { House } from 'lucide-vue-next'

const router = useRouter()
const loading = ref(false)

const form = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  nickname: '',
  email: '',
  phone: '',
})

const rules = {
  username: [
    { required: true, message: '请输入用户名' },
    { minLength: 3, message: '用户名至少 3 个字符' },
  ],
  password: [
    { required: true, message: '请输入密码' },
    { minLength: 6, message: '密码至少 6 个字符' },
  ],
  confirmPassword: [
    { required: true, message: '请确认密码' },
    {
      validator: (value: string, cb: (msg?: string) => void) => {
        if (value !== form.password) cb('两次密码不一致')
        else cb()
      },
    },
  ],
  nickname: [{ required: true, message: '请输入昵称' }],
  email: [{ type: 'email' as const, message: '请输入正确的邮箱' }],
}

async function handleRegister() {
  loading.value = true
  try {
    const { confirmPassword: _, ...payload } = form
    const res: any = await register(payload)
    if (res.code === 200) {
      Message.success('注册成功，请登录！')
      router.push('/login')
    } else {
      Message.error(res.message || '注册失败')
    }
  } catch {
    /* handled by interceptor */
  } finally {
    loading.value = false
  }
}

function goLogin() {
  router.push('/login')
}
</script>

<template>
  <div class="register-page">
    <!-- Decorative blobs -->
    <div class="deco-blob deco-blob--1" />
    <div class="deco-blob deco-blob--2" />
    <div class="deco-blob deco-blob--3" />

    <div class="register-card">
      <!-- Header -->
      <div class="register-header">
        <div class="register-logo">
          <House :size="40" :stroke-width="2.2" />
        </div>
        <h1 class="register-title">创建新账号</h1>
        <p class="register-subtitle">加入家庭智能财务，让生活更有条理</p>
      </div>

      <!-- Form -->
      <a-form
        :model="form"
        :rules="rules"
        layout="vertical"
        @submit-success="handleRegister"
        class="register-form"
      >
        <div class="form-row">
          <a-form-item field="username" hide-label class="form-col">
            <a-input v-model="form.username" placeholder="用户名" size="large" allow-clear>
              <template #prefix><icon-user /></template>
            </a-input>
          </a-form-item>
          <a-form-item field="nickname" hide-label class="form-col">
            <a-input v-model="form.nickname" placeholder="昵称" size="large" allow-clear>
              <template #prefix><icon-idcard /></template>
            </a-input>
          </a-form-item>
        </div>

        <a-form-item field="password" hide-label>
          <a-input-password v-model="form.password" placeholder="密码" size="large" allow-clear>
            <template #prefix><icon-lock /></template>
          </a-input-password>
        </a-form-item>

        <a-form-item field="confirmPassword" hide-label>
          <a-input-password v-model="form.confirmPassword" placeholder="确认密码" size="large" allow-clear>
            <template #prefix><icon-lock /></template>
          </a-input-password>
        </a-form-item>

        <div class="form-row">
          <a-form-item field="email" hide-label class="form-col">
            <a-input v-model="form.email" placeholder="邮箱（选填）" size="large" allow-clear>
              <template #prefix><icon-email /></template>
            </a-input>
          </a-form-item>
          <a-form-item field="phone" hide-label class="form-col">
            <a-input v-model="form.phone" placeholder="手机号（选填）" size="large" allow-clear>
              <template #prefix><icon-phone /></template>
            </a-input>
          </a-form-item>
        </div>

        <a-form-item>
          <a-button
            type="primary"
            html-type="submit"
            long
            size="large"
            :loading="loading"
            class="register-btn"
          >
            {{ loading ? '注册中...' : '注 册' }}
          </a-button>
        </a-form-item>
      </a-form>

      <!-- Footer -->
      <div class="register-footer">
        <span class="register-footer-text">已有账号？</span>
        <a-link @click="goLogin" class="register-footer-link">返回登录</a-link>
      </div>
    </div>
  </div>
</template>

<style scoped>
.register-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #FFF8F0 0%, #FFE8D0 50%, #FFF8F0 100%);
  position: relative;
  overflow: hidden;
}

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
  background: #4CACBC;
  top: -120px;
  left: -80px;
}
.deco-blob--2 {
  width: 300px;
  height: 300px;
  background: #FF8C42;
  bottom: -80px;
  right: -80px;
}
.deco-blob--3 {
  width: 200px;
  height: 200px;
  background: #FFB07A;
  bottom: 30%;
  right: 15%;
}

.register-card {
  width: 500px;
  background: rgba(255, 255, 255, 0.92);
  backdrop-filter: blur(20px);
  border-radius: 24px;
  padding: 40px 40px 32px;
  box-shadow: 0 20px 60px rgba(255, 140, 66, 0.15),
              0 0 0 1px rgba(255, 255, 255, 0.6) inset;
  position: relative;
  z-index: 1;
}

.register-header {
  text-align: center;
  margin-bottom: 28px;
}
.register-logo {
  color: #FF8C42;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 10px;
}
.register-title {
  font-size: 22px;
  font-weight: 700;
  color: #333;
  margin-bottom: 6px;
}
.register-subtitle {
  font-size: 13px;
  color: #999;
  letter-spacing: 1px;
}

.form-row {
  display: flex;
  gap: 12px;
}
.form-col {
  flex: 1;
}

.register-form :deep(.arco-input-wrapper) {
  height: 44px;
  border-radius: 12px !important;
  background: #FFF8F0 !important;
  border-color: #F0E6DA !important;
}
.register-form :deep(.arco-input-wrapper:hover),
.register-form :deep(.arco-input-wrapper.arco-input-focus) {
  border-color: #FF8C42 !important;
  background: #fff !important;
}
.register-form :deep(.arco-input-prefix) {
  color: #FF8C42;
  font-size: 16px;
}

.register-btn {
  height: 46px !important;
  border-radius: 12px !important;
  font-size: 16px !important;
  font-weight: 600 !important;
  letter-spacing: 4px;
}

.register-footer {
  text-align: center;
  margin-top: 16px;
}
.register-footer-text {
  font-size: 14px;
  color: #999;
}
.register-footer-link {
  font-size: 14px;
  color: #4CACBC !important;
  font-weight: 500;
}
.register-footer-link:hover {
  color: #3A8F9E !important;
}

@media (max-width: 768px) {
  .register-card {
    width: calc(100vw - 32px);
    max-width: 500px;
    padding: 28px 20px 24px;
    border-radius: 18px;
  }
  .register-title {
    font-size: 19px;
  }
  .form-row {
    flex-direction: column;
    gap: 0;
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
