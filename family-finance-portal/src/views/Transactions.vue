<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { useWindowSize } from '@vueuse/core'
import { Message } from '@arco-design/web-vue'
import {
  getTransactions,
  createTransaction,
  getAccounts,
  getCategoryTree,
  getTags,
} from '@/api'
import {
  IconPlus,
  IconArrowRise,
  IconArrowFall,
  IconSwap,
} from '@arco-design/web-vue/es/icon'
import { Wallet, Pencil } from 'lucide-vue-next'

const { width: winWidth } = useWindowSize()
const drawerWidth = computed(() => winWidth.value <= 768 ? '100%' : 420)

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const drawerVisible = ref(false)
const submitting = ref(false)

const list = ref<any[]>([])
const total = ref(0)
const page = ref(1)
const pageSize = ref(10)

const accounts = ref<any[]>([])
const allCategories = ref<any[]>([])
const tags = ref<any[]>([])

/* ── Type Mapping (backend uses integers: 1=支出, 2=收入, 3=转账) ── */
const TYPE_EXPENSE = 1
const TYPE_INCOME = 2
const TYPE_TRANSFER = 3

/* ── Filters ──────────────────────────────────── */
const filters = reactive({
  type: 0 as number,
  keyword: '',
  dateRange: [] as string[],
})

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

/* ── Filtered category tree based on form type ── */
const categoryTree = computed(() => {
  if (!allCategories.value.length) return []
  // 转账不需要分类
  if (form.type === TYPE_TRANSFER) return []
  const filtered = allCategories.value.filter((c: any) => c.type === form.type)
  return stripIcon(filtered)
})

const categoryNameMap = computed<Record<number, string>>(() => {
  const map: Record<number, string> = {}
  const stack = [...allCategories.value]
  while (stack.length) {
    const node = stack.pop()
    if (!node) continue
    if (node.id != null && node.name) {
      map[Number(node.id)] = node.name
    }
    if (Array.isArray(node.children) && node.children.length) {
      stack.push(...node.children)
    }
  }
  return map
})

/* ── Form ─────────────────────────────────────── */
const defaultForm = () => ({
  type: TYPE_EXPENSE as number,
  accountId: undefined as number | undefined,
  categoryId: undefined as number | undefined,
  amount: '' as string | number,
  description: '',
  transactionDate: '',
  tagIds: [] as number[],
})
const form = reactive(defaultForm())

const formRules = {
  type: [{ required: true, message: '请选择类型' }],
  accountId: [{ required: true, message: '请选择账户' }],
  amount: [{ required: true, message: '请输入金额' }],
  transactionDate: [{ required: true, message: '请选择日期' }],
}

/* ── Computed ─────────────────────────────────── */
const typeOptions = [
  { label: '全部', value: 0 },
  { label: '支出', value: TYPE_EXPENSE },
  { label: '收入', value: TYPE_INCOME },
  { label: '转账', value: TYPE_TRANSFER },
]

const typeColors: Record<number, string> = {
  [TYPE_INCOME]: '#52C41A',
  [TYPE_EXPENSE]: '#F5222D',
  [TYPE_TRANSFER]: '#4CACBC',
}
const typeIcons: Record<number, any> = {
  [TYPE_INCOME]: IconArrowRise,
  [TYPE_EXPENSE]: IconArrowFall,
  [TYPE_TRANSFER]: IconSwap,
}
const typeLabels: Record<number, string> = {
  [TYPE_INCOME]: '收入',
  [TYPE_EXPENSE]: '支出',
  [TYPE_TRANSFER]: '转账',
}

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

function formatDate(str: string) {
  if (!str) return ''
  return str.substring(0, 10)
}

function getCategoryName(tx: any) {
  if (tx.categoryName) return tx.categoryName
  const id = Number(tx.categoryId)
  return categoryNameMap.value[id] || '未分类'
}

/* ── API ──────────────────────────────────────── */
async function loadList() {
  loading.value = true
  try {
    const params: Record<string, any> = {
      page: page.value,
      size: pageSize.value,
    }
    if (filters.type) params.type = filters.type
    if (filters.keyword) params.keyword = filters.keyword
    if (filters.dateRange?.length === 2) {
      params.startDate = filters.dateRange[0]
      params.endDate = filters.dateRange[1]
    }
    const res: any = await getTransactions(params)
    if (res.code === 200) {
      list.value = res.data?.records || res.data || []
      total.value = res.data?.total || list.value.length
    }
  } catch {
    /* handled */
  } finally {
    loading.value = false
  }
}

