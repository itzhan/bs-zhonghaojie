<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import type { DataTableColumns } from 'naive-ui';
import { NButton, NCard, NDataTable, NDatePicker, NInput, NPagination, NSelect, NSpace } from 'naive-ui';
import { fetchAuditLogList } from '@/service/api';

defineOptions({ name: 'AuditLog' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const pagination = reactive({ page: 1, pageSize: 10, itemCount: 0 });
const filterOperation = ref<string | null>(null);
const filterTargetType = ref<string | null>(null);
const dateRange = ref<[number, number] | null>(null);

/* ============ filter options ============ */
const operationOptions = [
  { label: '全部', value: null },
  { label: 'CREATE', value: 'CREATE' },
  { label: 'UPDATE', value: 'UPDATE' },
  { label: 'DELETE', value: 'DELETE' },
  { label: 'LOGIN', value: 'LOGIN' },
  { label: 'LOGOUT', value: 'LOGOUT' }
];

const targetTypeOptions = [
  { label: '全部', value: null },
  { label: 'USER', value: 'USER' },
  { label: 'FAMILY', value: 'FAMILY' },
  { label: 'ACCOUNT', value: 'ACCOUNT' },
  { label: 'TRANSACTION', value: 'TRANSACTION' },
  { label: 'BUDGET', value: 'BUDGET' },
  { label: 'CATEGORY', value: 'CATEGORY' },
  { label: 'SCHEDULE', value: 'SCHEDULE' },
  { label: 'SYSTEM_CONFIG', value: 'SYSTEM_CONFIG' }
];

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '用户名', key: 'username', minWidth: 100 },
  { title: '操作', key: 'operation', minWidth: 100 },
  { title: '目标类型', key: 'targetType', minWidth: 120 },
  { title: '目标ID', key: 'targetId', width: 100 },
  { title: '详情', key: 'detail', minWidth: 200, ellipsis: { tooltip: true } },
  { title: 'IP', key: 'ip', minWidth: 140 },
  { title: '时间', key: 'createTime', minWidth: 180 }
];

/* ============ methods ============ */
function formatDate(ts: number) {
  const d = new Date(ts);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

async function fetchData() {
  loading.value = true;
  try {
    const params: any = {
      page: pagination.page,
      size: pagination.pageSize
    };
    if (filterOperation.value) params.operation = filterOperation.value;
    if (filterTargetType.value) params.targetType = filterTargetType.value;
    if (dateRange.value) {
      params.startDate = formatDate(dateRange.value[0]);
      params.endDate = formatDate(dateRange.value[1]);
    }

    const { data: res, error } = await fetchAuditLogList(params) as any;
    if (!error) {
      tableData.value = res?.records || [];
      pagination.itemCount = res?.total || 0;
    }
  } catch {
    window.$message?.error('获取审计日志失败');
  } finally {
    loading.value = false;
  }
}

function handleSearch() {
  pagination.page = 1;
  fetchData();
}

function handlePageChange(page: number) {
  pagination.page = page;
  fetchData();
}

function handlePageSizeChange(pageSize: number) {
  pagination.pageSize = pageSize;
  pagination.page = 1;
  fetchData();
}

/* ============ init ============ */
onMounted(() => {
  fetchData();
});
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="审计日志" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NSelect
            v-model:value="filterOperation"
            :options="operationOptions"
            placeholder="操作类型"
            clearable
            style="width: 140px"
            @update:value="handleSearch"
          />
          <NSelect
            v-model:value="filterTargetType"
            :options="targetTypeOptions"
            placeholder="目标类型"
            clearable
            style="width: 160px"
            @update:value="handleSearch"
          />
          <NDatePicker
            v-model:value="dateRange"
            type="daterange"
            clearable
            style="width: 280px"
            @update:value="handleSearch"
          />
          <NButton type="primary" @click="handleSearch">搜索</NButton>
        </NSpace>
      </template>

      <NDataTable
        :loading="loading"
        :columns="columns"
        :data="tableData"
        :scroll-x="1200"
        remote
        flex-height
        class="sm:h-full"
      />

      <div class="mt-16px flex justify-end">
        <NPagination
          :page="pagination.page"
          :page-size="pagination.pageSize"
          :item-count="pagination.itemCount"
          :page-sizes="[10, 20, 50, 100]"
          show-size-picker
          show-quick-jumper
          @update:page="handlePageChange"
          @update:page-size="handlePageSizeChange"
        />
      </div>
    </NCard>
  </div>
</template>

<style scoped></style>
