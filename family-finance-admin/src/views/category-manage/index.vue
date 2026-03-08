<script setup lang="ts">
import { h, onMounted, reactive, ref, computed } from 'vue';
import type { DataTableColumns } from 'naive-ui';
import {
  NCard,
  NButton,
  NDataTable,
  NModal,
  NForm,
  NFormItem,
  NInput,
  NSelect,
  NInputNumber,
  NSpace,
  NPopconfirm,
  NTag
} from 'naive-ui';
import { Icon } from '@iconify/vue';
import {
  fetchCategoryTree,
  fetchCreateCategory,
  fetchUpdateCategory,
  fetchDeleteCategory
} from '@/service/api';

defineOptions({ name: 'CategoryManage' });

/* ============ types ============ */
interface CategoryNode {
  id: number;
  name: string;
  type: number;
  icon?: string;
  sortOrder: number;
  userId?: number | null;
  children?: CategoryNode[];
}

/* ============ state ============ */
const loading = ref(false);
const submitLoading = ref(false);
const treeData = ref<CategoryNode[]>([]);
const showModal = ref(false);
const isEdit = ref(false);
const editId = ref<number | null>(null);
const filterType = ref<number | null>(null);

const formModel = reactive({
  parentId: null as number | null,
  name: '',
  type: 1,
  icon: '',
  sortOrder: 0
});

const typeOptions = [
  { label: '全部', value: null },
  { label: '支出', value: 1 },
  { label: '收入', value: 2 }
];

const categoryTypeOptions = [
  { label: '支出', value: 1 },
  { label: '收入', value: 2 }
];

function resetForm() {
  formModel.parentId = null;
  formModel.name = '';
  formModel.type = 1;
  formModel.icon = '';
  formModel.sortOrder = 0;
}

/* ============ computed ============ */
const filteredTreeData = computed(() => {
  if (filterType.value === null) {
    return treeData.value;
  }
  return filterTreeData(treeData.value, filterType.value);
});

function filterTreeData(data: CategoryNode[], type: number): CategoryNode[] {
  return data
    .map(node => {
      const filteredChildren = node.children ? filterTreeData(node.children, type) : [];
      if (node.type === type || filteredChildren.length > 0) {
        return {
          ...node,
          children: filteredChildren.length > 0 ? filteredChildren : undefined
        };
      }
      return null;
    })
    .filter((node): node is CategoryNode => node !== null);
}

// Flatten tree for parent select options
const parentOptions = computed(() => {
  const options: Array<{ label: string; value: number; disabled?: boolean }> = [
    { label: '顶级分类', value: 0 }
  ];
  const flatten = (nodes: CategoryNode[], level = 0): void => {
    nodes.forEach(node => {
      if (isEdit.value && editId.value === node.id) {
        return; // Don't allow selecting self or descendants
      }
      const prefix = '  '.repeat(level);
      options.push({
        label: `${prefix}${node.name}`,
        value: node.id,
        disabled: isEdit.value && editId.value === node.id
      });
      if (node.children) {
        flatten(node.children, level + 1);
      }
    });
  };
  flatten(treeData.value);
  return options;
});

/* ============ columns ============ */
const columns: DataTableColumns<CategoryNode> = [
  { title: 'ID', key: 'id', width: 80 },
  { title: '名称', key: 'name', minWidth: 150 },
  {
    title: '类型',
    key: 'type',
    width: 100,
    render: row => {
      const typeMap: Record<number, { label: string; type: 'error' | 'success' }> = {
        1: { label: '支出', type: 'error' },
        2: { label: '收入', type: 'success' }
      };
      const t = typeMap[row.type] || { label: '未知', type: 'default' as const };
      return h(NTag, { size: 'small', type: t.type }, { default: () => t.label });
    }
  },
  {
    title: '图标',
    key: 'icon',
    width: 100,
    render: row => {
      if (row.icon) {
        const icon = row.icon.includes(':') ? row.icon : `lucide:${row.icon}`;
        return h(Icon, { icon, style: { fontSize: '18px' } });
      }
      return h('span', { class: 'text-gray-400' }, '—');
    }
  },
  { title: '排序', key: 'sortOrder', width: 80 },
  {
    title: '创建人',
    key: 'userId',
    width: 100,
    render: row => {
      return h(NTag, { size: 'small', type: row.userId ? 'default' : 'info' }, () =>
        row.userId ? '用户' : '系统默认'
      );
    }
  },
  {
    title: '操作',
    key: 'actions',
    width: 200,
    fixed: 'right',
    render: row =>
      h(NSpace, { size: 8 }, () => [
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
            default: () => '确定删除该分类吗？此操作不可撤销。'
          }
        )
      ])
  }
];