async function loadOptions() {
  try {
    const [accRes, catRes, tagRes]: any[] = await Promise.all([
      getAccounts(),
      getCategoryTree(),
      getTags(),
    ])
    if (accRes.code === 200) accounts.value = accRes.data || []
    if (catRes.code === 200) allCategories.value = catRes.data || []
    if (tagRes.code === 200) tags.value = tagRes.data || []
  } catch {
    /* handled */
  }
}

async function handleSubmit() {
  submitting.value = true
  try {
    const amountCents = Math.round(Number(form.amount) * 100)
    const payload = {
      ...form,
      amount: amountCents,
    }
    const res: any = await createTransaction(payload)
    if (res.code === 200) {
      Message.success('记账成功！')
      drawerVisible.value = false
      Object.assign(form, defaultForm())
      await Promise.all([loadList(), loadOptions()])
    } else {
      Message.error(res.message || '记账失败')
    }
  } catch {
    /* handled */
  } finally {
    submitting.value = false
  }
}

function onPageChange(p: number) {
  page.value = p
  loadList()
}

function onSearch() {
  page.value = 1
  loadList()
}

function openDrawer() {
  Object.assign(form, defaultForm())
  drawerVisible.value = true
}

onMounted(() => {
  loadList()
  loadOptions()
})
</script>

<template>
  <div class="transactions-page">
    <!-- Header bar -->
    <div class="page-header">
      <h2 class="page-heading">
        <Wallet :size="20" class="heading-icon" />
        记账
      </h2>
      <a-button type="primary" @click="openDrawer" size="large">
        <template #icon><icon-plus /></template>
        记一笔
      </a-button>
    </div>

    <!-- Filters -->
    <div class="warm-card filter-bar">
      <a-radio-group
        v-model="filters.type"
        type="button"
        @change="onSearch"
        class="type-filter"
      >
        <a-radio v-for="opt in typeOptions" :key="opt.value" :value="opt.value">
          {{ opt.label }}
        </a-radio>
      </a-radio-group>

      <a-range-picker
        v-model="filters.dateRange"
        style="width: 260px"
        @change="onSearch"
        allow-clear
        placeholder="['开始日期','结束日期']"
      />

      <a-input-search
        v-model="filters.keyword"
        placeholder="搜索描述..."
        style="width: 200px"
        @search="onSearch"
        @press-enter="onSearch"
        allow-clear
      />
    </div>

    <!-- Transaction List -->
    <a-spin :loading="loading" style="width: 100%">
      <div v-if="list.length" class="tx-grid">
        <div v-for="tx in list" :key="tx.id" class="tx-card warm-card">
          <div class="tx-card-left">
            <div
              class="tx-type-badge"
              :style="{
                background: typeColors[tx.type] + '15',
                color: typeColors[tx.type],
              }"
            >
              <component :is="typeIcons[tx.type]" />
              <span>{{ typeLabels[tx.type] || tx.type }}</span>
            </div>
            <div class="tx-card-info">
              <span class="tx-card-category">{{ getCategoryName(tx) }}</span>
              <span class="tx-card-desc">{{ tx.description || '—' }}</span>
            </div>
          </div>
          <div class="tx-card-right">
            <span class="tx-card-amount" :style="{ color: typeColors[tx.type] || '#999' }">
              {{ tx.type === TYPE_INCOME ? '+' : tx.type === TYPE_EXPENSE ? '-' : '' }}¥{{ yuan(tx.amount) }}
            </span>
            <span class="tx-card-date">{{ formatDate(tx.transactionDate) }}</span>
            <div v-if="tx.accountName" class="tx-card-account">
              <a-tag size="small" color="orangered">{{ tx.accountName }}</a-tag>
            </div>
          </div>
        </div>
      </div>
      <a-empty v-else description="暂无交易记录，开始记一笔吧～" />
    </a-spin>

    <!-- Pagination -->
    <div v-if="total > pageSize" class="pagination-wrap">
      <a-pagination
        :current="page"
        :total="total"
        :page-size="pageSize"
        @change="onPageChange"
        show-total
      />
    </div>

    <!-- Add Drawer -->
    <a-drawer
      :visible="drawerVisible"
      :width="drawerWidth"
      @cancel="drawerVisible = false"
      :footer="false"
      unmount-on-close
    >
      <template #title>
        <div class="drawer-title">
          <Pencil :size="16" :stroke-width="2.2" />
          记一笔
        </div>
      </template>
      <a-form
        :model="form"
        :rules="formRules"
        layout="vertical"
        @submit-success="handleSubmit"
      >
        <!-- Type -->
        <a-form-item label="类型" field="type">
          <a-radio-group v-model="form.type" type="button">
            <a-radio :value="TYPE_EXPENSE">
              <icon-arrow-fall style="color: #F5222D" /> 支出
            </a-radio>
            <a-radio :value="TYPE_INCOME">
              <icon-arrow-rise style="color: #52C41A" /> 收入
            </a-radio>
            <a-radio :value="TYPE_TRANSFER">
              <icon-swap style="color: #4CACBC" /> 转账
            </a-radio>
          </a-radio-group>
        </a-form-item>

        <!-- Account -->
        <a-form-item label="账户" field="accountId">
          <a-select v-model="form.accountId" placeholder="请选择账户" allow-clear>
            <a-option
              v-for="acc in accounts"
              :key="acc.id"
              :value="acc.id"
              :label="acc.name"
            />
          </a-select>
        </a-form-item>

        <!-- Category -->
        <a-form-item label="分类" field="categoryId">
          <a-tree-select
            v-model="form.categoryId"
            :data="categoryTree"
            :field-names="{ key: 'id', title: 'name', children: 'children' }"
            placeholder="请选择分类"
            allow-clear
          />
        </a-form-item>

        <!-- Amount -->
        <a-form-item label="金额（元）" field="amount">
          <a-input-number
            v-model="form.amount"
            placeholder="0.00"
            :min="0"
            :precision="2"
            :step="0.01"
            size="large"
            style="width: 100%"
          >
            <template #prefix>¥</template>
          </a-input-number>
        </a-form-item>

        <!-- Date -->
        <a-form-item label="日期" field="transactionDate">
          <a-date-picker
            v-model="form.transactionDate"
            style="width: 100%"
            placeholder="选择日期"
          />
        </a-form-item>

        <!-- Tags -->
        <a-form-item label="标签">
          <a-select
            v-model="form.tagIds"
            placeholder="选择标签（可多选）"
            multiple
            allow-clear
          >
            <a-option
              v-for="tag in tags"
              :key="tag.id"
              :value="tag.id"
              :label="tag.name"
            />
          </a-select>
        </a-form-item>

        <!-- Description -->
        <a-form-item label="备注">
          <a-textarea
            v-model="form.description"
            placeholder="记录一下花在哪了..."
            :max-length="200"
            show-word-limit
            :auto-size="{ minRows: 2, maxRows: 4 }"
          />
        </a-form-item>

        <a-form-item>
          <a-button
            type="primary"
            html-type="submit"
            long
            size="large"
            :loading="submitting"
          >
            {{ submitting ? '保存中...' : '保存' }}
          </a-button>
        </a-form-item>
      </a-form>
    </a-drawer>
  </div>
