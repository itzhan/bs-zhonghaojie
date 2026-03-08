<script setup lang="ts">
import { h, onMounted, reactive, ref } from 'vue';
import type { DataTableColumns, FormInst, FormRules } from 'naive-ui';
import {
  NButton,
  NCard,
  NDataTable,
  NDatePicker,
  NForm,
  NFormItem,
  NInput,
  NModal,
  NPagination,
  NSelect,
  NSpace,
  NTag,
  NTimePicker
} from 'naive-ui';
import {
  fetchScheduleList,
  fetchCreateSchedule,
  fetchUpdateSchedule,
  fetchCompleteSchedule,
  fetchDeleteSchedule
} from '@/service/api';

defineOptions({ name: 'ScheduleManage' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const pagination = reactive({ page: 1, pageSize: 10, itemCount: 0 });
const filterStatus = ref<number | null>(null);
const showModal = ref(false);
const modalTitle = ref('新增日程');
const formRef = ref<FormInst | null>(null);
const submitting = ref(false);
const editId = ref<number | null>(null);

const formModel = ref({
  title: '',
  content: '',
  remindDate: null as number | null,
  remindTime: null as number | null,
  repeatType: 0,
  status: 0
});

/* ============ options ============ */
const statusOptions = [
  { label: '全部', value: null },
  { label: '待办', value: 0 },
  { label: '已完成', value: 1 }
];

const repeatTypeOptions = [
  { label: '不重复', value: 0 },
  { label: '每天', value: 1 },
  { label: '每周', value: 2 },
  { label: '每月', value: 3 },
  { label: '每年', value: 4 }
];

const repeatTypeMap: Record<number, string> = {
  0: '不重复',
  1: '每天',
  2: '每周',
  3: '每月',
  4: '每年'
};

/* ============ rules ============ */
const formRules: FormRules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  remindDate: [{ required: true, type: 'number', message: '请选择提醒日期', trigger: 'change' }]
};

/* ============ helpers ============ */
function formatDate(ts: number) {
  const d = new Date(ts);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function formatTime(ts: number) {
  const d = new Date(ts);
  const hh = String(d.getHours()).padStart(2, '0');
  const mm = String(d.getMinutes()).padStart(2, '0');
  return `${hh}:${mm}`;
}

function parseDateStr(str: string): number | null {
  if (!str) return null;
  return new Date(str).getTime();
}

function parseTimeStr(str: string): number | null {
  if (!str) return null;
  const parts = str.split(':');
  const d = new Date();
  d.setHours(Number(parts[0]) || 0, Number(parts[1]) || 0, 0, 0);
  return d.getTime();
}

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 70 },
  { title: '标题', key: 'title', minWidth: 140 },
  { title: '内容', key: 'content', minWidth: 180, ellipsis: { tooltip: true } },
  { title: '提醒日期', key: 'remindDate', minWidth: 120 },
  { title: '提醒时间', key: 'remindTime', width: 100 },
  {
    title: '重复',
    key: 'repeatType',
    width: 90,
    render: row => repeatTypeMap[row.repeatType] ?? '未知'
  },
  {
    title: '状态',
    key: 'status',
    width: 90,
    render: row => {
      const done = row.status === 1;
      return h(NTag, { size: 'small', type: done ? 'success' : 'warning' }, { default: () => (done ? '已完成' : '待办') });
    }
  },
  {
    title: '操作',
    key: 'actions',
    width: 240,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
        row.status === 0
          ? h(NButton, { size: 'small', type: 'success', onClick: () => handleComplete(row.id) }, { default: () => '完成' })
          : null,
        h(NButton, { size: 'small', type: 'primary', onClick: () => openEdit(row) }, { default: () => '编辑' }),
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
    if (filterStatus.value !== null) params.status = filterStatus.value;

    const { data: res, error } = await fetchScheduleList(params) as any;
    if (!error) {
      tableData.value = res?.records || [];
      pagination.itemCount = res?.total || 0;
    }
  } catch {
    window.$message?.error('获取日程列表失败');
  } finally {
    loading.value = false;
  }
}

function resetForm() {
  formModel.value = {
    title: '',
    content: '',
    remindDate: null,
    remindTime: null,
    repeatType: 0,
    status: 0
  };
  editId.value = null;
}

function openAdd() {
  resetForm();
  modalTitle.value = '新增日程';
  showModal.value = true;
}

function openEdit(row: any) {
  editId.value = row.id;
  formModel.value = {
    title: row.title || '',
    content: row.content || '',
    remindDate: parseDateStr(row.remindDate),
    remindTime: parseTimeStr(row.remindTime),
    repeatType: row.repeatType ?? 0,
    status: row.status ?? 0
  };
  modalTitle.value = '编辑日程';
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
    const payload: any = {
      title: formModel.value.title,
      content: formModel.value.content,
      remindDate: formModel.value.remindDate ? formatDate(formModel.value.remindDate) : null,
      remindTime: formModel.value.remindTime ? formatTime(formModel.value.remindTime) : null,
      repeatType: formModel.value.repeatType,
      status: formModel.value.status
    };
    if (editId.value !== null) {
      await fetchUpdateSchedule(editId.value, payload);
      window.$message?.success('修改成功');
    } else {
      await fetchCreateSchedule(payload);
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

async function handleComplete(id: number) {
  window.$dialog?.info({
    title: '确认完成',
    content: '确定将该日程标记为已完成吗？',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchCompleteSchedule(id);
        window.$message?.success('已标记完成');
        fetchData();
      } catch {
        window.$message?.error('操作失败');
      }
    }
  });
}

function handleDelete(id: number) {
  window.$dialog?.warning({
    title: '确认删除',
    content: '确定删除该日程吗？此操作不可撤销。',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteSchedule(id);
        window.$message?.success('删除成功');
        fetchData();
      } catch {
        window.$message?.error('删除失败');
      }
    }
  });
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
    <NCard title="日程管理" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NSelect
            v-model:value="filterStatus"
            :options="statusOptions"
            placeholder="状态"
            clearable
            style="width: 120px"
            @update:value="handleSearch"
          />
          <NButton type="primary" @click="openAdd">新增日程</NButton>
          <NButton @click="fetchData">刷新</NButton>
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

    <!-- Add / Edit Modal -->
    <NModal v-model:show="showModal" preset="card" :title="modalTitle" style="width: 560px">
      <NForm ref="formRef" :model="formModel" :rules="formRules" label-placement="left" label-width="90px">
        <NFormItem label="标题" path="title">
          <NInput v-model:value="formModel.title" placeholder="请输入标题" />
        </NFormItem>
        <NFormItem label="内容" path="content">
          <NInput v-model:value="formModel.content" type="textarea" placeholder="请输入内容" :rows="3" />
        </NFormItem>
        <NFormItem label="提醒日期" path="remindDate">
          <NDatePicker v-model:value="formModel.remindDate" type="date" clearable style="width: 100%" />
        </NFormItem>
        <NFormItem label="提醒时间" path="remindTime">
          <NTimePicker v-model:value="formModel.remindTime" format="HH:mm" clearable style="width: 100%" />
        </NFormItem>
        <NFormItem label="重复类型" path="repeatType">
          <NSelect v-model:value="formModel.repeatType" :options="repeatTypeOptions" placeholder="请选择重复类型" />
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
