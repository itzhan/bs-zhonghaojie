<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { Message } from '@arco-design/web-vue'
import { getCurrentUser, updateProfile, changePassword } from '@/api'
import { useUserStore } from '@/stores/user'
import {
  IconUser,
  IconEmail,
  IconPhone,
  IconEdit,
  IconLock,
} from '@arco-design/web-vue/es/icon'
import { UserRound } from 'lucide-vue-next'

const userStore = useUserStore()

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const userInfo = ref<any>({})
const profileEditing = ref(false)
const passwordEditing = ref(false)
const profileSubmitting = ref(false)
const passwordSubmitting = ref(false)

/* ── Profile Form ─────────────────────────────── */
const profileForm = reactive({
  nickname: '',
  email: '',
  phone: '',
  avatar: '',
})

const profileRules = {
  nickname: [{ required: true, message: '请输入昵称' }],
}

/* ── Password Form ────────────────────────────── */
const passwordForm = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: '',
})

const passwordRules = {
  oldPassword: [{ required: true, message: '请输入旧密码' }],
  newPassword: [
    { required: true, message: '请输入新密码' },
    { minLength: 6, message: '密码至少6位' },
  ],
  confirmPassword: [
    { required: true, message: '请确认新密码' },
    {
      validator: (value: string, callback: (error?: string) => void) => {
        if (value !== passwordForm.newPassword) {
          callback('两次密码不一致')
        } else {
          callback()
        }
      },
    },
  ],
}

/* ── API ──────────────────────────────────────── */
async function loadUser() {
  loading.value = true
  try {
    const res: any = await getCurrentUser()
    if (res.code === 200) {
      userInfo.value = res.data || {}
      syncProfileForm()
    }
  } catch {
    /* handled */
  } finally {
    loading.value = false
  }
}

function syncProfileForm() {
  profileForm.nickname = userInfo.value.nickname || ''
  profileForm.email = userInfo.value.email || ''
  profileForm.phone = userInfo.value.phone || ''
  profileForm.avatar = userInfo.value.avatar || ''
}

function startEditProfile() {
  syncProfileForm()
  profileEditing.value = true
}

function cancelEditProfile() {
  profileEditing.value = false
  syncProfileForm()
}

async function handleProfileSubmit() {
  profileSubmitting.value = true
  try {
    const res: any = await updateProfile({ ...profileForm })
    if (res.code === 200) {
      Message.success('个人信息更新成功')
      profileEditing.value = false
      await loadUser()
      // refresh store
      await userStore.fetchUser()
    } else {
      Message.error(res.message || '更新失败')
    }
  } catch {
    /* handled */
  } finally {
    profileSubmitting.value = false
  }
}

function startChangePassword() {
  passwordForm.oldPassword = ''
  passwordForm.newPassword = ''
  passwordForm.confirmPassword = ''
  passwordEditing.value = true
}

function cancelChangePassword() {
  passwordEditing.value = false
}

async function handlePasswordSubmit() {
  if (passwordForm.newPassword !== passwordForm.confirmPassword) {
    Message.warning('两次密码不一致')
    return
  }
  passwordSubmitting.value = true
  try {
    const res: any = await changePassword({
      oldPassword: passwordForm.oldPassword,
      newPassword: passwordForm.newPassword,
    })
    if (res.code === 200) {
      Message.success('密码修改成功')
      passwordEditing.value = false
    } else {
      Message.error(res.message || '修改失败')
    }
  } catch {
    /* handled */
  } finally {
    passwordSubmitting.value = false
  }
}

/* ── Helpers ──────────────────────────────────── */
function getAvatarText(name: string) {
  return name ? name.charAt(0).toUpperCase() : '?'
}

onMounted(loadUser)
</script>

