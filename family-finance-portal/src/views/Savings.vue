<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { Message, Modal } from '@arco-design/web-vue'
import {
  getSavingsGoals,
  createSavingsGoal,
  updateSavingsGoal,
  deleteSavingsGoal,
  depositSavingsGoal,
} from '@/api'
import {
  IconPlus,
  IconEdit,
  IconDelete,
  IconArrowRise,
} from '@arco-design/web-vue/es/icon'
import { Target, CalendarDays, Pencil, HandCoins } from 'lucide-vue-next'

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const goals = ref<any[]>([])
const modalVisible = ref(false)
const depositModalVisible = ref(false)
const isEdit = ref(false)
const submitting = ref(false)
const editingId = ref<number | null>(null)
const depositGoalId = ref<number | null>(null)
const depositGoalName = ref('')
const depositAmount = ref<string | number>('')

/* ── Status config ────────────────────────────── */
const statusMap: Record<number, { label: string; color: string; dotColor: string }> = {
  0: { label: '进行中', color: 'arcoblue', dotColor: '#165DFF' },
  1: { label: '已完成', color: 'green', dotColor: '#52C41A' },
  2: { label: '已放弃', color: 'gray', dotColor: '#999999' },
}

/* ── Form ─────────────────────────────────────── */
const defaultForm = () => ({
  name: '',
  targetAmount: '' as string | number,
  deadline: '',
  remark: '',
})
const form = reactive(defaultForm())

const formRules = {
  name: [{ required: true, message: '请输入目标名称' }],
  targetAmount: [{ required: true, message: '请输入目标金额' }],
}

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

function goalPercent(current: number, target: number) {
  if (!target) return 0
  return Math.min(Math.round((current / target) * 100), 100)
}

function formatDate(str: string) {
  if (!str) return '—'
  return str.substring(0, 10)
}

function daysLeft(deadline: string) {
  if (!deadline) return null
  const diff = new Date(deadline).getTime() - Date.now()
  const days = Math.ceil(diff / (1000 * 60 * 60 * 24))
  return days
}

