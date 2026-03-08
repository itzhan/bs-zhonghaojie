<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { Message, Modal } from '@arco-design/web-vue'
import { getBudgets, createBudget, updateBudget, deleteBudget, getCategoryTree } from '@/api'
import {
  IconPlus,
  IconEdit,
  IconDelete,
  IconLeft,
  IconRight,
} from '@arco-design/web-vue/es/icon'
import { ChartColumn, TriangleAlert, Pencil, Plus } from 'lucide-vue-next'

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const budgets = ref<any[]>([])
const categories = ref<any[]>([])
const modalVisible = ref(false)
const isEdit = ref(false)
const submitting = ref(false)
const editingId = ref<number | null>(null)

/* ── Year / Month Selector ────────────────────── */
const now = new Date()
const selectedYear = ref(now.getFullYear())
const selectedMonth = ref(now.getMonth() + 1)

function prevMonth() {
  if (selectedMonth.value === 1) {
    selectedMonth.value = 12
    selectedYear.value--
  } else {
    selectedMonth.value--
  }
  loadBudgets()
}

function nextMonth() {
  if (selectedMonth.value === 12) {
    selectedMonth.value = 1
    selectedYear.value++
  } else {
    selectedMonth.value++
  }
  loadBudgets()
}

/* ── Form ─────────────────────────────────────── */
const defaultForm = () => ({
  categoryId: undefined as number | undefined,
  amount: '' as string | number,
  period: 1 as number,
  year: selectedYear.value,
  month: selectedMonth.value,
  alertThreshold: 80 as number,
})
const form = reactive(defaultForm())

const formRules = {
  categoryId: [{ required: true, message: '请选择分类' }],
  amount: [{ required: true, message: '请输入预算金额' }],
}

const periodOptions = [
  { label: '月度', value: 1 },
  { label: '年度', value: 2 },
]

/* ── Computed ─────────────────────────────────── */
const totalBudget = computed(() => {
  return budgets.value.reduce((sum, b) => sum + (b.amount || 0), 0)
})
const totalSpent = computed(() => {
  return budgets.value.reduce((sum, b) => sum + (b.usedAmount || 0), 0)
})
const overallPercent = computed(() => {
  if (!totalBudget.value) return 0
  return Math.min(Math.round((totalSpent.value / totalBudget.value) * 100), 100)
})

/* ── Category flat list for select ────────────── */
const flatCategories = computed(() => {
  const result: any[] = []
  function flatten(nodes: any[], level = 0) {
    for (const n of nodes) {
      result.push({ ...n, _level: level })
      if (n.children?.length) flatten(n.children, level + 1)
    }
  }
  flatten(categories.value)
  return result
})

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

function budgetPercent(spent: number, amount: number) {
  if (!amount) return 0
  return Math.min(Math.round((spent / amount) * 100), 100)
}

function progressColor(pct: number, threshold: number) {
  if (pct >= 100) return '#F5222D'
  if (pct >= threshold) return '#FAAD14'
  return '#FF8C42'
}

function getCategoryName(id: number): string {
  const found = flatCategories.value.find((c: any) => c.id === id)
  return found?.name || '—'
}

/* ── API ──────────────────────────────────────── */
async function loadBudgets() {
  loading.value = true
  try {
    const res: any = await getBudgets({
      year: selectedYear.value,
      month: selectedMonth.value,
    })
    if (res.code === 200) {
      budgets.value = res.data?.records || res.data || []
    }
  } catch {
    /* handled */
  } finally {
    loading.value = false
  }
}

/* ── Strip icon field from tree to prevent Arco TreeSelect crash ── */
function stripIcon(nodes: any[]): any[] {
  return nodes.map((n: any) => {
    const { icon, ...rest } = n
    if (rest.children?.length) {
      rest.children = stripIcon(rest.children)
    }
    return rest
  })
}

async function loadCategories() {
  try {
    // 只加载支出分类(type=1)用于预算
    const res: any = await getCategoryTree('1')
    if (res.code === 200) {
      categories.value = stripIcon(res.data || [])
    }
  } catch {
    /* handled */
  }
}

function openAdd() {
  isEdit.value = false
  editingId.value = null
  Object.assign(form, defaultForm())
  form.year = selectedYear.value
  form.month = selectedMonth.value
  modalVisible.value = true
}

function openEdit(b: any) {
  isEdit.value = true
  editingId.value = b.id
  Object.assign(form, {
    categoryId: b.categoryId,
    amount: Number(yuan(b.amount)),
    period: b.period || 1,
    year: b.year || selectedYear.value,
    month: b.month || selectedMonth.value,
    alertThreshold: b.alertThreshold ?? 80,
  })
  modalVisible.value = true
}

