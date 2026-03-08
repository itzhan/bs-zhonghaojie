<script setup lang="ts">
import { h, onMounted, reactive, ref } from 'vue';
import type { DataTableColumns, FormInst, FormRules } from 'naive-ui';
import {
  NButton,
  NCard,
  NDataTable,
  NForm,
  NFormItem,
  NInput,
  NModal,
  NPagination,
  NSelect,
  NSpace,
  NTag
} from 'naive-ui';
import { fetchUserList, fetchUpdateUser, fetchDeleteUser } from '@/service/api';

defineOptions({ name: 'UserManage' });

/* ============ state ============ */
const loading = ref(false);
const tableData = ref<any[]>([]);
const pagination = reactive({ page: 1, pageSize: 10, itemCount: 0 });
const keyword = ref('');
const filterRole = ref<number | null>(null);
const filterStatus = ref<number | null>(null);
const showModal = ref(false);
const formRef = ref<FormInst | null>(null);
const submitting = ref(false);

const editForm = ref({
  id: 0,
  nickname: '',
  email: '',
  phone: '',
  role: 0,
  status: 1
});

/* ============ options ============ */
const roleOptions = [
  { label: '普通用户', value: 0 },
  { label: '管理员', value: 1 }
];

const statusOptions = [
  { label: '禁用', value: 0 },
  { label: '启用', value: 1 }
];

const roleFilterOptions = [{ label: '全部', value: null }, ...roleOptions];
const statusFilterOptions = [{ label: '全部', value: null }, ...statusOptions];

const formRules: FormRules = {
  nickname: [{ required: true, message: '请输入昵称', trigger: 'blur' }],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号', trigger: 'blur' }
  ],
  role: [{ required: true, type: 'number', message: '请选择角色', trigger: 'change' }],
  status: [{ required: true, type: 'number', message: '请选择状态', trigger: 'change' }]
};

/* ============ columns ============ */
const columns: DataTableColumns<any> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '用户名', key: 'username', minWidth: 120 },
  { title: '昵称', key: 'nickname', minWidth: 120 },
  { title: '邮箱', key: 'email', minWidth: 180 },
  { title: '手机号', key: 'phone', minWidth: 120 },
  {
    title: '角色',
    key: 'role',
    width: 100,
    render: row => {
      const role = row.role === 1 ? { label: '管理员', type: 'info' as const } : { label: '普通用户', type: 'success' as const };
      return h(NTag, { size: 'small', type: role.type }, { default: () => role.label });
    }
  },
  {
    title: '状态',
    key: 'status',
    width: 100,
    render: row => {
      const status = row.status === 1 ? { label: '启用', type: 'success' as const } : { label: '禁用', type: 'error' as const };
      return h(NTag, { size: 'small', type: status.type }, { default: () => status.label });
    }
  },
  { title: '创建时间', key: 'createTime', minWidth: 180 },
  {
    title: '操作',
    key: 'actions',
    width: 160,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
        h(NButton, { size: 'small', type: 'primary', onClick: () => openEdit(row) }, { default: () => '编辑' }),
        h(
          NButton,
          {
            size: 'small',
            type: 'error',
            onClick: () => handleDelete(row.id)
          },
          { default: () => '删除' }
        )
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
    if (keyword.value) params.keyword = keyword.value;
    if (filterRole.value !== null) params.role = filterRole.value;
    if (filterStatus.value !== null) params.status = filterStatus.value;

    const { data: response, error } = await fetchUserList(params) as any;
    if (!error) {
      tableData.value = response?.records || [];
      pagination.itemCount = response?.total || 0;
    }
  } catch (error) {
    window.$message?.error('获取用户列表失败');
  } finally {
    loading.value = false;
  }
}

function handleSearch() {
  pagination.page = 1;
  fetchData();
}

function openEdit(row: any) {
  editForm.value = {
    id: row.id,
    nickname: row.nickname || '',
    email: row.email || '',
    phone: row.phone || '',
    role: row.role ?? 0,
    status: row.status ?? 1
  };
  showModal.value = true;
}

async function handleEditSubmit() {
  try {
    await formRef.value?.validate();
  } catch {
    return;
  }

  submitting.value = true;
  try {
    await fetchUpdateUser(editForm.value.id, {
      nickname: editForm.value.nickname,
      email: editForm.value.email,
      phone: editForm.value.phone,
      role: editForm.value.role,
      status: editForm.value.status
    });
    window.$message?.success('修改成功');
    showModal.value = false;
    fetchData();
  } catch (error) {
    window.$message?.error('修改失败');
  } finally {
    submitting.value = false;
  }
}

function handleDelete(id: number) {
  window.$dialog?.warning({
    title: '确认删除',
    content: '确定删除该用户吗？此操作不可撤销。',
    positiveText: '确定',
    negativeText: '取消',
    onPositiveClick: async () => {
      try {
        await fetchDeleteUser(id);
        window.$message?.success('删除成功');
        fetchData();
      } catch (error) {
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
    <NCard title="用户管理" :bordered="false" class="sm:flex-1-hidden card-wrapper">
      <template #header-extra>
        <NSpace>
          <NInput
            v-model:value="keyword"
            placeholder="搜索用户名/昵称/手机号/邮箱"
            clearable
            style="width: 240px"
            @clear="handleSearch"
            @keyup.enter="handleSearch"
          />
          <NSelect
            v-model:value="filterRole"
            :options="roleFilterOptions"
            placeholder="角色"
            clearable
            style="width: 120px"
            @update:value="handleSearch"
          />
          <NSelect
            v-model:value="filterStatus"
            :options="statusFilterOptions"
            placeholder="状态"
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

    <!-- Edit Modal -->
    <NModal v-model:show="showModal" preset="card" title="编辑用户" style="width: 520px">
      <NForm ref="formRef" :model="editForm" :rules="formRules" label-placement="left" label-width="80px">
        <NFormItem label="昵称" path="nickname">
          <NInput v-model:value="editForm.nickname" placeholder="请输入昵称" />
        </NFormItem>
        <NFormItem label="邮箱" path="email">
          <NInput v-model:value="editForm.email" placeholder="请输入邮箱" />
        </NFormItem>
        <NFormItem label="手机号" path="phone">
          <NInput v-model:value="editForm.phone" placeholder="请输入手机号" />
        </NFormItem>
        <NFormItem label="角色" path="role">
          <NSelect v-model:value="editForm.role" :options="roleOptions" placeholder="请选择角色" />
        </NFormItem>
        <NFormItem label="状态" path="status">
          <NSelect v-model:value="editForm.status" :options="statusOptions" placeholder="请选择状态" />
        </NFormItem>
      </NForm>
      <template #footer>
        <NSpace justify="end">
          <NButton :disabled="submitting" @click="showModal = false">取消</NButton>
          <NButton type="primary" :loading="submitting" @click="handleEditSubmit">确定</NButton>
        </NSpace>
      </template>
    </NModal>
  </div>
</template>

<style scoped></style>
