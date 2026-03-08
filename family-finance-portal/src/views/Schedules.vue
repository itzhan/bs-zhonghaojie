<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { Message, Modal } from '@arco-design/web-vue'
import {
  getSchedules,
  createSchedule,
  updateSchedule,
  completeSchedule,
  deleteSchedule,
} from '@/api'
import {
  IconPlus,
  IconEdit,
  IconDelete,
  IconCheck,
  IconClockCircle,
  IconCalendar,
} from '@arco-design/web-vue/es/icon'
import { CalendarDays, Pencil } from 'lucide-vue-next'

/* ── State ────────────────────────────────────── */
const loading = ref(false)
const schedules = ref<any[]>([])
const modalVisible = ref(false)
const isEdit = ref(false)
const submitting = ref(false)
const editingId = ref<number | null>(null)

/* ── Filter ───────────────────────────────────── */
const statusFilter = ref<string>('all')
const filterOptions = [
  { label: '全部', value: 'all' },
  { label: '待办', value: 'pending' },
  { label: '已完成', value: 'completed' },
]

/* ── Repeat type config ───────────────────────── */
const repeatTypeMap: Record<number, string> = {
  0: '不重复',
  1: '每天',
  2: '每周',
  3: '每月',
  4: '每年',
}
const repeatTypeOptions = [
  { label: '不重复', value: 0 },
  { label: '每天', value: 1 },
  { label: '每周', value: 2 },
  { label: '每月', value: 3 },
  { label: '每年', value: 4 },
]

/* ── Form ─────────────────────────────────────── */
const defaultForm = () => ({
  title: '',
  content: '',
  remindDate: '',
  remindTime: '',
  repeatType: 0 as number,
})
const form = reactive(defaultForm())

const formRules = {
  title: [{ required: true, message: '请输入日程标题' }],
  remindDate: [{ required: true, message: '请选择提醒日期' }],
}

/* ── Computed ─────────────────────────────────── */
const filteredSchedules = computed(() => {
  if (statusFilter.value === 'all') return schedules.value
  if (statusFilter.value === 'pending') {
    return schedules.value.filter((s) => s.status === 0)
  }
  return schedules.value.filter((s) => s.status === 1)
})

const pendingCount = computed(() => {
  return schedules.value.filter((s) => s.status === 0).length
})
const completedCount = computed(() => {
  return schedules.value.filter((s) => s.status === 1).length
})

/* ── Helpers ──────────────────────────────────── */
function formatDate(str: string) {
  if (!str) return '—'
  return str.substring(0, 10)
}

function formatTime(str: string) {
  if (!str) return ''
  return str.substring(0, 5)
}

function isOverdue(s: any) {
  if (s.status === 1) return false
  if (!s.remindDate) return false
  return new Date(s.remindDate).getTime() < Date.now()
}

function isToday(str: string) {
  if (!str) return false
  const today = new Date().toISOString().substring(0, 10)
  return str.substring(0, 10) === today
}

/* ── API ──────────────────────────────────────── */
async function loadSchedules() {
  loading.value = true
  try {
    const res: any = await getSchedules({})
    if (res.code === 200) {
      schedules.value = res.data?.records || res.data || []
    }
  } catch {
    /* handled */
  } finally {
    loading.value = false
  }
}

function openAdd() {
  isEdit.value = false
  editingId.value = null
  Object.assign(form, defaultForm())
  modalVisible.value = true
}

function openEdit(s: any) {
  isEdit.value = true
  editingId.value = s.id
  Object.assign(form, {
    title: s.title,
    content: s.content || '',
    remindDate: s.remindDate || '',
    remindTime: s.remindTime || '',
    repeatType: s.repeatType ?? 0,
  })
  modalVisible.value = true
}

async function handleSubmit() {
  submitting.value = true
  try {
    let res: any
    if (isEdit.value && editingId.value) {
      res = await updateSchedule(editingId.value, { ...form })
    } else {
      res = await createSchedule({ ...form })
    }
    if (res.code === 200) {
      Message.success(isEdit.value ? '更新成功' : '创建成功')
      modalVisible.value = false
      await loadSchedules()
    } else {
      Message.error(res.message || '操作失败')
    }
  } catch {
    /* handled */
  } finally {
    submitting.value = false
  }
}

async function handleComplete(s: any) {
  try {
    const res: any = await completeSchedule(s.id)
    if (res.code === 200) {
      Message.success('已完成')
      await loadSchedules()
    } else {
      Message.error(res.message || '操作失败')
    }
  } catch {
    /* handled */
  }
}