async function handleBeforeOk(): Promise<boolean> {
  // Validate required fields
  if (!form.categoryId) {
    Message.warning('请选择分类')
    return false
  }
  if (!form.amount || Number(form.amount) <= 0) {
    Message.warning('请输入有效的预算金额')
    return false
  }
  submitting.value = true
  try {
    const payload = {
      ...form,
      amount: Math.round(Number(form.amount) * 100),
    }
    let res: any
    if (isEdit.value && editingId.value) {
      res = await updateBudget(editingId.value, payload)
    } else {
      res = await createBudget(payload)
    }
    if (res.code === 200) {
      Message.success(isEdit.value ? '更新成功' : '添加成功')
      await loadBudgets()
      return true  // 关闭弹窗
    } else {
      Message.error(res.message || '操作失败')
      return false  // 不关闭
    }
  } catch {
    Message.error('操作失败，请稍后重试')
    return false  // 不关闭
  } finally {
    submitting.value = false
  }
}

function handleDelete(b: any) {
  Modal.warning({
    title: '确认删除',
    content: `确定要删除该预算吗？`,
    okText: '删除',
    cancelText: '取消',
    hideCancel: false,
    onOk: async () => {
      try {
        const res: any = await deleteBudget(b.id)
        if (res.code === 200) {
          Message.success('删除成功')
          await loadBudgets()
        } else {
          Message.error(res.message || '删除失败')
        }
      } catch {
        /* handled */
      }
    },
  })
}

onMounted(() => {
  loadBudgets()
  loadCategories()
})
</script>

<template>
  <div class="budgets-page">
    <!-- Header -->
    <div class="page-header">
      <h2 class="page-heading">
        <ChartColumn :size="20" class="heading-icon" />
        预算管理
      </h2>
      <a-button type="primary" @click="openAdd" size="large">
        <template #icon><icon-plus /></template>
        添加预算
      </a-button>
    </div>

    <!-- Year/Month Selector -->
    <div class="warm-card month-selector">
      <a-button shape="circle" size="small" @click="prevMonth">
        <template #icon><icon-left /></template>
      </a-button>
      <span class="month-label">{{ selectedYear }} 年 {{ selectedMonth }} 月</span>
      <a-button shape="circle" size="small" @click="nextMonth">
        <template #icon><icon-right /></template>
      </a-button>
    </div>

    <!-- Overall Summary -->
    <div class="warm-card summary-card">
      <div class="summary-info">
        <div class="summary-row">
          <span class="summary-label">预算总额</span>
          <span class="summary-value text-primary">¥{{ yuan(totalBudget) }}</span>
        </div>
        <div class="summary-row">
          <span class="summary-label">已使用</span>
          <span class="summary-value" :style="{ color: overallPercent >= 90 ? '#F5222D' : '#FF8C42' }">
            ¥{{ yuan(totalSpent) }}
          </span>
        </div>
        <div class="summary-row">
          <span class="summary-label">剩余</span>
          <span class="summary-value text-teal">
            ¥{{ yuan(Math.max(totalBudget - totalSpent, 0)) }}
          </span>
        </div>
      </div>
      <div class="summary-progress">
        <a-progress
          type="circle"
          :percent="overallPercent"
          :color="overallPercent >= 90 ? '#F5222D' : '#FF8C42'"
          track-color="#FFF0DE"
          :stroke-width="8"
          :width="100"
        />
      </div>
    </div>

    <!-- Budget Cards -->
    <a-spin :loading="loading" style="width: 100%">
      <div v-if="budgets.length" class="budget-grid">
        <div
          v-for="b in budgets"
          :key="b.id"
          class="budget-card warm-card"
        >
          <div class="budget-card-top">
            <div class="budget-category">
              <span class="budget-category-name">{{ b.categoryName || getCategoryName(b.categoryId) }}</span>
              <a-tag size="small" :color="b.period === 2 ? '#4CACBC' : '#FF8C42'">
                {{ b.period === 2 ? '年度' : '月度' }}
              </a-tag>
            </div>
            <div class="budget-card-actions">
              <a-button type="text" size="small" @click="openEdit(b)">
                <template #icon><icon-edit /></template>
              </a-button>
              <a-button type="text" size="small" status="danger" @click="handleDelete(b)">
                <template #icon><icon-delete /></template>
              </a-button>
            </div>
          </div>

          <div class="budget-amounts">
            <span class="budget-spent">¥{{ yuan(b.usedAmount || 0) }}</span>
            <span class="budget-total-label"> / ¥{{ yuan(b.amount) }}</span>
          </div>

          <a-progress
            :percent="budgetPercent(b.usedAmount || 0, b.amount)"
            :color="progressColor(budgetPercent(b.usedAmount || 0, b.amount), b.alertThreshold ?? 80)"
            track-color="#FFF0DE"
            :stroke-width="10"
            :show-text="false"
            style="border-radius: 5px"
          />

          <div class="budget-footer">
            <span class="budget-pct-label">
              {{ budgetPercent(b.usedAmount || 0, b.amount) }}% 已使用
            </span>
            <span class="budget-alert">
              <TriangleAlert :size="12" :stroke-width="2.2" />
              {{ b.alertThreshold ?? 80 }}% 预警
            </span>
          </div>
        </div>
      </div>
      <a-empty v-else description="本月暂无预算，点击上方按钮添加～" />
    </a-spin>

    <!-- Add/Edit Modal -->
    <a-modal
      v-model:visible="modalVisible"
      :ok-loading="submitting"
      :ok-text="isEdit ? '更新' : '添加'"
      cancel-text="取消"
      :width="460"
      @before-ok="handleBeforeOk"
      unmount-on-close
    >
      <template #title>
        <div class="modal-title">
          <component :is="isEdit ? Pencil : Plus" :size="16" :stroke-width="2.2" />
          {{ isEdit ? '编辑预算' : '添加预算' }}
        </div>
      </template>
      <a-form :model="form" :rules="formRules" layout="vertical">
        <a-form-item label="分类" field="categoryId">
          <a-tree-select
            v-model="form.categoryId"
            :data="categories"
            :field-names="{ key: 'id', title: 'name', children: 'children' }"
            placeholder="请选择预算分类"
            allow-clear
          />
        </a-form-item>

        <a-form-item label="预算金额（元）" field="amount">
          <a-input-number
            v-model="form.amount"
            placeholder="0.00"
            :min="0"
            :precision="2"
            :step="1"
            style="width: 100%"
          >
            <template #prefix>¥</template>
          </a-input-number>
        </a-form-item>

        <a-form-item label="周期">
          <a-radio-group v-model="form.period" type="button">
            <a-radio v-for="opt in periodOptions" :key="opt.value" :value="opt.value">
              {{ opt.label }}
            </a-radio>
          </a-radio-group>
        </a-form-item>

        <div style="display: flex; gap: 12px">
          <a-form-item label="年份" style="flex: 1">
            <a-input-number v-model="form.year" :min="2020" :max="2030" style="width: 100%" />
          </a-form-item>
          <a-form-item v-if="form.period === 1" label="月份" style="flex: 1">
            <a-input-number v-model="form.month" :min="1" :max="12" style="width: 100%" />
          </a-form-item>
        </div>

        <a-form-item label="预警阈值（%）">
          <a-slider
            v-model="form.alertThreshold"
            :min="50"
            :max="100"
            :step="5"
            show-ticks
          />
          <div class="threshold-hint">
            使用超过 {{ form.alertThreshold }}% 时触发预警
          </div>
        </a-form-item>
      </a-form>
    </a-modal>
  </div>