</template>

<style scoped>
.transactions-page {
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

/* ── Filter Bar ────────────────────────────────── */
.filter-bar {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-wrap: wrap;
  margin-bottom: 20px;
  padding: 16px 20px;
}
.type-filter :deep(.arco-radio-button) {
  border-radius: 8px !important;
}
.type-filter :deep(.arco-radio-button-checked) {
  background: var(--color-primary) !important;
  color: #fff !important;
}

/* ── Transaction Cards Grid ────────────────────── */
.tx-grid {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.tx-card {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  cursor: default;
  transition: transform 0.15s, box-shadow 0.15s;
}
.tx-card:hover {
  transform: translateX(4px);
  box-shadow: var(--shadow-md);
}
.tx-card-left {
  display: flex;
  align-items: center;
  gap: 14px;
}
.tx-type-badge {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  font-weight: 600;
  padding: 4px 10px;
  border-radius: 20px;
}
.tx-card-category {
  font-size: 15px;
  font-weight: 500;
  color: var(--color-text);
  display: block;
}
.tx-card-desc {
  font-size: 12px;
  color: var(--color-text-light);
  margin-top: 2px;
  display: block;
}
.tx-card-right {
  text-align: right;
}
.tx-card-amount {
  font-size: 18px;
  font-weight: 700;
  display: block;
}
.tx-card-date {
  font-size: 12px;
  color: var(--color-text-light);
  display: block;
  margin-top: 2px;
}
.tx-card-account {
  margin-top: 4px;
}

/* ── Pagination ────────────────────────────────── */
.pagination-wrap {
  display: flex;
  justify-content: center;
  margin-top: 24px;
}
.drawer-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

/* ── Responsive ────────────────────────────────── */
@media (max-width: 768px) {
  .filter-bar {
    flex-direction: column;
    align-items: stretch;
    gap: 10px;
    padding: 12px 14px;
  }
  .filter-bar :deep(.arco-picker),
  .filter-bar :deep(.arco-input-search) {
    width: 100% !important;
  }
  .tx-card {
    padding: 12px 14px;
  }
  .tx-card-left {
    gap: 10px;
  }
  .tx-card-amount {
    font-size: 16px;
  }
  .page-heading {
    font-size: 18px;
  }
}
</style>
