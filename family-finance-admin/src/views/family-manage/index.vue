<script setup lang="ts">
import { h, onMounted, reactive, ref } from 'vue';
import type { DataTableColumns } from 'naive-ui';
import {
  NCard,
  NButton,
  NDataTable,
  NModal,
  NForm,
  NFormItem,
  NInput,
  NSpace,
  NPopconfirm,
  NTag
} from 'naive-ui';
import {
  fetchFamilyList,
  fetchCreateFamily,
  fetchUpdateFamily,
  fetchDeleteFamily,
  fetchFamilyMembers
} from '@/service/api';

defineOptions({ name: 'FamilyManage' });

/* ============ state ============ */
const loading = ref(false);
const submitLoading = ref(false);
const tableData = ref<any[]>([]);
const showModal = ref(false);
const showMembersModal = ref(false);
const isEdit = ref(false);
const editId = ref<number | null>(null);
const membersData = ref<any[]>([]);
const membersLoading = ref(false);

const pagination = reactive({
  page: 1,
  pageSize: 10,
  itemCount: 0,
  showSizePicker: true,
  pageSizes: [10, 20, 50],
  prefix: ({ itemCount }: { itemCount: number }) => `共 ${itemCount} 条`
});

const formModel = reactive({
  name: '',
  description: ''
});

function resetForm() {
  formModel.name = '';
  formModel.description = '';
}

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '名称', key: 'name', minWidth: 150 },
  {
    title: '描述',
    key: 'description',
    ellipsis: { tooltip: true },
    minWidth: 200
  },
  { title: '创建人', key: 'createdBy', width: 120 },
  { title: '创建时间', key: 'createTime', width: 180 },
  {
    title: '操作',
    key: 'actions',
    width: 200,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
        h(
          NButton,
          { size: 'small', type: 'info', ghost: true, onClick: () => handleViewMembers(row.id) },
          { default: () => '查看成员' }
        ),
        h(
          NButton,
          { size: 'small', type: 'primary', ghost: true, onClick: () => handleEdit(row) },
          { default: () => '编辑' }
        ),
        h(
          NPopconfirm,
          {
            onPositiveClick: () => handleDelete(row.id)
          },
          {
            trigger: () =>
              h(NButton, { size: 'small', type: 'error', ghost: true }, { default: () => '删除' }),
            default: () => '确定删除该家庭吗？此操作不可撤销。'
          }
        )
      ])
  }
];

const membersColumns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '用户名', key: 'username', minWidth: 120 },
  { title: '昵称', key: 'nickname', minWidth: 120 },
  { title: '手机号', key: 'phone', minWidth: 130 },
  { title: '邮箱', key: 'email', minWidth: 180 }
];

/* ============ methods ============ */
async function fetchData() {
  loading.value = true;
  const params: Record<string, any> = {
    page: pagination.page,
    size: pagination.pageSize
  };

  const { data, error } = await fetchFamilyList(params);
  loading.value = false;
  if (error) {
    window.$message?.error('获取数据失败');
    return;
  }
  tableData.value = data?.list || data?.records || [];
  pagination.itemCount = data?.total || 0;
}

function handleAdd() {
  isEdit.value = false;
  editId.value = null;
  resetForm();
  showModal.value = true;
}

function handleEdit(row: any) {
  isEdit.value = true;
  editId.value = row.id;
  formModel.name = row.name || '';
  formModel.description = row.description || '';
  showModal.value = true;
}

async function handleSubmit() {
  if (!formModel.name.trim()) {
    window.$message?.warning('请输入家庭名称');
    return;
  }

  submitLoading.value = true;
  let result;
  if (isEdit.value && editId.value !== null) {
    result = await fetchUpdateFamily(editId.value, {
      name: formModel.name.trim(),
      description: formModel.description.trim()
    });
  } else {
    result = await fetchCreateFamily({
      name: formModel.name.trim(),
      description: formModel.description.trim()
    });
  }
  submitLoading.value = false;

  if (result.error) {
    window.$message?.error(isEdit.value ? '更新失败' : '创建失败');
    return;
  }

  window.$message?.success(isEdit.value ? '更新成功' : '创建成功');
  showModal.value = false;
  fetchData();
}

async function handleDelete(id: number) {
  const { error } = await fetchDeleteFamily(id);
  if (error) {
    window.$message?.error('删除失败');
    return;
  }
  window.$message?.success('删除成功');
  fetchData();
}

async function handleViewMembers(familyId: number) {
  showMembersModal.value = true;
  membersLoading.value = true;
  const { data, error } = await fetchFamilyMembers(familyId);
  membersLoading.value = false;
  if (error) {
    window.$message?.error('获取成员列表失败');
    membersData.value = [];
    return;
  }
  membersData.value = data || [];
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
  <NSpace vertical :size="16">
    <NCard title="家庭管理" :bordered="false" class="card-wrapper">
      <template #header-extra>
        <NButton type="primary" @click="handleAdd">
          <template #icon><icon-mdi-plus /></template>
          新增家庭
        </NButton>
      </template>
      <NDataTable
        remote
        :columns="columns"
        :data="tableData"
        :loading="loading"
        :pagination="pagination"
        :row-key="(row: any) => row.id"
        :scroll-x="1000"
        @update:page="handlePageChange"
        @update:page-size="handlePageSizeChange"
      />
    </NCard>

    <!-- Create/Edit Modal -->
    <NModal v-model:show="showModal" :mask-closable="false">
      <NCard
        style="width: 520px"
        :title="isEdit ? '编辑家庭' : '新增家庭'"
        :bordered="false"
        closable
        @close="showModal = false"
      >
        <NForm :model="formModel" label-placement="left" label-width="80">
          <NFormItem label="名称" required>
            <NInput v-model:value="formModel.name" placeholder="请输入家庭名称" />
          </NFormItem>
          <NFormItem label="描述">
            <NInput
              v-model:value="formModel.description"
              type="textarea"
              placeholder="请输入描述"
              :rows="3"
            />
          </NFormItem>
        </NForm>
        <template #footer>
          <NSpace justify="end">
            <NButton @click="showModal = false">取消</NButton>
            <NButton type="primary" :loading="submitLoading" @click="handleSubmit">确定</NButton>
          </NSpace>
        </template>
      </NCard>
    </NModal>

    <!-- Members Modal -->
    <NModal v-model:show="showMembersModal" :mask-closable="false">
      <NCard
        style="width: 800px"
        title="家庭成员列表"
        :bordered="false"
        closable
        @close="showMembersModal = false"
      >
        <NDataTable
          :columns="membersColumns"
          :data="membersData"
          :loading="membersLoading"
          :row-key="(row: any) => row.id"
          :scroll-x="700"
        />
      </NCard>
    </NModal>
  </NSpace>
</template>

<style scoped></style>
