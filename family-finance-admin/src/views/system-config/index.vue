<script setup lang="ts">
import { h, onMounted, ref } from 'vue';
import type { DataTableColumns, FormInst, FormRules } from 'naive-ui';
import { NButton, NCard, NDataTable, NForm, NFormItem, NInput, NModal, NSpace } from 'naive-ui';
import {
  fetchSystemConfigList,
  fetchCreateSystemConfig,
  fetchUpdateSystemConfig,
  fetchDeleteSystemConfig
} from '@/service/api';

defineOptions({ name: 'SystemConfig' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const showModal = ref(false);
const modalTitle = ref('新增配置');
const formRef = ref<FormInst | null>(null);
const submitting = ref(false);
const editId = ref<number | null>(null);

const formModel = ref({
  configKey: '',
  configValue: '',
  description: ''
});

/* ============ rules ============ */
const formRules: FormRules = {
  configKey: [{ required: true, message: '请输入配置键', trigger: 'blur' }],
  configValue: [{ required: true, message: '请输入配置值', trigger: 'blur' }]
};

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '配置键', key: 'configKey', minWidth: 160 },
  { title: '配置值', key: 'configValue', minWidth: 200, ellipsis: { tooltip: true } },
  { title: '描述', key: 'description', minWidth: 200, ellipsis: { tooltip: true } },
  { title: '创建时间', key: 'createTime', minWidth: 180 },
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
    const res = await fetchSystemConfigList();
    tableData.value = Array.isArray(res) ? res : res?.data || [];
  } catch {
    window.$message?.error('获取配置列表失败');
  } finally {
    loading.value = false;
  }
}

function resetForm() {
  formModel.value = { configKey: '', configValue: '', description: '' };
  editId.value = null;
}

function openAdd() {
  resetForm();
  modalTitle.value = '新增配置';
  showModal.value = true;
}

function openEdit(row: any) {
  editId.value = row.id;
  formModel.value = {
    configKey: row.configKey || '',
    configValue: row.configValue || '',
    description: row.description || ''
  };
  modalTitle.value = '编辑配置';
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
    if (editId.value !== null) {
      await fetchUpdateSystemConfig(editId.value, formModel.value);
      window.$message?.success('修改成功');
    } else {
      await fetchCreateSystemConfig(formModel.value);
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
    content: '确定删除该配置项吗？此操作不可撤销。',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteSystemConfig(id);
        window.$message?.success('删除成功');
        fetchData();
      } catch {
        window.$message?.error('删除失败');
      }
    }
  });
}

/* ============ init ============ */
onMounted(() => {
  fetchData();
});
</script>

<template>
  <div class="min-h-500px flex-col-stretch gap-16px overflow-hidden lt-sm:overflow-auto">
    <NCard title="系统配置" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NButton type="primary" @click="openAdd">新增配置</NButton>
          <NButton @click="fetchData">刷新</NButton>
        </NSpace>
      </template>

      <NDataTable :loading="loading" :columns="columns" :data="tableData" :scroll-x="960" flex-height class="sm:h-full" />
    </NCard>

    <!-- Add / Edit Modal -->
    <NModal v-model:show="showModal" preset="card" :title="modalTitle" style="width: 520px">
      <NForm ref="formRef" :model="formModel" :rules="formRules" label-placement="left" label-width="80px">
        <NFormItem label="配置键" path="configKey">
          <NInput v-model:value="formModel.configKey" placeholder="请输入配置键" :disabled="editId !== null" />
        </NFormItem>
        <NFormItem label="配置值" path="configValue">
          <NInput v-model:value="formModel.configValue" type="textarea" placeholder="请输入配置值" :rows="3" />
        </NFormItem>
        <NFormItem label="描述" path="description">
          <NInput v-model:value="formModel.description" type="textarea" placeholder="请输入描述" :rows="2" />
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
