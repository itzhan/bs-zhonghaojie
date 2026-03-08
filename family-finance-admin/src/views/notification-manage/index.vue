<script setup lang="ts">
import { h, onMounted, reactive, ref } from 'vue';
import type { DataTableColumns } from 'naive-ui';
import {
  NButton,
  NCard,
  NDataTable,
  NPagination,
  NSelect,
  NSpace,
  NTag
} from 'naive-ui';
import {
  fetchNotificationList,
  fetchMarkNotificationRead,
  fetchDeleteNotification
} from '@/service/api';

defineOptions({ name: 'NotificationManage' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const pagination = reactive({ page: 1, pageSize: 10, itemCount: 0 });
const filterType = ref<number | null>(null);
const filterIsRead = ref<number | null>(null);

/* ============ options ============ */
const typeOptions = [
  { label: '全部', value: null },
  { label: '系统', value: 1 },
  { label: '预算', value: 2 },
  { label: '日程', value: 3 },
  { label: '审核', value: 4 }
];

const readOptions = [
  { label: '全部', value: null },
  { label: '未读', value: 0 },
  { label: '已读', value: 1 }
];

const typeMap: Record<number, { label: string; type: 'info' | 'warning' | 'success' | 'error' }> = {
  1: { label: '系统', type: 'info' },
  2: { label: '预算', type: 'warning' },
  3: { label: '日程', type: 'success' },
  4: { label: '审核', type: 'error' }
};

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '用户ID', key: 'userId', width: 90 },
  { title: '标题', key: 'title', minWidth: 150 },
  { title: '内容', key: 'content', minWidth: 200, ellipsis: { tooltip: true } },
  {
    title: '类型',
    key: 'type',
    width: 90,
    render: row => {
      const t = typeMap[row.type] || { label: '未知', type: 'default' as const };
      return h(NTag, { size: 'small', type: t.type }, { default: () => t.label });
    }
  },
  {
    title: '状态',
    key: 'isRead',
    width: 90,
    render: row => {
      const read = row.isRead === 1;
      return h(NTag, { size: 'small', type: read ? 'success' : 'warning' }, { default: () => (read ? '已读' : '未读') });
    }
  },
  { title: '创建时间', key: 'createTime', minWidth: 180 },
  {
    title: '操作',
    key: 'actions',
    width: 180,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
        row.isRead === 0
          ? h(NButton, { size: 'small', type: 'info', onClick: () => handleMarkRead(row.id) }, { default: () => '标记已读' })
          : null,
        h(NButton, { size: 'small', type: 'error', onClick: () => handleDelete(row.id) }, { default: () => '删除' })
      ])
  }
];

/* ============ methods ============ */
async function fetchData() {
  loading.value = true;
  try {
    const params: any = {
      page: pagination.page,
      size: pagination.pageSize
    };
    if (filterType.value !== null) params.type = filterType.value;
    if (filterIsRead.value !== null) params.isRead = filterIsRead.value;

    const { data: res, error } = await fetchNotificationList(params) as any;
    if (!error) {
      tableData.value = res?.records || [];
      pagination.itemCount = res?.total || 0;
    }
  } catch {
    window.$message?.error('获取通知列表失败');
  } finally {
    loading.value = false;
  }
}

function handleSearch() {
  pagination.page = 1;
  fetchData();
}

async function handleMarkRead(id: number) {
  try {
    await fetchMarkNotificationRead(id);
    window.$message?.success('已标记为已读');
    fetchData();
  } catch {
    window.$message?.error('操作失败');
  }
}

function handleDelete(id: number) {
  window.$dialog?.warning({
    title: '确认删除',
    content: '确定删除该通知吗？',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteNotification(id);
        window.$message?.success('删除成功');
        fetchData();
      } catch {
        window.$message?.error('删除失败');
      }
    }
  });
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
    <NCard title="通知管理" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NSelect
            v-model:value="filterType"
            :options="typeOptions"
            placeholder="通知类型"
            clearable
            style="width: 120px"
            @update:value="handleSearch"
          />
          <NSelect
            v-model:value="filterIsRead"
            :options="readOptions"
            placeholder="读取状态"
            clearable
            style="width: 120px"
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
