<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { NButton, NCard, NDataTable, NSpace, NTag, NModal, NForm, NFormItem, NInput, NSelect, NInputNumber } from 'naive-ui';
import type { DataTableColumns } from 'naive-ui';
import { fetchAccountListByUser, fetchDeleteAccount } from '@/service/api';

defineOptions({ name: 'AccountManage' });

const loading = ref(false);
const data = ref<any[]>([]);
const userIdInput = ref<number>(2);

const typeMap: Record<number, string> = { 1: '现金', 2: '银行卡', 3: '支付宝', 4: '微信', 5: '信用卡', 6: '其他' };

const columns: DataTableColumns = [
  { title: 'ID', key: 'id', width: 60 },
  { title: '用户ID', key: 'userId', width: 80 },
  { title: '账户名称', key: 'name' },
  { title: '类型', key: 'type', width: 100, render: (row: any) => h(NTag, { type: 'info', size: 'small' }, () => typeMap[row.type] || '未知') },
  { title: '余额(元)', key: 'balance', width: 120, render: (row: any) => `¥${(row.balance / 100).toFixed(2)}` },
  { title: '状态', key: 'status', width: 80, render: (row: any) => h(NTag, { type: row.status === 1 ? 'success' : 'error', size: 'small' }, () => row.status === 1 ? '启用' : '禁用') },
  { title: '备注', key: 'remark', ellipsis: { tooltip: true } },
  { title: '创建时间', key: 'createTime', width: 170 },
  {
    title: '操作', key: 'actions', width: 80,
    render: (row: any) => h(NButton, { size: 'small', type: 'error', onClick: () => handleDelete(row) }, () => '删除')
  }
];

import { h } from 'vue';

async function fetchData() {
  loading.value = true;
  try {
    const { data: res, error } = await fetchAccountListByUser(userIdInput.value) as any;
    if (!error) data.value = res || [];
  } finally {
    loading.value = false;
  }
}

function handleDelete(row: any) {
  window.$dialog?.warning({
    title: '确认删除',
    content: `确定删除账户 "${row.name}" 吗？`,
    positiveText: '确定',
    negativeText: '取消',
    async onPositiveClick() {
      await fetchDeleteAccount(row.id);
      window.$message?.success('删除成功');
      fetchData();
    }
  });
}

onMounted(fetchData);
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="账户管理" :bordered="false" size="small" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NInputNumber v-model:value="userIdInput" placeholder="用户ID" :min="1" style="width: 120px" />
          <NButton type="primary" @click="fetchData">查询</NButton>
        </NSpace>
      </template>
      <NDataTable :columns="columns" :data="data" :loading="loading" :bordered="false" />
    </NCard>
  </div>
</template>
