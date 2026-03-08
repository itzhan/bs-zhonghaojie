<script setup lang="ts">
import { h, onMounted, ref } from 'vue';
import type { DataTableColumns, FormInst, FormRules } from 'naive-ui';
import {
  NButton,
  NCard,
  NDataTable,
  NForm,
  NFormItem,
  NInput,
  NInputNumber,
  NModal,
  NProgress,
  NSelect,
  NSpace,
  NTag
} from 'naive-ui';
import {
  fetchBudgetList,
  fetchCreateBudget,
  fetchUpdateBudget,
  fetchDeleteBudget
} from '@/service/api';

defineOptions({ name: 'BudgetManage' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const showModal = ref(false);
const modalTitle = ref('新增预算');
const formRef = ref<FormInst | null>(null);
const submitting = ref(false);
const editId = ref<number | null>(null);

const now = new Date();
const filterYear = ref<number>(now.getFullYear());
const filterMonth = ref<number>(now.getMonth() + 1);

const formModel = ref({
  userId: null as number | null,
  categoryId: null as number | null,
  amount: null as number | null,
  period: 1,
  year: now.getFullYear(),
  month: now.getMonth() + 1,
  alertThreshold: 80
});

/* ============ options ============ */
const periodOptions = [
  { label: '月度', value: 1 },
  { label: '年度', value: 2 }
];

const yearOptions = Array.from({ length: 5 }, (_, i) => {
  const y = now.getFullYear() - 2 + i;
  return { label: `${y}年`, value: y };
});

const monthOptions = Array.from({ length: 12 }, (_, i) => ({
  label: `${i + 1}月`,
  value: i + 1
}));

/* ============ rules ============ */
const formRules: FormRules = {
  userId: [{ required: true, type: 'number', message: '请输入用户ID', trigger: 'blur' }],
  categoryId: [{ required: true, type: 'number', message: '请输入分类ID', trigger: 'blur' }],
  amount: [{ required: true, type: 'number', message: '请输入预算金额', trigger: 'blur' }],
  period: [{ required: true, type: 'number', message: '请选择周期', trigger: 'change' }],
  year: [{ required: true, type: 'number', message: '请选择年份', trigger: 'change' }],
  alertThreshold: [{ required: true, type: 'number', message: '请输入预警阈值', trigger: 'blur' }]
};

/* ============ helpers ============ */
function centsToYuan(cents: number) {
  return (cents / 100).toFixed(2);
}

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 70 },
  { title: '用户ID', key: 'userId', width: 90 },
  { title: '分类ID', key: 'categoryId', width: 90 },
  {
    title: '预算金额(元)',
    key: 'amount',
    minWidth: 120,
    render: row => centsToYuan(row.amount || 0)
  },
  {
    title: '周期',
    key: 'period',
    width: 80,
    render: row =>
      h(NTag, { size: 'small', type: row.period === 1 ? 'info' : 'success' }, { default: () => (row.period === 1 ? '月度' : '年度') })
  },
  { title: '年', key: 'year', width: 70 },
  { title: '月', key: 'month', width: 60 },
  {
    title: '预警阈值',
    key: 'alertThreshold',
    width: 100,
    render: row => `${row.alertThreshold ?? 80}%`
  },
  {
    title: '已用金额(元)',
    key: 'usedAmount',
    minWidth: 120,
    render: row => centsToYuan(row.usedAmount || 0)
  },
  {
    title: '使用进度',
    key: 'usagePercent',
    minWidth: 160,
    render: row => {
      const pct = row.usagePercent ?? 0;
      const status = pct >= 100 ? 'error' : pct >= (row.alertThreshold ?? 80) ? 'warning' : 'success';
      return h(NProgress, { type: 'line', percentage: Math.min(pct, 100), status, indicatorPlacement: 'inside' });
    }
  },
  {
    title: '超支',
    key: 'overBudget',
    width: 80,
    render: row =>
      h(
        NTag,
        { size: 'small', type: row.overBudget ? 'error' : 'success' },
        { default: () => (row.overBudget ? '是' : '否') }
      )
  },
  {
    title: '操作',
    key: 'actions',
    width: 160,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
        h(NButton, { size: 'small', type: 'primary', onClick: () => openEdit(row) }, { default: () => '编辑' }),
        h(NButton, { size: 'small', type: 'error', onClick: () => handleDelete(row.id) }, { default: () => '删除' })
      ])
  }
];

/* ============ methods ============ */
async function fetchData() {
  loading.value = true;
  try {
    const params: any = {};
    if (filterYear.value) params.year = filterYear.value;
    if (filterMonth.value) params.month = filterMonth.value;

    const { data: res, error } = await fetchBudgetList(params) as any;
    if (!error) {
      tableData.value = Array.isArray(res) ? res : res?.records || res?.data || [];
    }
  } catch {
    window.$message?.error('获取预算列表失败');
  } finally {
    loading.value = false;
  }
}