</template>

<style scoped>
.budgets-page {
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

/* ── Month Selector ───────────────────────────── */
.month-selector {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  padding: 14px;
  margin-bottom: 20px;
}
.month-label {
  font-size: 18px;
  font-weight: 700;
  color: var(--color-text);
  min-width: 140px;
  text-align: center;
}

/* ── Summary Card ─────────────────────────────── */
.summary-card {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 24px 32px;
  margin-bottom: 24px;
  background: linear-gradient(135deg, #FFF8F0 0%, #FFE8D0 100%);
}
.summary-info {
  display: flex;
  gap: 40px;
}
.summary-row {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.summary-label {
  font-size: 13px;
  color: var(--color-text-light);
}
.summary-value {
  font-size: 22px;
  font-weight: 700;
}

/* ── Budget Grid ──────────────────────────────── */
.budget-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
}

.budget-card {
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 12px;
  transition: transform 0.2s, box-shadow 0.2s;
}
.budget-card:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-md);
}

.budget-card-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.budget-category {
  display: flex;
  align-items: center;
  gap: 8px;
}
.budget-category-name {
  font-size: 16px;
  font-weight: 600;
  color: var(--color-text);
}
.budget-card-actions {
  display: flex;
  gap: 2px;
}

.budget-amounts {
  display: flex;
  align-items: baseline;
}
.budget-spent {
  font-size: 22px;
  font-weight: 700;
  color: var(--color-primary);
}
.budget-total-label {
  font-size: 14px;
  color: var(--color-text-light);
  margin-left: 2px;
}

.budget-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.budget-pct-label {
  font-size: 12px;
  color: var(--color-text-secondary);
}
.budget-alert {
  font-size: 11px;
  color: var(--color-text-light);
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

/* ── Form ─────────────────────────────────────── */
.threshold-hint {
  font-size: 12px;
  color: var(--color-text-light);
  margin-top: 4px;
}
.modal-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

/* ── Responsive ───────────────────────────────── */
@media (max-width: 800px) {
  .budget-grid {
    grid-template-columns: 1fr;
  }
  .summary-info {
    flex-direction: column;
    gap: 12px;
  }
  .summary-card {
    flex-direction: column;
    gap: 16px;
    text-align: center;
  }
}
@media (max-width: 768px) {
  .page-heading {
    font-size: 18px;
  }
  .summary-card {
    padding: 16px;
  }
  .summary-value {
    font-size: 18px;
  }
  .budget-spent {
    font-size: 18px;
  }
  .month-label {
    font-size: 16px;
  }
  .budget-card {
    padding: 16px;
  }
}
</style>
