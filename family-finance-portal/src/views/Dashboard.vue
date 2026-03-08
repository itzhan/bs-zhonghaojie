<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getOverview, getTransactions, getUpcoming, getBudgets } from '@/api'
import {
  IconArrowRise,
  IconArrowFall,
  IconStorage,
  IconCalendar,
  IconRight,
} from '@arco-design/web-vue/es/icon'
import { HandCoins, Wallet, ChartColumn, CalendarDays } from 'lucide-vue-next'

const router = useRouter()

/* ── State ────────────────────────────────────── */
const loading = ref(true)

const overview = ref({
  monthIncome: 0,
  monthExpense: 0,
  totalAssets: 0,
  budgetUsed: 0,
  budgetTotal: 0,
})
const recentTransactions = ref<any[]>([])
const budgets = ref<any[]>([])
const upcomingSchedules = ref<any[]>([])

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

function budgetPercent(used: number, total: number) {
  if (!total) return 0
  return Math.min(Math.round((used / total) * 100), 100)
}

function formatDate(str: string) {
  if (!str) return ''
  const d = new Date(str)
  return `${d.getMonth() + 1}月${d.getDate()}日`
}

function transactionColor(type: number) {
  if (type === 2) return '#52C41A'   // 收入
  if (type === 1) return '#F5222D'   // 支出
  return '#4CACBC'                   // 转账
}

function transactionSign(type: number) {
  if (type === 2) return '+'   // 收入
  if (type === 1) return '-'   // 支出
  return ''
}