/* ── API ──────────────────────────────────────── */
async function loadGoals() {
  loading.value = true
  try {
    const res: any = await getSavingsGoals()
    if (res.code === 200) {
      goals.value = res.data || []
    }
  } catch {
    /* handled */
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

function openEdit(g: any) {
  isEdit.value = true
  editingId.value = g.id
  Object.assign(form, {
    name: g.name,
    targetAmount: Number(yuan(g.targetAmount)),
    deadline: g.deadline || '',
    remark: g.remark || '',
  })
  modalVisible.value = true
}

async function handleSubmit() {
  submitting.value = true
  try {
    const payload = {
      ...form,
      targetAmount: Math.round(Number(form.targetAmount) * 100),
    }
    let res: any
    if (isEdit.value && editingId.value) {
      res = await updateSavingsGoal(editingId.value, payload)
    } else {
      res = await createSavingsGoal(payload)
    }
    if (res.code === 200) {
      Message.success(isEdit.value ? '更新成功' : '创建成功')
      modalVisible.value = false
      await loadGoals()
    } else {
      Message.error(res.message || '操作失败')
    }
  } catch {
    /* handled */
  } finally {
    submitting.value = false
  }
}

function handleDelete(g: any) {
  Modal.warning({
    title: '确认删除',
    content: `确定要删除储蓄目标「${g.name}」吗？`,
    okText: '删除',
    cancelText: '取消',
    hideCancel: false,
    onOk: async () => {
      try {
        const res: any = await deleteSavingsGoal(g.id)
        if (res.code === 200) {
          Message.success('删除成功')
          await loadGoals()
        } else {
          Message.error(res.message || '删除失败')
        }
      } catch {
        /* handled */
      }
    },
  })
}

/* ── Deposit ──────────────────────────────────── */
function openDeposit(g: any) {
  depositGoalId.value = g.id
  depositGoalName.value = g.name
  depositAmount.value = ''
  depositModalVisible.value = true
}

async function handleDeposit() {
  if (!depositAmount.value || Number(depositAmount.value) <= 0) {
    Message.warning('请输入有效金额')
    return
  }
  submitting.value = true
  try {
    const amountCents = Math.round(Number(depositAmount.value) * 100)
    const res: any = await depositSavingsGoal(depositGoalId.value!, amountCents)
    if (res.code === 200) {
      Message.success('存入成功')
      depositModalVisible.value = false
      await loadGoals()
    } else {
      Message.error(res.message || '存入失败')
    }
  } catch {
    /* handled */
  } finally {
    submitting.value = false
  }
}

onMounted(loadGoals)
</script>

<template>
  <div class="savings-page">
    <!-- Header -->
    <div class="page-header">
      <h2 class="page-heading">
        <Target :size="20" class="heading-icon" />
        储蓄目标
      </h2>
      <a-button type="primary" @click="openAdd" size="large">
        <template #icon><icon-plus /></template>
        新建目标
      </a-button>
    </div>

    <!-- Goals Grid -->
    <a-spin :loading="loading" style="width: 100%">
      <div v-if="goals.length" class="goals-grid">
        <div
          v-for="g in goals"
          :key="g.id"
          class="goal-card warm-card"
          :class="{ 'goal-card--done': g.status === 1, 'goal-card--abandoned': g.status === 2 }"
        >
          <!-- Status & Actions -->
          <div class="goal-top">
            <a-tag :color="statusMap[g.status]?.color || 'gray'" size="small">
              {{ statusMap[g.status]?.label || '未知' }}
            </a-tag>
            <div class="goal-actions">
              <a-button
                v-if="g.status === 0"
                type="text"
                size="small"
                @click="openDeposit(g)"
                class="deposit-btn"
              >
                <template #icon><icon-arrow-rise /></template>
                存入
              </a-button>
              <a-button type="text" size="small" @click="openEdit(g)">
                <template #icon><icon-edit /></template>
              </a-button>
              <a-button type="text" size="small" status="danger" @click="handleDelete(g)">
                <template #icon><icon-delete /></template>
              </a-button>
            </div>
          </div>

          <!-- Name -->
          <div class="goal-name">{{ g.name }}</div>

          <!-- Progress -->
          <div class="goal-progress-section">
            <div class="goal-amounts">
              <span class="goal-current">¥{{ yuan(g.currentAmount || 0) }}</span>
              <span class="goal-target"> / ¥{{ yuan(g.targetAmount) }}</span>
            </div>
            <a-progress
              :percent="goalPercent(g.currentAmount || 0, g.targetAmount)"
              :color="g.status === 1 ? '#52C41A' : '#FF8C42'"
              track-color="#FFF0DE"
              :stroke-width="10"
              :show-text="false"
              style="border-radius: 5px"
            />
            <div class="goal-pct">
              {{ goalPercent(g.currentAmount || 0, g.targetAmount) }}%
            </div>
          </div>

          <!-- Footer -->
          <div class="goal-footer">
            <div class="goal-deadline" v-if="g.deadline">
              <span class="goal-deadline-label">
                <CalendarDays :size="13" :stroke-width="2.2" />
                截止日期：
              </span>
              <span>{{ formatDate(g.deadline) }}</span>
              <template v-if="g.status === 0 && daysLeft(g.deadline) !== null">
                <a-tag
                  v-if="daysLeft(g.deadline)! > 0"
                  size="small"
                  color="arcoblue"
                  style="margin-left: 8px"
                >
                  剩余 {{ daysLeft(g.deadline) }} 天
                </a-tag>
                <a-tag
                  v-else
                  size="small"
                  color="red"
                  style="margin-left: 8px"
                >
                  已逾期
                </a-tag>
              </template>
            </div>
            <div v-if="g.remark" class="goal-remark">{{ g.remark }}</div>
          </div>
        </div>
      </div>
      <a-empty v-else description="还没有储蓄目标，设定一个吧～" />
    </a-spin>

    <!-- Add/Edit Modal -->
    <a-modal
      v-model:visible="modalVisible"
      :ok-loading="submitting"
      :ok-text="isEdit ? '更新' : '创建'"
      cancel-text="取消"
      :width="460"
      @ok="handleSubmit"
      unmount-on-close
    >
      <template #title>
        <div class="modal-title">
          <component :is="isEdit ? Pencil : Target" :size="16" :stroke-width="2.2" />
          {{ isEdit ? '编辑目标' : '新建储蓄目标' }}
        </div>
      </template>
      <a-form :model="form" :rules="formRules" layout="vertical">
        <a-form-item label="目标名称" field="name">
          <a-input v-model="form.name" placeholder="如：日本旅行基金" allow-clear />
        </a-form-item>

        <a-form-item label="目标金额（元）" field="targetAmount">
          <a-input-number
            v-model="form.targetAmount"
            placeholder="0.00"
            :min="0"
            :precision="2"
            :step="100"
            style="width: 100%"
          >
            <template #prefix>¥</template>
          </a-input-number>
        </a-form-item>

        <a-form-item label="截止日期">
          <a-date-picker
            v-model="form.deadline"
            style="width: 100%"
            placeholder="选择截止日期（可选）"
          />
        </a-form-item>

        <a-form-item label="备注">
          <a-textarea
            v-model="form.remark"
            placeholder="记录一下这个目标的动力吧..."
            :max-length="200"
            show-word-limit
            :auto-size="{ minRows: 2, maxRows: 4 }"
          />
        </a-form-item>
      </a-form>
    </a-modal>

    <!-- Deposit Modal -->
    <a-modal
      v-model:visible="depositModalVisible"
      :ok-loading="submitting"
      ok-text="确认存入"
      cancel-text="取消"
      :width="400"
      @ok="handleDeposit"
      unmount-on-close
    >
      <template #title>
        <div class="modal-title">
          <HandCoins :size="16" :stroke-width="2.2" />
          存入 - {{ depositGoalName }}
        </div>
      </template>
      <div class="deposit-form">
        <p class="deposit-hint">请输入本次存入金额（元）：</p>
        <a-input-number
          v-model="depositAmount"
          placeholder="0.00"
          :min="0.01"
          :precision="2"
          :step="10"
          size="large"
          style="width: 100%"
        >
          <template #prefix>¥</template>
        </a-input-number>
      </div>
    </a-modal>
  </div>
</template>

<style scoped>
.savings-page {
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

/* ── Goals Grid ───────────────────────────────── */
.goals-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
}

.goal-card {
  padding: 20px 24px;
  display: flex;
  flex-direction: column;
  gap: 14px;
  transition: transform 0.2s, box-shadow 0.2s;
}
.goal-card:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-md);
}
.goal-card--done {
  border-left: 4px solid #52C41A;
}
.goal-card--abandoned {
  border-left: 4px solid #CCCCCC;
  opacity: 0.7;
}

