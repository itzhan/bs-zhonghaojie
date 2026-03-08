<script setup lang="ts">
import { ref, computed, onMounted, h } from 'vue';
import { NCard, NDataTable, NTag, NButton, NSelect, NDatePicker, NInput, NSpace, NModal, NForm, NFormItem, NRadioGroup, NRadio, NInputNumber } from 'naive-ui';
import type { DataTableColumns, FormInst } from 'naive-ui';
import { fetchTransactionList, fetchAuditTransaction, fetchDeleteTransaction } from '@/service/api';
import { useMessage } from 'naive-ui';

defineOptions({
  name: 'TransactionManage'
});

const message = useMessage();

// 交易类型选项
const typeOptions = [
  { label: '支出', value: 1 },
  { label: '收入', value: 2 },
  { label: '转账', value: 3 }
];

// 审核状态选项
const auditStatusOptions = [
  { label: '待审核', value: 0 },
  { label: '已通过', value: 1 },
  { label: '已驳回', value: 2 }
];

// 搜索表单
const searchForm = ref({
  type: null as number | null,
  auditStatus: null as number | null,
  dateRange: null as [number, number] | null,
  keyword: ''
});

// 表格数据
const tableData = ref<any[]>([]);
const loading = ref(false);
const pagination = ref({
  page: 1,
  pageSize: 10,
  itemCount: 0,
  showSizePicker: true,
  pageSizes: [10, 20, 50, 100]
});

// 审核模态框
const showAuditModal = ref(false);
const auditFormRef = ref<FormInst | null>(null);
const currentTransactionId = ref<number | null>(null);
const auditForm = ref({
  auditStatus: 1 as 1 | 2,
  auditRemark: ''
});

// 表格列定义
const columns = computed<DataTableColumns<any>>(() => [
  {
    title: 'ID',
    key: 'id',
    width: 80,
    fixed: 'left'
  },
  {
    title: '用户ID',
    key: 'userId',
    width: 100
  },
  {
    title: '类型',
    key: 'type',
    width: 100,
    render: (row: any) => {
      const typeMap: Record<number, { label: string; type: 'error' | 'success' | 'info' }> = {
        1: { label: '支出', type: 'error' },
        2: { label: '收入', type: 'success' },
        3: { label: '转账', type: 'info' }
      };
      const config = typeMap[row.type] || { label: '未知', type: 'default' };
      return h(NTag, { type: config.type }, { default: () => config.label });
    }
  },
  {
    title: '金额',
    key: 'amount',
    width: 120,
    render: (row: any) => {
      const yuan = (row.amount / 100).toFixed(2);
      return `¥${yuan}`;
    }
  },
  {
    title: '描述',
    key: 'description',
    width: 200,
    ellipsis: {
      tooltip: true
    }
  },
  {
    title: '交易日期',
    key: 'transactionDate',
    width: 180,
    render: (row: any) => {
      if (!row.transactionDate) return '-';
      return new Date(row.transactionDate).toLocaleString('zh-CN');
    }
  },
  {
    title: '审核状态',
    key: 'auditStatus',
    width: 120,
    render: (row: any) => {
      const statusMap: Record<number, { label: string; type: 'warning' | 'success' | 'error' }> = {
        0: { label: '待审核', type: 'warning' },
        1: { label: '已通过', type: 'success' },
        2: { label: '已驳回', type: 'error' }
      };
      const config = statusMap[row.auditStatus] || { label: '未知', type: 'default' };
      return h(NTag, { type: config.type }, { default: () => config.label });
    }
  },
  {
    title: '创建时间',
    key: 'createTime',
    width: 180,
    render: (row: any) => {
      if (!row.createTime) return '-';
      return new Date(row.createTime).toLocaleString('zh-CN');
    }
  },
  {
    title: '操作',
    key: 'actions',
    width: 200,
    fixed: 'right',
    render: (row: any) => {
      return h('div', { style: 'display: flex; gap: 8px;' }, [
        // 审核按钮（仅待审核状态显示）
        row.auditStatus === 0
          ? h(
              NButton,
              {
                size: 'small',
                type: 'primary',
                onClick: () => handleOpenAuditModal(row.id)
              },
              { default: () => '审核' }
            )
          : null,
        // 删除按钮
        h(
          NButton,
          {
            size: 'small',
            type: 'error',
            onClick: () => handleDelete(row.id)
          },
          { default: () => '删除' }
        )
      ]);
    }
  }
]);

