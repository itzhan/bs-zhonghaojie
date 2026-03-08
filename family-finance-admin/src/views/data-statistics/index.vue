<script setup lang="ts">
import { onMounted, onUnmounted, ref, nextTick } from 'vue';
import { NCard, NGi, NGrid, NSpace, NStatistic } from 'naive-ui';
import { Icon } from '@iconify/vue';
import * as echarts from 'echarts';
import { fetchAdminOverview, fetchTrend, fetchExpenseByCategory } from '@/service/api';

defineOptions({ name: 'DataStatistics' });

/* ============ state ============ */
const loading = ref(false);
const overview = ref<any>({});

/* ============ chart refs ============ */
const trendChartRef = ref<HTMLDivElement | null>(null);
const pieChartRef = ref<HTMLDivElement | null>(null);
let trendChart: echarts.ECharts | null = null;
let pieChart: echarts.ECharts | null = null;

/* ============ card definitions ============ */
const overviewCards = [
  { key: 'totalUsers', label: '总用户数', icon: 'lucide:users', color: '#6366f1' },
  { key: 'totalFamilies', label: '总家庭数', icon: 'lucide:house', color: '#f59e0b' },
  { key: 'totalTransactions', label: '总交易记录', icon: 'lucide:file-text', color: '#10b981' },
  { key: 'pendingAudit', label: '待审核交易', icon: 'lucide:hourglass', color: '#ef4444' },
  { key: 'totalSavingsGoals', label: '储蓄目标数', icon: 'lucide:target', color: '#8b5cf6' }
];

const financeCards = [
  { key: 'totalIncome', label: '累计总收入(元)', isAmount: true, color: '#10b981' },
  { key: 'totalExpense', label: '累计总支出(元)', isAmount: true, color: '#ef4444' },
  { key: 'totalAssets', label: '总资产(元)', isAmount: true, color: '#f59e0b' }
];

/* ============ methods ============ */
function getValue(key: string) {
  return overview.value[key] ?? 0;
}

function formatAmount(val: number) {
  return (val / 100).toFixed(2);
}

function yuan(cents: number) {
  return Number((cents / 100).toFixed(2));
}

function handleResize() {
  trendChart?.resize();
  pieChart?.resize();
}

async function fetchData() {
  loading.value = true;
  try {
    // Fetch overview data
    const { data: res, error } = (await fetchAdminOverview()) as any;
    if (!error) {
      overview.value = res || {};
    }

    // Date range: current month
    const now = new Date();
    const startDate = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`;
    const lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0);
    const endDate = `${lastDay.getFullYear()}-${String(lastDay.getMonth() + 1).padStart(2, '0')}-${String(lastDay.getDate()).padStart(2, '0')}`;

    // Fetch trend data
    const { data: trendData, error: trendError } = (await fetchTrend(startDate, endDate)) as any;
    if (!trendError && trendChart) {
      const data = trendData || [];
      const dates = data.map((d: any) => d.date);
      const incomes = data.map((d: any) => yuan(d.income || 0));
      const expenses = data.map((d: any) => yuan(d.expense || 0));

      trendChart.setOption({
        tooltip: {
          trigger: 'axis',
          backgroundColor: 'rgba(255,255,255,0.96)',
          borderColor: '#e5e7eb',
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
          axisLine: { lineStyle: { color: '#e5e7eb' } },
          axisLabel: { color: '#999', fontSize: 11 },
        },
        yAxis: {
          type: 'value',
          axisLine: { show: false },
          splitLine: { lineStyle: { color: '#f3f4f6', type: 'dashed' } },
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
            itemStyle: { color: '#10b981' },
            lineStyle: { width: 3 },
            areaStyle: {
              color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: 'rgba(16,185,129,0.25)' },
                { offset: 1, color: 'rgba(16,185,129,0.02)' },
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
            itemStyle: { color: '#ef4444' },
            lineStyle: { width: 3 },
            areaStyle: {
              color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: 'rgba(239,68,68,0.25)' },
                { offset: 1, color: 'rgba(239,68,68,0.02)' },
              ]),
            },
          },
        ],
      });
    }

    // Fetch category data
    const { data: catData, error: catError } = (await fetchExpenseByCategory(startDate, endDate)) as any;
    if (!catError && pieChart) {
      const pieData = (catData || []).map((c: any) => ({
        name: c.categoryName || c.name || '未分类',
        value: yuan(c.amount || c.total || 0),
      }));

      const colors = [
        '#6366f1', '#f59e0b', '#10b981', '#ef4444', '#8b5cf6',
        '#06b6d4', '#f97316', '#84cc16', '#ec4899', '#14b8a6',
      ];

      pieChart.setOption({
        tooltip: {
          trigger: 'item',
          backgroundColor: 'rgba(255,255,255,0.96)',
          borderColor: '#e5e7eb',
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
            label: { show: false },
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
            data: pieData,
            color: colors,
          },
        ],
      });
    }
  } catch {
    window.$message?.error('获取统计数据失败');
  } finally {
    loading.value = false;
  }
}

/* ============ lifecycle ============ */
onMounted(async () => {
  await nextTick();
  if (trendChartRef.value) {
    trendChart = echarts.init(trendChartRef.value);
  }
  if (pieChartRef.value) {
    pieChart = echarts.init(pieChartRef.value);
  }
  window.addEventListener('resize', handleResize);
  fetchData();
});

onUnmounted(() => {
  window.removeEventListener('resize', handleResize);
  trendChart?.dispose();
  pieChart?.dispose();
});
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <!-- 数据概览 -->
    <NGrid :x-gap="16" :y-gap="16" cols="1 s:2 m:5" responsive="screen">
      <NGi v-for="card in overviewCards" :key="card.key">
        <NCard :bordered="false" class="card-wrapper">
          <div style="display: flex; align-items: center; gap: 12px">
            <Icon :icon="card.icon" :style="{ fontSize: '28px', color: card.color }" />
            <NStatistic :label="card.label" :value="getValue(card.key)" />
          </div>
        </NCard>
      </NGi>
    </NGrid>

    <!-- 财务汇总 -->
    <NCard title="财务汇总" :bordered="false" class="card-wrapper">
      <NGrid :x-gap="16" :y-gap="16" cols="1 s:2 m:3" responsive="screen">
        <NGi v-for="card in financeCards" :key="card.key">
          <NStatistic :label="card.label">
            <template #default>
              <span :style="{ color: card.color, fontWeight: 700, fontSize: '20px' }">
                ¥{{ formatAmount(getValue(card.key)) }}
              </span>
            </template>
          </NStatistic>
        </NGi>
      </NGrid>
    </NCard>

    <!-- ECharts 图表区域 -->
    <NGrid :x-gap="16" :y-gap="16" cols="1 s:1 m:2" responsive="screen">
      <NGi>
        <NCard title="本月收支趋势" :bordered="false" class="card-wrapper">
          <div ref="trendChartRef" style="width: 100%; height: 360px" />
        </NCard>
      </NGi>
      <NGi>
        <NCard title="本月支出分类占比" :bordered="false" class="card-wrapper">
          <div ref="pieChartRef" style="width: 100%; height: 360px" />
        </NCard>
      </NGi>
    </NGrid>
  </div>
</template>

<style scoped></style>