.goal-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.goal-actions {
  display: flex;
  align-items: center;
  gap: 2px;
}
.deposit-btn {
  color: var(--color-primary) !important;
  font-weight: 500;
}

.goal-name {
  font-size: 18px;
  font-weight: 700;
  color: var(--color-text);
}

/* ── Progress ─────────────────────────────────── */
.goal-progress-section {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.goal-amounts {
  display: flex;
  align-items: baseline;
}
.goal-current {
  font-size: 20px;
  font-weight: 700;
  color: var(--color-primary);
}
.goal-target {
  font-size: 14px;
  color: var(--color-text-light);
  margin-left: 2px;
}
.goal-pct {
  font-size: 12px;
  color: var(--color-text-secondary);
  text-align: right;
}

/* ── Footer ───────────────────────────────────── */
.goal-footer {
  border-top: 1px dashed var(--color-border);
  padding-top: 10px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.goal-deadline {
  font-size: 13px;
  color: var(--color-text-secondary);
  display: flex;
  align-items: center;
  flex-wrap: wrap;
}
.goal-deadline-label {
  margin-right: 2px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
}
.goal-remark {
  font-size: 12px;
  color: var(--color-text-light);
}

/* ── Deposit Modal ────────────────────────────── */
.deposit-form {
  padding: 12px 0;
}
.deposit-hint {
  font-size: 14px;
  color: var(--color-text-secondary);
  margin-bottom: 16px;
}
.modal-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

/* ── Responsive ───────────────────────────────── */
@media (max-width: 800px) {
  .goals-grid {
    grid-template-columns: 1fr;
  }
}
@media (max-width: 768px) {
  .page-heading {
    font-size: 18px;
  }
  .goal-card {
    padding: 16px;
  }
  .goal-name {
    font-size: 16px;
  }
  .goal-current {
    font-size: 18px;
  }
}
</style>
