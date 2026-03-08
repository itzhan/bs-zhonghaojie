<script setup lang="ts">
import { ref, h, onMounted } from 'vue';
import { NButton, NCard, NDataTable, NSpace, NTag, NProgress } from 'naive-ui';
import type { DataTableColumns } from 'naive-ui';
import { fetchSavingsGoalList, fetchDeleteSavingsGoal } from '@/service/api';

defineOptions({ name: 'SavingsGoal' });

const loading = ref(false);
const data = ref<any[]>([]);

const statusMap: Record<number, { label: string; type: 'success' | 'warning' | 'error' }> = {
  0: { label: '进行中', type: 'warning' },
  1: { label: '已完成', type: 'success' },
  2: { label: '已放弃', type: 'error' }
};

const columns: DataTableColumns = [
  { title: 'ID', key: 'id', width: 60 },
  { title: '用户ID', key: 'userId', width: 80 },
  { title: '目标名称', key: 'name' },
  { title: '目标金额', key: 'targetAmount', width: 120, render: (row: any) => `¥${(row.targetAmount / 100).toFixed(2)}` },
  { title: '当前金额', key: 'currentAmount', width: 120, render: (row: any) => `¥${(row.currentAmount / 100).toFixed(2)}` },
  {
    title: '进度', key: 'progress', width: 150,
    render: (row: any) => {
      const percent = row.targetAmount > 0 ? Math.min(100, Math.round(row.currentAmount * 100 / row.targetAmount)) : 0;
      return h(NProgress, { type: 'line', percentage: percent, status: percent >= 100 ? 'success' : 'default', showIndicator: true });
    }
  },
  { title: '截止日期', key: 'deadline', width: 120 },
  {
    title: '状态', key: 'status', width: 90,
    render: (row: any) => {
      const s = statusMap[row.status] || { label: '未知', type: 'default' as const };
      return h(NTag, { type: s.type, size: 'small' }, () => s.label);
    }
  },
  { title: '备注', key: 'remark', ellipsis: { tooltip: true } },
  { title: '创建时间', key: 'createTime', width: 170 },
  {
    title: '操作', key: 'actions', width: 80,
    render: (row: any) => h(NButton, { size: 'small', type: 'error', onClick: () => handleDelete(row) }, () => '删除')
  }
];

async function fetchData() {
  loading.value = true;
  try {
    const { data: res, error } = await fetchSavingsGoalList() as any;
    if (!error) data.value = res || [];
  } finally {
    loading.value = false;
  }
}

function handleDelete(row: any) {
  window.$dialog?.warning({
    title: '确认删除',
    content: `确定删除目标 "${row.name}" 吗？`,
    positiveText: '确定',
    negativeText: '取消',
    async onPositiveClick() {
      await fetchDeleteSavingsGoal(row.id);
      window.$message?.success('删除成功');
      fetchData();
    }
  });
}

onMounted(fetchData);
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="储蓄目标管理" :bordered="false" size="small" class="sm:flex-1-hidden card-wrapper">
      <NDataTable :columns="columns" :data="data" :loading="loading" :bordered="false" />
    </NCard>
  </div>
</template>