/* ── Data Loading ─────────────────────────────── */
async function loadData() {
  loading.value = true
  try {
    const [overviewRes, txRes, upRes, budgetRes]: any[] = await Promise.all([
      getOverview(),
      getTransactions({ page: 1, size: 5 }),
      getUpcoming(),
      getBudgets({ page: 1, size: 5 }),
    ])

    if (overviewRes.code === 200) {
      const od = overviewRes.data || {}
      // Calculate budget summary from budgets array if available
      const budgetList = od.budgets || []
      const budgetUsed = budgetList.reduce((s: number, b: any) => s + (b.usedAmount || 0), 0)
      const budgetTotal = budgetList.reduce((s: number, b: any) => s + (b.amount || 0), 0)
      overview.value = {
        monthIncome: Number(od.monthIncome) || 0,
        monthExpense: Number(od.monthExpense) || 0,
        totalAssets: Number(od.totalAssets) || 0,
        budgetUsed,
        budgetTotal,
      }
    }
    if (txRes.code === 200) {
      recentTransactions.value = txRes.data?.records || txRes.data || []
    }
    if (upRes.code === 200) {
      upcomingSchedules.value = upRes.data || []
    }
    if (budgetRes.code === 200) {
      budgets.value = (budgetRes.data?.records || budgetRes.data || []).slice(0, 4)
    }
  } catch {
    /* handled by interceptor */
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
</script>

<template>
  <div class="dashboard">
    <!-- Greeting -->
    <div class="greeting-section">
      <h2 class="greeting-text">
        <HandCoins :size="22" class="heading-icon" />
        欢迎回来！
      </h2>
      <p class="greeting-sub">今天也要好好管理财务哦～</p>
    </div>

    <!-- Overview Cards -->
    <div class="overview-grid">
      <div class="overview-card overview-card--income">
        <div class="overview-icon">
          <icon-arrow-rise />
        </div>
        <div class="overview-info">
          <span class="overview-label">本月收入</span>
          <a-statistic
            :value="Number(yuan(overview.monthIncome))"
            :precision="2"
            prefix="¥"
            :value-style="{ color: '#52C41A', fontSize: '24px', fontWeight: 700 }"
          />
        </div>
      </div>

      <div class="overview-card overview-card--expense">
        <div class="overview-icon overview-icon--expense">
          <icon-arrow-fall />
        </div>
        <div class="overview-info">
          <span class="overview-label">本月支出</span>
          <a-statistic
            :value="Number(yuan(overview.monthExpense))"
            :precision="2"
            prefix="¥"
            :value-style="{ color: '#F5222D', fontSize: '24px', fontWeight: 700 }"
          />
        </div>
      </div>

      <div class="overview-card overview-card--assets">
        <div class="overview-icon overview-icon--assets">
          <icon-storage />
        </div>
        <div class="overview-info">
          <span class="overview-label">总资产</span>
          <a-statistic
            :value="Number(yuan(overview.totalAssets))"
            :precision="2"
            prefix="¥"
            :value-style="{ color: '#FF8C42', fontSize: '24px', fontWeight: 700 }"
          />
        </div>
      </div>

      <div class="overview-card overview-card--budget">
        <div class="overview-icon overview-icon--budget">
          <icon-calendar />
        </div>
        <div class="overview-info">
          <span class="overview-label">预算使用</span>
          <div class="budget-quick">
            <span class="budget-pct">
              {{ budgetPercent(overview.budgetUsed, overview.budgetTotal) }}%
            </span>
            <span class="budget-detail">
              ¥{{ yuan(overview.budgetUsed) }} / ¥{{ yuan(overview.budgetTotal) }}
            </span>
          </div>
        </div>
      </div>
    </div>

    <!-- Two-column section -->
    <div class="content-grid">
      <!-- Recent Transactions -->
      <div class="warm-card section-card">
        <div class="section-header">
          <h3 class="section-title">
            <Wallet :size="17" class="section-title-icon" />
            最近交易
          </h3>
          <a-link @click="router.push('/transactions')">
            查看全部 <icon-right />
          </a-link>
        </div>
        <a-spin :loading="loading" style="width: 100%">
          <div v-if="recentTransactions.length" class="tx-list">
            <div
              v-for="tx in recentTransactions"
              :key="tx.id"
              class="tx-item"
            >
              <div class="tx-left">
                <div class="tx-category">{{ tx.categoryName || '未分类' }}</div>
                <div class="tx-desc">{{ tx.description || '—' }}</div>
              </div>
              <div class="tx-right">
                <span class="tx-amount" :style="{ color: transactionColor(tx.type) }">
                  {{ transactionSign(tx.type) }}¥{{ yuan(tx.amount) }}
                </span>
                <span class="tx-date">{{ formatDate(tx.transactionDate) }}</span>
              </div>
            </div>
          </div>
          <a-empty v-else description="暂无交易记录" />
        </a-spin>
      </div>

      <!-- Right column -->
      <div class="right-column">
        <!-- Budget Progress -->
        <div class="warm-card section-card">
          <div class="section-header">
            <h3 class="section-title">
              <ChartColumn :size="17" class="section-title-icon" />
              预算进度
            </h3>
            <a-link @click="router.push('/budgets')">
              管理 <icon-right />
            </a-link>
          </div>
          <div v-if="budgets.length" class="budget-list">
            <div v-for="b in budgets" :key="b.id" class="budget-item">
              <div class="budget-top">
                <span class="budget-name">{{ b.categoryName || '总预算' }}</span>
                <span class="budget-vals">
                  ¥{{ yuan(b.usedAmount || 0) }} / ¥{{ yuan(b.amount) }}
                </span>
              </div>
              <a-progress
                :percent="budgetPercent(b.usedAmount || 0, b.amount)"
                :color="budgetPercent(b.usedAmount || 0, b.amount) > 90 ? '#F5222D' : '#FF8C42'"
                track-color="#FFF0DE"
                :stroke-width="8"
                :show-text="false"
                style="border-radius: 4px"
              />
            </div>
          </div>
          <a-empty v-else description="暂无预算" />
        </div>

        <!-- Upcoming Schedules -->
        <div class="warm-card section-card">
          <div class="section-header">
            <h3 class="section-title">
              <CalendarDays :size="17" class="section-title-icon" />
              日程提醒
            </h3>
            <a-link @click="router.push('/schedules')">
              查看全部 <icon-right />
            </a-link>
          </div>
          <div v-if="upcomingSchedules.length" class="schedule-list">
            <div v-for="s in upcomingSchedules.slice(0, 4)" :key="s.id" class="schedule-item">
              <div class="schedule-dot" />
              <div class="schedule-info">
                <span class="schedule-title">{{ s.title }}</span>
                <span class="schedule-date">{{ formatDate(s.remindDate || s.dueDate) }}</span>
              </div>
            </div>
          </div>
          <a-empty v-else description="近期无日程" />
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.dashboard {
  max-width: 1200px;
  margin: 0 auto;
}

/* ── Greeting ──────────────────────────────────── */
.greeting-section {
  margin-bottom: 24px;
}
.greeting-text {
  font-size: 22px;
  font-weight: 700;
  color: var(--color-text);
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.heading-icon {
  color: var(--color-primary);
}
.greeting-sub {
  font-size: 14px;
  color: var(--color-text-light);
  margin-top: 4px;
}

/* ── Overview Grid ─────────────────────────────── */
.overview-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  margin-bottom: 24px;
}
.overview-card {
  background: #fff;
  border-radius: var(--radius-md);
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  border: 1px solid var(--color-border);
  box-shadow: var(--shadow-sm);
  transition: transform 0.2s, box-shadow 0.2s;
}
.overview-card:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-md);
}
.overview-icon {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 22px;
  flex-shrink: 0;
  background: linear-gradient(135deg, #E8FFF0, #C6F6D5);
  color: #52C41A;
}
.overview-icon--expense {
  background: linear-gradient(135deg, #FFF0F0, #FFD6D6);
  color: #F5222D;
}
.overview-icon--assets {
  background: linear-gradient(135deg, #FFF4E8, #FFD4B0);
  color: #FF8C42;
}
.overview-icon--budget {
  background: linear-gradient(135deg, #E8F8FA, #C4E8EF);
  color: #4CACBC;
}
.overview-info {
  flex: 1;
  min-width: 0;
}
.overview-label {
  font-size: 13px;
  color: var(--color-text-light);
  display: block;
  margin-bottom: 4px;
}

.budget-quick {
  display: flex;
  flex-direction: column;
}
.budget-pct {
  font-size: 24px;
  font-weight: 700;
  color: #4CACBC;
}
.budget-detail {
  font-size: 12px;
  color: var(--color-text-light);
}

/* ── Content Grid ──────────────────────────────── */
.content-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}
.right-column {
  display: flex;
  flex-direction: column;
  gap: 20px;
}
.section-card {
  padding: 20px 24px;
}
.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}
.section-title {
  font-size: 16px;
  font-weight: 600;
  color: var(--color-text);
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.section-title-icon {
  color: var(--color-primary);
}
.section-header :deep(.arco-link) {
  font-size: 13px;
  color: var(--color-primary) !important;
}

/* ── Transaction List ──────────────────────────── */
.tx-list {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.tx-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 0;
  border-bottom: 1px solid var(--color-border);
}
.tx-item:last-child {
  border-bottom: none;
}
.tx-category {
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text);
}
.tx-desc {
  font-size: 12px;
  color: var(--color-text-light);
  margin-top: 2px;
}
.tx-right {
  text-align: right;
}
.tx-amount {
  font-size: 16px;
  font-weight: 600;
  display: block;
}
.tx-date {
  font-size: 12px;
  color: var(--color-text-light);
}

/* ── Budget List ───────────────────────────────── */
.budget-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.budget-top {
  display: flex;
  justify-content: space-between;
  margin-bottom: 6px;
}
.budget-name {
  font-size: 13px;
  font-weight: 500;
  color: var(--color-text);
}
.budget-vals {
  font-size: 12px;
  color: var(--color-text-light);
}

/* ── Schedule List ─────────────────────────────── */
.schedule-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.schedule-item {
  display: flex;
  align-items: center;
  gap: 12px;
}
.schedule-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--color-primary);
  flex-shrink: 0;
}
.schedule-info {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex: 1;
}
.schedule-title {
  font-size: 14px;
  color: var(--color-text);
}
.schedule-date {
  font-size: 12px;
  color: var(--color-text-light);
}

/* ── Responsive ────────────────────────────────── */
@media (max-width: 1024px) {
  .overview-grid {
    grid-template-columns: repeat(2, 1fr);
  }
  .content-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 768px) {
  .greeting-text {
    font-size: 18px;
  }
  .greeting-sub {
    font-size: 13px;
  }
  .overview-grid {
    grid-template-columns: repeat(2, 1fr);
    gap: 10px;
  }
  .overview-card {
    padding: 14px;
    gap: 10px;
  }
  .overview-icon {
    width: 38px;
    height: 38px;
    font-size: 18px;
    border-radius: 10px;
  }
  .overview-card :deep(.arco-statistic-value) {
    font-size: 18px !important;
  }
  .budget-pct {
    font-size: 18px;
  }
  .content-grid {
    grid-template-columns: 1fr;
    gap: 14px;
  }
  .section-card {
    padding: 16px;
  }
}
</style>