function handleDelete(s: any) {
  Modal.warning({
    title: '确认删除',
    content: `确定要删除日程「${s.title}」吗？`,
    okText: '删除',
    cancelText: '取消',
    hideCancel: false,
    onOk: async () => {
      try {
        const res: any = await deleteSchedule(s.id)
        if (res.code === 200) {
          Message.success('删除成功')
          await loadSchedules()
        } else {
          Message.error(res.message || '删除失败')
        }
      } catch {
        /* handled */
      }
    },
  })
}

onMounted(loadSchedules)
</script>

<template>
  <div class="schedules-page">
    <!-- Header -->
    <div class="page-header">
      <h2 class="page-heading">
        <CalendarDays :size="20" class="heading-icon" />
        日程提醒
      </h2>
      <a-button type="primary" @click="openAdd" size="large">
        <template #icon><icon-plus /></template>
        新建日程
      </a-button>
    </div>

    <!-- Stats & Filter Bar -->
    <div class="warm-card filter-bar">
      <div class="stats-chips">
        <div class="stat-chip">
          <span class="stat-chip-num" style="color: #FF8C42">{{ pendingCount }}</span>
          <span class="stat-chip-label">待办</span>
        </div>
        <div class="stat-chip">
          <span class="stat-chip-num" style="color: #52C41A">{{ completedCount }}</span>
          <span class="stat-chip-label">已完成</span>
        </div>
      </div>
      <a-radio-group
        v-model="statusFilter"
        type="button"
        @change="() => {}"
      >
        <a-radio v-for="opt in filterOptions" :key="opt.value" :value="opt.value">
          {{ opt.label }}
        </a-radio>
      </a-radio-group>
    </div>

    <!-- Schedule List -->
    <a-spin :loading="loading" style="width: 100%">
      <div v-if="filteredSchedules.length" class="schedule-list">
        <div
          v-for="s in filteredSchedules"
          :key="s.id"
          class="schedule-card warm-card"
          :class="{
            'schedule-card--done': s.status === 1,
            'schedule-card--overdue': isOverdue(s),
            'schedule-card--today': isToday(s.remindDate) && s.status === 0,
          }"
        >
          <!-- Left: Status indicator -->
          <div
            class="schedule-status-dot"
            :style="{ background: s.status === 1 ? '#52C41A' : isOverdue(s) ? '#F5222D' : '#FF8C42' }"
          />

          <!-- Center: Content -->
          <div class="schedule-body">
            <div class="schedule-title-row">
              <span
                class="schedule-title"
                :class="{ 'schedule-title--done': s.status === 1 }"
              >
                {{ s.title }}
              </span>
              <div class="schedule-tags">
                <a-tag v-if="s.status === 1" size="small" color="green">已完成</a-tag>
                <a-tag v-else-if="isOverdue(s)" size="small" color="red">已逾期</a-tag>
                <a-tag v-else-if="isToday(s.remindDate)" size="small" color="orangered">今天</a-tag>
                <a-tag v-if="s.repeatType" size="small" color="arcoblue">
                  {{ repeatTypeMap[s.repeatType] || '重复' }}
                </a-tag>
              </div>
            </div>
            <div v-if="s.content" class="schedule-content">{{ s.content }}</div>
            <div class="schedule-meta">
              <span class="schedule-meta-item">
                <icon-calendar /> {{ formatDate(s.remindDate) }}
              </span>
              <span v-if="s.remindTime" class="schedule-meta-item">
                <icon-clock-circle /> {{ formatTime(s.remindTime) }}
              </span>
            </div>
          </div>

          <!-- Right: Actions -->
          <div class="schedule-actions">
            <a-button
              v-if="s.status === 0"
              type="outline"
              size="small"
              status="success"
              @click="handleComplete(s)"
            >
              <template #icon><icon-check /></template>
              完成
            </a-button>
            <a-button type="text" size="small" @click="openEdit(s)">
              <template #icon><icon-edit /></template>
            </a-button>
            <a-button type="text" size="small" status="danger" @click="handleDelete(s)">
              <template #icon><icon-delete /></template>
            </a-button>
          </div>
        </div>
      </div>
      <a-empty v-else description="暂无日程，点击上方按钮新建一个～" />
    </a-spin>

    <!-- Add/Edit Modal -->
    <a-modal
      v-model:visible="modalVisible"
      :ok-loading="submitting"
      :ok-text="isEdit ? '更新' : '创建'"
      cancel-text="取消"
      :width="480"
      @ok="handleSubmit"
      unmount-on-close
    >
      <template #title>
        <div class="modal-title">
          <component :is="isEdit ? Pencil : CalendarDays" :size="16" :stroke-width="2.2" />
          {{ isEdit ? '编辑日程' : '新建日程' }}
        </div>
      </template>
      <a-form :model="form" :rules="formRules" layout="vertical">
        <a-form-item label="标题" field="title">
          <a-input v-model="form.title" placeholder="如：交房租" allow-clear />
        </a-form-item>

        <a-form-item label="内容">
          <a-textarea
            v-model="form.content"
            placeholder="详细描述..."
            :max-length="500"
            show-word-limit
            :auto-size="{ minRows: 2, maxRows: 5 }"
          />
        </a-form-item>

        <div style="display: flex; gap: 12px">
          <a-form-item label="提醒日期" field="remindDate" style="flex: 1">
            <a-date-picker
              v-model="form.remindDate"
              style="width: 100%"
              placeholder="选择日期"
            />
          </a-form-item>
          <a-form-item label="提醒时间" style="flex: 1">
            <a-time-picker
              v-model="form.remindTime"
              style="width: 100%"
              placeholder="选择时间"
              format="HH:mm"
            />
          </a-form-item>
        </div>

        <a-form-item label="重复类型">
          <a-select v-model="form.repeatType" placeholder="选择重复方式">
            <a-option
              v-for="opt in repeatTypeOptions"
              :key="opt.value"
              :value="opt.value"
              :label="opt.label"
            />
          </a-select>
        </a-form-item>
      </a-form>
    </a-modal>
  </div>
