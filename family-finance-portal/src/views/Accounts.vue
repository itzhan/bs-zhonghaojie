<script setup lang="ts">
import { ref, computed, onMounted, reactive } from 'vue'
import type { Component } from 'vue'
import { Message, Modal } from '@arco-design/web-vue'
import { getAccounts, createAccount, updateAccount, deleteAccount } from '@/api'
import {
  IconPlus,
  IconEdit,
  IconDelete,
  IconStorage,
} from '@arco-design/web-vue/es/icon'
import * as LucideIcons from 'lucide-vue-next'
import {
  Building2,
  Wallet,
  Banknote,
  Landmark,
  CircleDollarSign,
  CreditCard,
  Package,
  Pencil,
  Plus,
} from 'lucide-vue-next'

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const accounts = ref<any[]>([])
const modalVisible = ref(false)
const isEdit = ref(false)
const submitting = ref(false)
const editingId = ref<number | null>(null)

/* ── Account type map ─────────────────────────── */
const typeMap: Record<number, string> = {
  1: '现金',
  2: '银行卡',
  3: '支付宝',
  4: '微信',
  5: '信用卡',
  6: '其他',
}

const typeIconMap: Record<number, Component> = {
  1: Banknote,
  2: Landmark,
  3: CircleDollarSign,
  4: Wallet,
  5: CreditCard,
  6: Package,
}

const typeColorMap: Record<number, string> = {
  1: '#52C41A',
  2: '#4CACBC',
  3: '#1677FF',
  4: '#52C41A',
  5: '#FF8C42',
  6: '#999999',
}

/* ── Form ─────────────────────────────────────── */
const defaultForm = () => ({
  name: '',
  type: undefined as number | undefined,
  balance: '' as string | number,
  icon: '',
  color: '#FF8C42',
  remark: '',
})
const form = reactive(defaultForm())

const formRules = {
  name: [{ required: true, message: '请输入账户名称' }],
  type: [{ required: true, message: '请选择账户类型' }],
  balance: [{ required: true, message: '请输入余额' }],
}

/* ── Computed ─────────────────────────────────── */
const totalAssets = computed(() => {
  return accounts.value.reduce((sum, acc) => sum + (acc.balance || 0), 0)
})

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

function normalizeLucideName(raw: string): keyof typeof LucideIcons | null {
  const val = raw.trim()
  if (!val) return null
  const iconToken = val.includes(':') ? val.split(':').pop() || '' : val
  const direct = iconToken as keyof typeof LucideIcons
  if (direct in LucideIcons) return direct
  const pascal = iconToken
    .split(/[-_\s]+/)
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join('')
  const pascalKey = pascal as keyof typeof LucideIcons
  return pascalKey in LucideIcons ? pascalKey : null
}

function resolveAccountIcon(acc: any): Component {
  const key = normalizeLucideName(acc.icon || '')
  if (key) return LucideIcons[key] as unknown as Component
  return typeIconMap[acc.type] || Package
}

/* ── API ──────────────────────────────────────── */
async function loadAccounts() {
  loading.value = true
  try {
    const res: any = await getAccounts()
    if (res.code === 200) {
      accounts.value = res.data || []
    }
  } catch {
    /* handled by interceptor */
  } finally {
    loading.value = false
  }
}

function openAdd() {
  isEdit.value = false
  editingId.value = null
  Object.assign(form, defaultForm())
  modalVisible.value = true
}

function openEdit(acc: any) {
  isEdit.value = true
  editingId.value = acc.id
  Object.assign(form, {
    name: acc.name,
    type: acc.type,
    balance: Number(yuan(acc.balance)),
    icon: acc.icon || '',
    color: acc.color || '#FF8C42',
    remark: acc.remark || '',
  })
  modalVisible.value = true
}

async function handleSubmit() {
  submitting.value = true
  try {
    const payload = {
      ...form,
      balance: Math.round(Number(form.balance) * 100),
    }
    let res: any
    if (isEdit.value && editingId.value) {
      res = await updateAccount(editingId.value, payload)
    } else {
      res = await createAccount(payload)
    }
    if (res.code === 200) {
      Message.success(isEdit.value ? '更新成功' : '添加成功')
      modalVisible.value = false
      await loadAccounts()
    } else {
      Message.error(res.message || '操作失败')
    }
  } catch {
    /* handled */
  } finally {
    submitting.value = false
  }
}