function resetForm() {
  formModel.value = {
    userId: null,
    categoryId: null,
    amount: null,
    period: 1,
    year: now.getFullYear(),
    month: now.getMonth() + 1,
    alertThreshold: 80
  };
  editId.value = null;
}

function openAdd() {
  resetForm();
  modalTitle.value = '新增预算';
  showModal.value = true;
}

function openEdit(row: any) {
  editId.value = row.id;
  formModel.value = {
    userId: row.userId,
    categoryId: row.categoryId,
    amount: row.amount ? row.amount / 100 : null,
    period: row.period ?? 1,
    year: row.year,
    month: row.month,
    alertThreshold: row.alertThreshold ?? 80
  };
  modalTitle.value = '编辑预算';
  showModal.value = true;
}

async function handleSubmit() {
  try {
    await formRef.value?.validate();
  } catch {
    return;
  }

  submitting.value = true;
  try {
    const payload = {
      ...formModel.value,
      amount: Math.round((formModel.value.amount || 0) * 100)
    };
    if (editId.value !== null) {
      await fetchUpdateBudget(editId.value, payload);
      window.$message?.success('修改成功');
    } else {
      await fetchCreateBudget(payload);
      window.$message?.success('新增成功');
    }
    showModal.value = false;
    fetchData();
  } catch {
    window.$message?.error(editId.value !== null ? '修改失败' : '新增失败');
  } finally {
    submitting.value = false;
  }
}

function handleDelete(id: number) {
  window.$dialog?.warning({
    title: '确认删除',
    content: '确定删除该预算吗？此操作不可撤销。',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteBudget(id);
        window.$message?.success('删除成功');
        fetchData();
      } catch {
        window.$message?.error('删除失败');
      }
    }
  });
}

function handleSearch() {
  fetchData();
}

/* ============ init ============ */
onMounted(() => {
  fetchData();
});
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="预算管理" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NSelect
            v-model:value="filterYear"
            :options="yearOptions"
            placeholder="年份"
            style="width: 100px"
            @update:value="handleSearch"
          />
          <NSelect
            v-model:value="filterMonth"
            :options="monthOptions"
            placeholder="月份"
            clearable
            style="width: 100px"
            @update:value="handleSearch"
          />
          <NButton type="primary" @click="openAdd">新增预算</NButton>
          <NButton @click="fetchData">刷新</NButton>
        </NSpace>
      </template>

      <NDataTable
        :loading="loading"
        :columns="columns"
        :data="tableData"
        :scroll-x="1400"
        flex-height
        class="sm:h-full"
      />
    </NCard>

    <!-- Add / Edit Modal -->
    <NModal v-model:show="showModal" preset="card" :title="modalTitle" style="width: 560px">
      <NForm ref="formRef" :model="formModel" :rules="formRules" label-placement="left" label-width="90px">
        <NFormItem label="用户ID" path="userId">
          <NInputNumber v-model:value="formModel.userId" placeholder="请输入用户ID" :min="1" style="width: 100%" />
        </NFormItem>
        <NFormItem label="分类ID" path="categoryId">
          <NInputNumber v-model:value="formModel.categoryId" placeholder="请输入分类ID" :min="1" style="width: 100%" />
        </NFormItem>
        <NFormItem label="预算金额(元)" path="amount">
          <NInputNumber v-model:value="formModel.amount" placeholder="请输入金额" :min="0" :precision="2" style="width: 100%" />
        </NFormItem>
        <NFormItem label="周期" path="period">
          <NSelect v-model:value="formModel.period" :options="periodOptions" placeholder="请选择周期" />
        </NFormItem>
        <NFormItem label="年份" path="year">
          <NSelect v-model:value="formModel.year" :options="yearOptions" placeholder="请选择年份" />
        </NFormItem>
        <NFormItem label="月份" path="month">
          <NSelect v-model:value="formModel.month" :options="monthOptions" placeholder="请选择月份" clearable />
        </NFormItem>
        <NFormItem label="预警阈值(%)" path="alertThreshold">
          <NInputNumber v-model:value="formModel.alertThreshold" placeholder="80" :min="1" :max="100" style="width: 100%" />
        </NFormItem>
      </NForm>
      <template #footer>
        <NSpace justify="end">
          <NButton :disabled="submitting" @click="showModal = false">取消</NButton>
          <NButton type="primary" :loading="submitting" @click="handleSubmit">确定</NButton>
        </NSpace>
      </template>
    </NModal>
  </div>
</template>

<style scoped></style>