// 获取交易列表
async function fetchData() {
  try {
    loading.value = true;
    const params: any = {
      page: pagination.value.page,
      size: pagination.value.pageSize
    };

    if (searchForm.value.type !== null) {
      params.type = searchForm.value.type;
    }
    if (searchForm.value.auditStatus !== null) {
      params.auditStatus = searchForm.value.auditStatus;
    }
    if (searchForm.value.dateRange) {
      params.startDate = new Date(searchForm.value.dateRange[0]).toISOString().split('T')[0];
      params.endDate = new Date(searchForm.value.dateRange[1]).toISOString().split('T')[0];
    }
    if (searchForm.value.keyword) {
      params.keyword = searchForm.value.keyword.trim();
    }

    const { data: response, error } = await fetchTransactionList(params) as any;
    if (!error) {
      tableData.value = response?.records || [];
      pagination.value.itemCount = response?.total || 0;
    }
  } catch (error: any) {
    message.error(error?.message || '获取交易列表失败');
  } finally {
    loading.value = false;
  }
}

// 搜索
function handleSearch() {
  pagination.value.page = 1;
  fetchData();
}

// 重置搜索
function handleReset() {
  searchForm.value = {
    type: null,
    auditStatus: null,
    dateRange: null,
    keyword: ''
  };
  handleSearch();
}

// 分页变化
function handlePageChange(page: number) {
  pagination.value.page = page;
  fetchData();
}

function handlePageSizeChange(pageSize: number) {
  pagination.value.pageSize = pageSize;
  pagination.value.page = 1;
  fetchData();
}

// 打开审核模态框
function handleOpenAuditModal(id: number) {
  currentTransactionId.value = id;
  auditForm.value = {
    auditStatus: 1,
    auditRemark: ''
  };
  showAuditModal.value = true;
}

// 提交审核
async function handleSubmitAudit() {
  if (!auditFormRef.value || !currentTransactionId.value) return;

  try {
    await auditFormRef.value.validate();
    await fetchAuditTransaction(currentTransactionId.value, {
      auditStatus: auditForm.value.auditStatus,
      auditRemark: auditForm.value.auditRemark || ''
    });
    message.success('审核成功');
    showAuditModal.value = false;
    fetchData();
  } catch (error: any) {
    if (error?.errors) {
      // 表单验证错误
      return;
    }
    message.error(error?.message || '审核失败');
  }
}

// 删除交易
async function handleDelete(id: number) {
  window.$dialog?.warning({
    title: '确认删除',
    content: '确定要删除这条交易记录吗？删除后无法恢复。',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteTransaction(id);
        message.success('删除成功');
        fetchData();
      } catch (error: any) {
        message.error(error?.message || '删除失败');
      }
    }
  });
}

onMounted(() => {
  fetchData();
});
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="交易记录管理" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NSelect
            v-model:value="searchForm.type"
            :options="typeOptions"
            placeholder="交易类型"
            clearable
            style="width: 120px"
          />
          <NSelect
            v-model:value="searchForm.auditStatus"
            :options="auditStatusOptions"
            placeholder="审核状态"
            clearable
            style="width: 120px"
          />
          <NDatePicker
            v-model:value="searchForm.dateRange"
            type="daterange"
            clearable
            placeholder="选择日期范围"
            style="width: 240px"
          />
          <NInput
            v-model:value="searchForm.keyword"
            placeholder="搜索关键词"
            clearable
            style="width: 200px"
            @keyup.enter="handleSearch"
          />
          <NButton type="primary" @click="handleSearch">搜索</NButton>
          <NButton @click="handleReset">重置</NButton>
        </NSpace>
      </template>

      <NDataTable
        :loading="loading"
        :columns="columns"
        :data="tableData"
        :pagination="pagination"
        :scroll-x="1400"
        remote
        flex-height
        class="sm:h-full"
        @update:page="handlePageChange"
        @update:page-size="handlePageSizeChange"
      />
    </NCard>

    <!-- 审核模态框 -->
    <NModal v-model:show="showAuditModal" preset="card" title="审核交易记录" style="width: 520px">
      <NForm ref="auditFormRef" :model="auditForm" label-placement="left" label-width="100px">
        <NFormItem label="审核结果" path="auditStatus" :rule="{ required: true, message: '请选择审核结果', trigger: 'change' }">
          <NRadioGroup v-model:value="auditForm.auditStatus">
            <NSpace>
              <NRadio :value="1">通过</NRadio>
              <NRadio :value="2">驳回</NRadio>
            </NSpace>
          </NRadioGroup>
        </NFormItem>
        <NFormItem label="审核备注" path="auditRemark">
          <NInput
            v-model:value="auditForm.auditRemark"
            type="textarea"
            placeholder="请输入审核备注（可选）"
            :rows="4"
            maxlength="500"
            show-count
          />
        </NFormItem>
      </NForm>
      <template #footer>
        <NSpace justify="end">
          <NButton @click="showAuditModal = false">取消</NButton>
          <NButton type="primary" @click="handleSubmitAudit">确定</NButton>
        </NSpace>
      </template>
    </NModal>
  </div>
</template>

<style scoped></style>