function handleDelete(acc: any) {
  Modal.warning({
    title: '确认删除',
    content: `确定要删除账户「${acc.name}」吗？此操作不可恢复。`,
    okText: '删除',
    cancelText: '取消',
    hideCancel: false,
    onOk: async () => {
      try {
        const res: any = await deleteAccount(acc.id)
        if (res.code === 200) {
          Message.success('删除成功')
          await loadAccounts()
        } else {
          Message.error(res.message || '删除失败')
        }
      } catch {
        /* handled */
      }
    },
  })
}

onMounted(loadAccounts)
</script>

<template>
  <div class="accounts-page">
    <!-- Header -->
    <div class="page-header">
      <h2 class="page-heading">
        <Building2 :size="20" class="heading-icon" />
        账户管理
      </h2>
      <a-button type="primary" @click="openAdd" size="large">
        <template #icon><icon-plus /></template>
        添加账户
      </a-button>
    </div>

    <!-- Total Assets Card -->
    <div class="total-assets-card warm-card">
      <div class="total-assets-inner">
        <div class="total-label">
          <Wallet :size="15" :stroke-width="2.2" />
          总资产
        </div>
        <div class="total-amount">¥{{ yuan(totalAssets) }}</div>
        <div class="total-sub">共 {{ accounts.length }} 个账户</div>
      </div>
      <div class="total-deco">
        <icon-storage :style="{ fontSize: '64px', color: 'rgba(255,140,66,0.15)' }" />
      </div>
    </div>

    <!-- Account Cards -->
    <a-spin :loading="loading" style="width: 100%">
      <div v-if="accounts.length" class="accounts-grid">
        <div
          v-for="acc in accounts"
          :key="acc.id"
          class="account-card warm-card"
        >
          <div class="account-card-top">
            <div
              class="account-icon"
              :style="{ background: (typeColorMap[acc.type] || '#FF8C42') + '18' }"
            >
              <component
                :is="resolveAccountIcon(acc)"
                class="account-icon-svg"
                :size="22"
                :stroke-width="2.1"
                :style="{ color: typeColorMap[acc.type] || '#FF8C42' }"
              />
            </div>
            <div class="account-actions">
              <a-button type="text" size="small" @click="openEdit(acc)">
                <template #icon><icon-edit /></template>
              </a-button>
              <a-button type="text" size="small" status="danger" @click="handleDelete(acc)">
                <template #icon><icon-delete /></template>
              </a-button>
            </div>
          </div>
          <div class="account-card-body">
            <div class="account-name">{{ acc.name }}</div>
            <a-tag
              size="small"
              :color="typeColorMap[acc.type] || '#999'"
              class="account-type-tag"
            >
              {{ typeMap[acc.type] || '其他' }}
            </a-tag>
          </div>
          <div class="account-card-bottom">
            <span class="account-balance-label">余额</span>
            <span
              class="account-balance"
              :style="{ color: acc.balance >= 0 ? '#FF8C42' : '#F5222D' }"
            >
              ¥{{ yuan(acc.balance) }}
            </span>
          </div>
          <div v-if="acc.remark" class="account-remark">{{ acc.remark }}</div>
        </div>
      </div>
      <a-empty v-else description="还没有账户，点击上方按钮添加一个吧～" />
    </a-spin>

    <!-- Add/Edit Modal -->
    <a-modal
      v-model:visible="modalVisible"
      :ok-loading="submitting"
      :ok-text="isEdit ? '更新' : '添加'"
      cancel-text="取消"
      :width="460"
      @ok="handleSubmit"
      unmount-on-close
    >
      <template #title>
        <div class="modal-title">
          <component :is="isEdit ? Pencil : Plus" :size="16" :stroke-width="2.2" />
          {{ isEdit ? '编辑账户' : '添加账户' }}
        </div>
      </template>
      <a-form :model="form" :rules="formRules" layout="vertical">
        <a-form-item label="账户名称" field="name">
          <a-input v-model="form.name" placeholder="如：工商银行储蓄卡" allow-clear />
        </a-form-item>

        <a-form-item label="账户类型" field="type">
          <a-select v-model="form.type" placeholder="请选择类型">
            <a-option v-for="(label, key) in typeMap" :key="key" :value="Number(key)">
              <div class="type-option">
                <component
                  :is="typeIconMap[Number(key)] || Package"
                  :size="14"
                  :stroke-width="2.2"
                />
                <span>{{ label }}</span>
              </div>
            </a-option>
          </a-select>
        </a-form-item>

        <a-form-item label="余额（元）" field="balance">
          <a-input-number
            v-model="form.balance"
            placeholder="0.00"
            :precision="2"
            :step="0.01"
            style="width: 100%"
          >
            <template #prefix>¥</template>
          </a-input-number>
        </a-form-item>

        <a-form-item label="图标（Lucide 名称）">
          <a-input v-model="form.icon" placeholder="如：landmark / credit-card / CreditCard" allow-clear />
        </a-form-item>

        <a-form-item label="颜色">
          <div class="color-picker-row">
            <a-input v-model="form.color" placeholder="#FF8C42" style="flex: 1" />
            <div class="color-preview" :style="{ background: form.color }" />
          </div>
        </a-form-item>

        <a-form-item label="备注">
          <a-textarea
            v-model="form.remark"
            placeholder="备注信息..."
            :max-length="200"
            show-word-limit
            :auto-size="{ minRows: 2, maxRows: 4 }"
          />
        </a-form-item>
      </a-form>
    </a-modal>
  </div>
