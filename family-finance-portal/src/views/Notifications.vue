<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { getNotifications, markRead, markAllRead, deleteNotification, getUnreadCount } from '@/api'

const loading = ref(false)
const list = ref<any[]>([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const typeFilter = ref<number>(0)
const unreadCount = ref(0)

const typeMap: Record<number, { label: string; color: string }> = {
  1: { label: '系统通知', color: '#4CACBC' },
  2: { label: '预算预警', color: '#FF8C42' },
  3: { label: '日程提醒', color: '#67C23A' },
  4: { label: '审核通知', color: '#409EFF' }
}

async function fetchData() {
  loading.value = true
  try {
    const params: Record<string, any> = { page: page.value, size: size.value }
    if (typeFilter.value) params.type = typeFilter.value
    const res: any = await getNotifications(params)
    if (res.code === 200) {
      list.value = res.data?.records || []
      total.value = res.data?.total || 0
    }
  } finally {
    loading.value = false
  }
}

async function fetchUnread() {
  const res: any = await getUnreadCount()
  if (res.code === 200) unreadCount.value = res.data || 0
}

async function handleMarkRead(id: number) {
  await markRead(id)
  fetchData()
  fetchUnread()
}

async function handleMarkAllRead() {
  await markAllRead()
  fetchData()
  fetchUnread()
}

async function handleDelete(id: number) {
  await deleteNotification(id)
  fetchData()
  fetchUnread()
}

onMounted(() => { fetchData(); fetchUnread() })
</script>

<template>
  <div class="notifications-page">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px">
      <h2 style="margin: 0; color: #333">消息通知</h2>
      <div style="display: flex; gap: 12px; align-items: center">
        <a-badge :count="unreadCount" :offset="[-5, 0]">
          <span style="font-size: 14px; color: #666">未读消息</span>
        </a-badge>
        <a-button type="text" @click="handleMarkAllRead" :disabled="unreadCount === 0">全部已读</a-button>
      </div>
    </div>

    <div style="margin-bottom: 16px">
      <a-radio-group v-model="typeFilter" type="button" @change="fetchData">
        <a-radio :value="0">全部</a-radio>
        <a-radio :value="1">系统通知</a-radio>
        <a-radio :value="2">预算预警</a-radio>
        <a-radio :value="3">日程提醒</a-radio>
        <a-radio :value="4">审核通知</a-radio>
      </a-radio-group>
    </div>

    <a-spin :loading="loading" style="width: 100%">
      <div v-if="list.length === 0" style="text-align: center; padding: 60px; color: #999">
        暂无通知
      </div>
      <div v-for="item in list" :key="item.id" class="notification-card" :class="{ unread: item.isRead === 0 }">
        <div style="display: flex; justify-content: space-between; align-items: flex-start">
          <div style="flex: 1">
            <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 8px">
              <span v-if="item.isRead === 0" style="width: 8px; height: 8px; border-radius: 50%; background: #FF8C42; display: inline-block"></span>
              <a-tag :color="typeMap[item.type]?.color || '#999'" size="small">{{ typeMap[item.type]?.label || '未知' }}</a-tag>
              <span style="font-weight: 600; color: #333">{{ item.title }}</span>
            </div>
            <p style="color: #666; margin: 0 0 8px 0; font-size: 14px">{{ item.content }}</p>
            <span style="color: #999; font-size: 12px">{{ item.createTime }}</span>
          </div>
          <div style="display: flex; gap: 8px">
            <a-button v-if="item.isRead === 0" type="text" size="small" @click="handleMarkRead(item.id)">标为已读</a-button>
            <a-popconfirm content="确定删除此通知？" @ok="handleDelete(item.id)">
              <a-button type="text" size="small" status="danger">删除</a-button>
            </a-popconfirm>
          </div>
        </div>
      </div>
    </a-spin>

    <div v-if="total > size" style="margin-top: 16px; display: flex; justify-content: center">
      <a-pagination v-model:current="page" :total="total" :page-size="size" @change="fetchData" show-total />
    </div>
  </div>
</template>

<style scoped>
.notifications-page {
  padding: 20px;
}
.notification-card {
  background: white;
  border: 1px solid #F0E6DA;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
  transition: all 0.2s;
}
.notification-card.unread {
  background: #FFF8F0;
  border-color: #FF8C42;
  border-left: 3px solid #FF8C42;
}
.notification-card:hover {
  box-shadow: 0 4px 12px rgba(255, 140, 66, 0.15);
}

@media (max-width: 768px) {
  .notifications-page {
    padding: 12px;
  }
  .notifications-page > div:first-child {
    flex-direction: column;
    align-items: flex-start !important;
    gap: 10px;
  }
  .notification-card {
    padding: 12px;
  }
  .notification-card > div {
    flex-direction: column !important;
    gap: 10px;
  }
  .notification-card > div > div:last-child {
    align-self: flex-end;
  }
}
</style>