<template>
  <div class="profile-page">
    <h2 class="page-heading">
      <UserRound :size="20" class="heading-icon" />
      个人中心
    </h2>

    <a-spin :loading="loading" style="width: 100%">
      <!-- User Info Display -->
      <div class="warm-card profile-card">
        <div class="profile-hero">
          <div class="avatar-wrapper">
            <a-avatar :size="80" :style="{ background: '#FF8C42', fontSize: '32px' }">
              <img v-if="userInfo.avatar" :src="userInfo.avatar" :alt="userInfo.nickname" />
              <template v-else>{{ getAvatarText(userInfo.nickname || userInfo.username) }}</template>
            </a-avatar>
          </div>
          <div class="profile-hero-info">
            <h3 class="profile-name">{{ userInfo.nickname || userInfo.username || '—' }}</h3>
            <span class="profile-username">@{{ userInfo.username || '—' }}</span>
          </div>
          <a-button
            v-if="!profileEditing"
            type="outline"
            @click="startEditProfile"
          >
            <template #icon><icon-edit /></template>
            编辑资料
          </a-button>
        </div>

        <!-- Display Mode -->
        <div v-if="!profileEditing" class="profile-fields">
          <div class="profile-field">
            <div class="profile-field-icon"><icon-user /></div>
            <div class="profile-field-content">
              <span class="profile-field-label">昵称</span>
              <span class="profile-field-value">{{ userInfo.nickname || '—' }}</span>
            </div>
          </div>
          <div class="profile-field">
            <div class="profile-field-icon"><icon-email /></div>
            <div class="profile-field-content">
              <span class="profile-field-label">邮箱</span>
              <span class="profile-field-value">{{ userInfo.email || '—' }}</span>
            </div>
          </div>
          <div class="profile-field">
            <div class="profile-field-icon"><icon-phone /></div>
            <div class="profile-field-content">
              <span class="profile-field-label">手机号</span>
              <span class="profile-field-value">{{ userInfo.phone || '—' }}</span>
            </div>
          </div>
        </div>

        <!-- Edit Mode -->
        <div v-else class="profile-edit-form">
          <a-form
            :model="profileForm"
            :rules="profileRules"
            layout="vertical"
            @submit-success="handleProfileSubmit"
          >
            <a-form-item label="昵称" field="nickname">
              <a-input v-model="profileForm.nickname" placeholder="请输入昵称" allow-clear />
            </a-form-item>
            <a-form-item label="邮箱" field="email">
              <a-input v-model="profileForm.email" placeholder="请输入邮箱" allow-clear />
            </a-form-item>
            <a-form-item label="手机号" field="phone">
              <a-input v-model="profileForm.phone" placeholder="请输入手机号" allow-clear />
            </a-form-item>
            <a-form-item label="头像链接">
              <a-input v-model="profileForm.avatar" placeholder="头像图片 URL" allow-clear />
            </a-form-item>
            <div class="form-actions">
              <a-button @click="cancelEditProfile">取消</a-button>
              <a-button type="primary" html-type="submit" :loading="profileSubmitting">
                保存修改
              </a-button>
            </div>
          </a-form>
        </div>
      </div>

      <!-- Change Password Card -->
      <div class="warm-card password-card">
        <div class="password-header">
          <div class="password-title-row">
            <icon-lock class="password-icon" />
            <h3 class="password-title">修改密码</h3>
          </div>
          <a-button
            v-if="!passwordEditing"
            type="outline"
            @click="startChangePassword"
          >
            修改密码
          </a-button>
        </div>

        <div v-if="!passwordEditing" class="password-hint">
          定期修改密码可以提高账户安全性。
        </div>

        <div v-else class="password-form">
          <a-form
            :model="passwordForm"
            :rules="passwordRules"
            layout="vertical"
            @submit-success="handlePasswordSubmit"
          >
            <a-form-item label="旧密码" field="oldPassword">
              <a-input-password v-model="passwordForm.oldPassword" placeholder="请输入旧密码" />
            </a-form-item>
            <a-form-item label="新密码" field="newPassword">
              <a-input-password v-model="passwordForm.newPassword" placeholder="请输入新密码（至少6位）" />
            </a-form-item>
            <a-form-item label="确认新密码" field="confirmPassword">
              <a-input-password v-model="passwordForm.confirmPassword" placeholder="请再次输入新密码" />
            </a-form-item>
            <div class="form-actions">
              <a-button @click="cancelChangePassword">取消</a-button>
              <a-button type="primary" html-type="submit" :loading="passwordSubmitting">
                确认修改
              </a-button>
            </div>
          </a-form>
        </div>
      </div>
    </a-spin>
  </div>
</template>

<style scoped>
.profile-page {
  max-width: 700px;
  margin: 0 auto;
}

.page-heading {
  font-size: 20px;
  font-weight: 700;
  color: var(--color-text);
  margin-bottom: 24px;
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.heading-icon {
  color: var(--color-primary);
}

/* ── Profile Card ─────────────────────────────── */
.profile-card {
  padding: 28px 32px;
  margin-bottom: 20px;
}

.profile-hero {
  display: flex;
  align-items: center;
  gap: 20px;
  margin-bottom: 24px;
  padding-bottom: 20px;
  border-bottom: 1px solid var(--color-border);
}
.avatar-wrapper {
  flex-shrink: 0;
}
.profile-hero-info {
  flex: 1;
}
.profile-name {
  font-size: 22px;
  font-weight: 700;
  color: var(--color-text);
  margin-bottom: 2px;
}
.profile-username {
  font-size: 14px;
  color: var(--color-text-light);
}

/* ── Display Fields ───────────────────────────── */
.profile-fields {
  display: flex;
  flex-direction: column;
  gap: 16px;
}
.profile-field {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 12px 16px;
  background: var(--color-cream);
  border-radius: var(--radius-sm);
}
.profile-field-icon {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: rgba(255, 140, 66, 0.12);
  color: var(--color-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  flex-shrink: 0;
}
.profile-field-content {
  display: flex;
  flex-direction: column;
}
.profile-field-label {
  font-size: 12px;
  color: var(--color-text-light);
}
.profile-field-value {
  font-size: 15px;
  color: var(--color-text);
  font-weight: 500;
}

/* ── Edit Form ────────────────────────────────── */
.profile-edit-form {
  max-width: 440px;
}
.form-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 8px;
}

/* ── Password Card ────────────────────────────── */
.password-card {
  padding: 24px 32px;
}
.password-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}
.password-title-row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.password-icon {
  font-size: 20px;
  color: var(--color-primary);
}
.password-title {
  font-size: 17px;
  font-weight: 600;
  color: var(--color-text);
}
.password-hint {
  font-size: 14px;
  color: var(--color-text-light);
}
.password-form {
  max-width: 440px;
}

/* ── Responsive ────────────────────────────────── */
@media (max-width: 768px) {
  .page-heading {
    font-size: 18px;
  }
  .profile-card {
    padding: 20px;
  }
  .profile-hero {
    flex-direction: column;
    text-align: center;
    gap: 14px;
  }
  .profile-hero > .arco-btn,
  .profile-hero > a-button {
    align-self: center;
  }
  .profile-name {
    font-size: 18px;
  }
  .password-card {
    padding: 18px;
  }
  .profile-edit-form,
  .password-form {
    max-width: 100%;
  }
}
</style>
