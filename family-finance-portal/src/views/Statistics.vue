<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
import * as echarts from 'echarts'
import { getTrend, getExpenseByCategory, getOverview } from '@/api'
import { ChartColumn, ChartColumnIncreasing, ChartColumnDecreasing, Gem } from 'lucide-vue-next'

/* ── State ────────────────────────────────────── */
const loading = ref(false)

// Default: this month
const now = new Date()
const firstDay = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`
const lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0)
const lastDayStr = `${lastDay.getFullYear()}-${String(lastDay.getMonth() + 1).padStart(2, '0')}-${String(lastDay.getDate()).padStart(2, '0')}`

const dateRange = ref<string[]>([firstDay, lastDayStr])

const overview = ref({
  monthIncome: 0,
  monthExpense: 0,
  totalAssets: 0,
})

/* ── Chart Refs ───────────────────────────────── */
const trendChartRef = ref<HTMLDivElement | null>(null)
const pieChartRef = ref<HTMLDivElement | null>(null)
let trendChart: echarts.ECharts | null = null
let pieChart: echarts.ECharts | null = null

/* ── Helpers ──────────────────────────────────── */
function yuan(cents: number) {
  return (cents / 100).toFixed(2)
}

/* ── Data Loading ─────────────────────────────── */
async function loadData() {
  loading.value = true
  const [start, end] = dateRange.value
  if (!start || !end) {
    loading.value = false
    return
  }
  try {
    const [trendRes, catRes, overviewRes]: any[] = await Promise.all([
      getTrend(start, end),
      getExpenseByCategory(start, end),
      getOverview(),
    ])

    if (overviewRes.code === 200) {
      const od = overviewRes.data || {}
      overview.value = {
        monthIncome: Number(od.monthIncome) || 0,
        monthExpense: Number(od.monthExpense) || 0,
        totalAssets: Number(od.totalAssets) || 0,
      }
    }

    // Render trend chart
    if (trendRes.code === 200 && trendChart) {
      const data = trendRes.data || []
      const dates = data.map((d: any) => d.date)
      const incomes = data.map((d: any) => Number(yuan(d.income || 0)))
      const expenses = data.map((d: any) => Number(yuan(d.expense || 0)))

      trendChart.setOption({
        tooltip: {
          trigger: 'axis',
          backgroundColor: 'rgba(255,255,255,0.96)',
          borderColor: '#F0E6DA',
          textStyle: { color: '#333' },
        },
        legend: {
          data: ['收入', '支出'],
          top: 8,
          textStyle: { color: '#666' },
        },
        grid: { top: 48, left: 60, right: 20, bottom: 32 },
        xAxis: {
          type: 'category',
          data: dates,
          axisLine: { lineStyle: { color: '#F0E6DA' } },
          axisLabel: { color: '#999', fontSize: 11 },
        },
        yAxis: {
          type: 'value',
          axisLine: { show: false },
          splitLine: { lineStyle: { color: '#F8F0E6', type: 'dashed' } },
          axisLabel: {
            color: '#999',
            formatter: (v: number) => `¥${v}`,
          },
        },
        series: [
          {
            name: '收入',
            type: 'line',
            data: incomes,
            smooth: true,
            symbol: 'circle',
            symbolSize: 6,
            itemStyle: { color: '#52C41A' },
            lineStyle: { width: 3 },
            areaStyle: {
              color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: 'rgba(82,196,26,0.25)' },
                { offset: 1, color: 'rgba(82,196,26,0.02)' },
              ]),
            },
          },
          {
            name: '支出',
            type: 'line',
            data: expenses,
            smooth: true,
            symbol: 'circle',
            symbolSize: 6,
            itemStyle: { color: '#FF8C42' },
            lineStyle: { width: 3 },
            areaStyle: {
              color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: 'rgba(255,140,66,0.25)' },
                { offset: 1, color: 'rgba(255,140,66,0.02)' },
              ]),
            },
          },
        ],
      })
    }

    // Render pie chart
    if (catRes.code === 200 && pieChart) {
      const catData = (catRes.data || []).map((c: any) => ({
        name: c.categoryName || c.name,
        value: Number(yuan(c.amount || c.total || 0)),
      }))

      const warmColors = [
        '#FF8C42', '#4CACBC', '#FFB07A', '#7FC8D4', '#E07030',
        '#3A8F9E', '#FFD4B0', '#C4E8EF', '#F5A623', '#6BC5D2',
      ]

      pieChart.setOption({
        tooltip: {
          trigger: 'item',
          backgroundColor: 'rgba(255,255,255,0.96)',
          borderColor: '#F0E6DA',
          textStyle: { color: '#333' },
          formatter: '{b}: ¥{c} ({d}%)',
        },
        legend: {
          orient: 'vertical',
          right: 20,
          top: 'center',
          textStyle: { color: '#666', fontSize: 13 },
        },
        series: [
          {
            type: 'pie',
            radius: ['45%', '72%'],
            center: ['40%', '50%'],
            avoidLabelOverlap: true,
            itemStyle: {
              borderRadius: 8,
              borderColor: '#fff',
              borderWidth: 3,
            },
            label: {
              show: false,
            },
            emphasis: {
              label: {
                show: true,
                fontSize: 14,
                fontWeight: 'bold',
              },
              itemStyle: {
                shadowBlur: 10,
                shadowOffsetX: 0,
                shadowColor: 'rgba(0,0,0,0.15)',
              },
            },
            data: catData,
            color: warmColors,
          },
        ],
      })
    }
  } catch {
    /* handled */
  } finally {
    loading.value = false
  }
}

function handleResize() {
  trendChart?.resize()
  pieChart?.resize()
}

onMounted(async () => {
  await nextTick()
  if (trendChartRef.value) {
    trendChart = echarts.init(trendChartRef.value)
  }
  if (pieChartRef.value) {
    pieChart = echarts.init(pieChartRef.value)
  }
  window.addEventListener('resize', handleResize)
  loadData()
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  trendChart?.dispose()
  pieChart?.dispose()
})

watch(dateRange, () => {
  if (dateRange.value?.length === 2) loadData()
})
</script>

<template>
  <div class="statistics-page">
    <!-- Header -->
    <div class="page-header">
      <h2 class="page-heading">
        <ChartColumn :size="20" class="heading-icon" />
        统计报表
      </h2>
      <a-range-picker
        v-model="dateRange"
        style="width: 280px"
        allow-clear
      />
    </div>

    <!-- Summary Cards -->
    <div class="summary-grid">
      <div class="summary-card">
        <div class="summary-icon summary-icon--income">
          <ChartColumnIncreasing :size="26" :stroke-width="2.2" />
        </div>
        <div class="summary-info">
          <span class="summary-label">本月收入</span>
          <span class="summary-value" style="color: #52C41A">
            ¥{{ yuan(overview.monthIncome) }}
          </span>
        </div>
      </div>
      <div class="summary-card">
        <div class="summary-icon summary-icon--expense">
          <ChartColumnDecreasing :size="26" :stroke-width="2.2" />
        </div>
        <div class="summary-info">
          <span class="summary-label">本月支出</span>
          <span class="summary-value" style="color: #F5222D">
            ¥{{ yuan(overview.monthExpense) }}
          </span>
        </div>
      </div>
      <div class="summary-card">
        <div class="summary-icon summary-icon--net">
          <Gem :size="26" :stroke-width="2.2" />
        </div>
        <div class="summary-info">
          <span class="summary-label">本月结余</span>
          <span
            class="summary-value"
            :style="{
              color: overview.monthIncome - overview.monthExpense >= 0 ? '#FF8C42' : '#F5222D',
            }"
          >
            ¥{{ yuan(overview.monthIncome - overview.monthExpense) }}
          </span>
        </div>
      </div>
    </div>

    <!-- Charts -->
    <a-spin :loading="loading" style="width: 100%">
      <div class="charts-grid">
        <!-- Trend Chart -->
        <div class="warm-card chart-card">
          <h3 class="chart-title">收支趋势</h3>
          <div ref="trendChartRef" class="chart-container" />
        </div>

        <!-- Pie Chart -->
        <div class="warm-card chart-card">
          <h3 class="chart-title">支出分类占比</h3>
          <div ref="pieChartRef" class="chart-container" />
        </div>
      </div>
    </a-spin>
  </div>
</template>

<style scoped>
.statistics-page {
  max-width: 1200px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 24px;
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

/* ── Summary Cards ─────────────────────────────── */
.summary-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-bottom: 24px;
}
.summary-card {
  background: #fff;
  border-radius: var(--radius-md);
  padding: 20px 24px;
  display: flex;
  align-items: center;
  gap: 16px;
  border: 1px solid var(--color-border);
  box-shadow: var(--shadow-sm);
  transition: transform 0.2s, box-shadow 0.2s;
}
.summary-card:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-md);
}
.summary-icon {
  font-size: 32px;
  width: 56px;
  height: 56px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.summary-icon--income {
  background: linear-gradient(135deg, #E8FFF0, #C6F6D5);
}
.summary-icon--expense {
  background: linear-gradient(135deg, #FFF0F0, #FFD6D6);
}
.summary-icon--net {
  background: linear-gradient(135deg, #FFF4E8, #FFD4B0);
}
.summary-label {
  font-size: 13px;
  color: var(--color-text-light);
  display: block;
  margin-bottom: 4px;
}
.summary-value {
  font-size: 24px;
  font-weight: 700;
}

/* ── Charts Grid ───────────────────────────────── */
.charts-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}
.chart-card {
  padding: 20px 24px;
}
.chart-title {
  font-size: 16px;
  font-weight: 600;
  color: var(--color-text);
  margin-bottom: 12px;
}
.chart-container {
  width: 100%;
  height: 360px;
}

/* ── Responsive ────────────────────────────────── */
@media (max-width: 900px) {
  .summary-grid {
    grid-template-columns: 1fr;
  }
  .charts-grid {
    grid-template-columns: 1fr;
  }
}
@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }
  .page-header :deep(.arco-picker) {
    width: 100% !important;
  }
  .page-heading {
    font-size: 18px;
  }
  .summary-card {
    padding: 14px 16px;
  }
  .summary-icon {
    width: 44px;
    height: 44px;
    font-size: 24px;
    border-radius: 12px;
  }
  .summary-value {
    font-size: 18px;
  }
  .chart-container {
    height: 280px;
  }
  .chart-card {
    padding: 14px 16px;
  }
}
</style>