/* ============ methods ============ */
async function fetchData() {
  loading.value = true;
  const { data, error } = await fetchCategoryTree(filterType.value || undefined);
  loading.value = false;
  if (error) {
    window.$message?.error('获取数据失败');
    return;
  }
  treeData.value = data || [];
}

function handleAdd() {
  isEdit.value = false;
  editId.value = null;
  resetForm();
  formModel.type = filterType.value || 1;
  showModal.value = true;
}

function handleEdit(row: CategoryNode) {
  isEdit.value = true;
  editId.value = row.id;
  formModel.parentId = null; // Will need to get parentId from backend or calculate
  formModel.name = row.name || '';
  formModel.type = row.type;
  formModel.icon = row.icon || '';
  formModel.sortOrder = row.sortOrder || 0;
  showModal.value = true;
}

async function handleSubmit() {
  if (!formModel.name.trim()) {
    window.$message?.warning('请输入分类名称');
    return;
  }

  submitLoading.value = true;
  const submitData: any = {
    name: formModel.name.trim(),
    type: formModel.type,
    icon: formModel.icon.trim() || null,
    sortOrder: formModel.sortOrder
  };
  
  if (formModel.parentId !== null && formModel.parentId !== 0) {
    submitData.parentId = formModel.parentId;
  }

  let result;
  if (isEdit.value && editId.value !== null) {
    result = await fetchUpdateCategory(editId.value, submitData);
  } else {
    result = await fetchCreateCategory(submitData);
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
  const { error } = await fetchDeleteCategory(id);
  if (error) {
    window.$message?.error('删除失败');
    return;
  }
  window.$message?.success('删除成功');
  fetchData();
}

function handleTypeFilterChange() {
  fetchData();
}

/* ============ init ============ */
onMounted(() => {
  fetchData();
});
</script>

<template>
  <NSpace vertical :size="16">
    <NCard :bordered="false" class="card-wrapper">
      <NForm inline label-placement="left" :show-feedback="false">
        <NFormItem label="类型筛选">
          <NSelect
            v-model:value="filterType"
            :options="typeOptions"
            placeholder="选择类型"
            clearable
            style="width: 150px"
            @update:value="handleTypeFilterChange"
          />
        </NFormItem>
        <NFormItem>
          <NSpace>
            <NButton type="primary" @click="handleAdd">
              <template #icon><icon-mdi-plus /></template>
              新增分类
            </NButton>
          </NSpace>
        </NFormItem>
      </NForm>
    </NCard>

    <NCard title="分类列表" :bordered="false" class="card-wrapper">
      <NDataTable
        :columns="columns"
        :data="filteredTreeData"
        :loading="loading"
        :row-key="(row: CategoryNode) => row.id"
        :scroll-x="900"
        default-expand-all
        :pagination="false"
      />
    </NCard>

    <!-- Create/Edit Modal -->
    <NModal v-model:show="showModal" :mask-closable="false">
      <NCard
        style="width: 520px"
        :title="isEdit ? '编辑分类' : '新增分类'"
        :bordered="false"
        closable
        @close="showModal = false"
      >
        <NForm :model="formModel" label-placement="left" label-width="80">
          <NFormItem label="父分类">
            <NSelect
              v-model:value="formModel.parentId"
              :options="parentOptions"
              placeholder="选择父分类（留空为顶级）"
              clearable
              style="width: 100%"
            />
          </NFormItem>
          <NFormItem label="名称" required>
            <NInput v-model:value="formModel.name" placeholder="请输入分类名称" />
          </NFormItem>
          <NFormItem label="类型" required>
            <NSelect
              v-model:value="formModel.type"
              :options="categoryTypeOptions"
              placeholder="选择类型"
              style="width: 100%"
            />
          </NFormItem>
          <NFormItem label="图标">
            <NInput v-model:value="formModel.icon" placeholder="请输入图标（如：lucide:wallet 或 wallet）" />
          </NFormItem>
          <NFormItem label="排序">
            <NInputNumber
              v-model:value="formModel.sortOrder"
              :min="0"
              placeholder="数值越小越靠前"
              style="width: 100%"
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
  </NSpace>
</template>

<style scoped></style>