</template>

<style scoped>
.schedules-page {
  max-width: 900px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
}
.page-heading {
  font-size: 20px;
  font-weight: 700;
  color: var(--color-text);
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.heading-icon {
  color: var(--color-primary);
}

/* ── Filter Bar ───────────────────────────────── */
.filter-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 12px;
  margin-bottom: 20px;
  padding: 16px 20px;
}
.stats-chips {
  display: flex;
  gap: 20px;
}
.stat-chip {
  display: flex;
  align-items: baseline;
  gap: 4px;
}
.stat-chip-num {
  font-size: 22px;
  font-weight: 700;
}
.stat-chip-label {
  font-size: 13px;
  color: var(--color-text-light);
}

/* ── Schedule List ────────────────────────────── */
.schedule-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.schedule-card {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  padding: 18px 20px;
  transition: transform 0.15s, box-shadow 0.15s;
}
.schedule-card:hover {
  transform: translateX(4px);
  box-shadow: var(--shadow-md);
}
.schedule-card--done {
  opacity: 0.65;
  border-left: 3px solid #52C41A;
}
.schedule-card--overdue {
  border-left: 3px solid #F5222D;
}
.schedule-card--today {
  border-left: 3px solid #FF8C42;
  background: linear-gradient(135deg, #FFF8F0, #FFF4E8);
}

.schedule-status-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  margin-top: 6px;
  flex-shrink: 0;
}

.schedule-body {
  flex: 1;
  min-width: 0;
}
.schedule-title-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  margin-bottom: 4px;
}
.schedule-title {
  font-size: 16px;
  font-weight: 600;
  color: var(--color-text);
}
.schedule-title--done {
  text-decoration: line-through;
  color: var(--color-text-light);
}
.schedule-tags {
  display: flex;
  gap: 4px;
}
.schedule-content {
  font-size: 13px;
  color: var(--color-text-secondary);
  margin-bottom: 6px;
  line-height: 1.5;
}
.schedule-meta {
  display: flex;
  align-items: center;
  gap: 16px;
}
.schedule-meta-item {
  font-size: 12px;
  color: var(--color-text-light);
  display: flex;
  align-items: center;
  gap: 4px;
}

.schedule-actions {
  display: flex;
  align-items: center;
  gap: 4px;
  flex-shrink: 0;
}
.modal-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

/* ── Responsive ────────────────────────────────── */
@media (max-width: 768px) {
  .page-heading {
    font-size: 18px;
  }
  .filter-bar {
    flex-direction: column;
    align-items: stretch;
    padding: 12px 14px;
  }
  .schedule-card {
    flex-direction: column;
    gap: 12px;
    padding: 14px 16px;
  }
  .schedule-actions {
    align-self: flex-end;
  }
  .schedule-title {
    font-size: 15px;
  }
  .stat-chip-num {
    font-size: 18px;
  }
}
</style>