</template>

<style scoped>
.accounts-page {
  max-width: 1100px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
}
.page-heading {
  font-size: 20px;
  font-weight: 700;
  color: var(--color-text);
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.heading-icon {
  color: var(--color-primary);
}

/* ── Total Assets ─────────────────────────────── */
.total-assets-card {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 28px 32px;
  margin-bottom: 24px;
  background: linear-gradient(135deg, #FFF8F0 0%, #FFE8D0 100%);
  border: 1px solid var(--color-border);
  overflow: hidden;
  position: relative;
}
.total-assets-inner {
  z-index: 1;
}
.total-label {
  font-size: 14px;
  color: var(--color-text-secondary);
  margin-bottom: 8px;
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.total-amount {
  font-size: 32px;
  font-weight: 800;
  color: var(--color-primary);
  line-height: 1.2;
}
.total-sub {
  font-size: 13px;
  color: var(--color-text-light);
  margin-top: 6px;
}
.total-deco {
  opacity: 0.6;
}

/* ── Accounts Grid ────────────────────────────── */
.accounts-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}

.account-card {
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 12px;
  transition: transform 0.2s, box-shadow 0.2s;
}
.account-card:hover {
  transform: translateY(-3px);
  box-shadow: var(--shadow-md);
}

.account-card-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.account-icon {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.account-icon-svg {
  color: var(--color-primary);
}
.account-actions {
  display: flex;
  gap: 2px;
}

.account-card-body {
  display: flex;
  align-items: center;
  gap: 8px;
}
.account-name {
  font-size: 16px;
  font-weight: 600;
  color: var(--color-text);
}
.account-type-tag {
  border-radius: 12px !important;
  font-size: 11px;
}

.account-card-bottom {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-top: auto;
}
.account-balance-label {
  font-size: 12px;
  color: var(--color-text-light);
}
.account-balance {
  font-size: 22px;
  font-weight: 700;
}

.account-remark {
  font-size: 12px;
  color: var(--color-text-light);
  border-top: 1px dashed var(--color-border);
  padding-top: 8px;
}

/* ── Color Picker ─────────────────────────────── */
.color-picker-row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.color-preview {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  border: 2px solid var(--color-border);
  flex-shrink: 0;
}
.modal-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.type-option {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

/* ── Responsive ───────────────────────────────── */
@media (max-width: 900px) {
  .accounts-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
@media (max-width: 600px) {
  .accounts-grid {
    grid-template-columns: 1fr;
  }
}
@media (max-width: 768px) {
  .total-assets-card {
    padding: 20px;
  }
  .total-amount {
    font-size: 24px;
  }
  .page-heading {
    font-size: 18px;
  }
  .account-card {
    padding: 16px;
  }
  .account-balance {
    font-size: 18px;
  }
}
</style>
