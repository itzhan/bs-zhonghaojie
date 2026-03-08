<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useWindowSize } from '@vueuse/core'
import { useUserStore } from '@/stores/user'
import { getUnreadCount } from '@/api'
import {
  IconHome,
  IconEdit,
  IconBook,
  IconCalendar,
  IconBulb,
  IconBarChart,
  IconClockCircle,
  IconNotification,
  IconUser,
  IconPoweroff,
  IconApps,
} from '@arco-design/web-vue/es/icon'
import { House } from 'lucide-vue-next'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const { width } = useWindowSize()

const isMobile = computed(() => width.value <= 768)
const moreDrawerVisible = ref(false)
const unreadCount = ref(0)

const selectedKeys = computed(() => {
  const name = route.name as string
  return name ? [name] : ['Dashboard']
})

const menuItems = [
  { key: 'Dashboard', icon: IconHome, label: '首页概览', path: '/dashboard' },
  { key: 'Transactions', icon: IconEdit, label: '记账', path: '/transactions' },
  { key: 'Accounts', icon: IconBook, label: '账户管理', path: '/accounts' },
  { key: 'Budgets', icon: IconCalendar, label: '预算管理', path: '/budgets' },
  { key: 'Savings', icon: IconBulb, label: '储蓄目标', path: '/savings' },
  { key: 'Statistics', icon: IconBarChart, label: '统计报表', path: '/statistics' },
  { key: 'Schedules', icon: IconClockCircle, label: '日程提醒', path: '/schedules' },
  { key: 'Notifications', icon: IconNotification, label: '消息通知', path: '/notifications' },
  { key: 'Profile', icon: IconUser, label: '个人中心', path: '/profile' },
]

/* Mobile bottom tab items (max 4 + more) */
const bottomTabs = [
  { key: 'Dashboard', icon: IconHome, label: '首页', path: '/dashboard' },
  { key: 'Transactions', icon: IconEdit, label: '记账', path: '/transactions' },
  { key: 'Statistics', icon: IconBarChart, label: '统计', path: '/statistics' },
  { key: 'more', icon: IconApps, label: '更多', path: '' },
]

/* Items shown in the "more" drawer */
const moreMenuItems = menuItems.filter(
  (m) => !['Dashboard', 'Transactions', 'Statistics'].includes(m.key),
)

function onMenuClick(key: string) {
  const item = menuItems.find((m) => m.key === key)
  if (item) router.push(item.path)
}

function onTabClick(tab: (typeof bottomTabs)[0]) {
  if (tab.key === 'more') {
    moreDrawerVisible.value = true
    return
  }
  router.push(tab.path)
}

function onMoreMenuClick(item: (typeof menuItems)[0]) {
  moreDrawerVisible.value = false
  router.push(item.path)
}

function isTabActive(tab: (typeof bottomTabs)[0]) {
  if (tab.key === 'more') {
    return moreMenuItems.some((m) => m.key === route.name)
  }
  return route.name === tab.key
}

async function fetchUnread() {
  try {
    const res: any = await getUnreadCount()
    if (res.code === 200) unreadCount.value = res.data ?? 0
  } catch {
    /* silent */
  }
}

function handleLogout() {
  userStore.clearToken()
  router.push('/login')
}

onMounted(() => {
  userStore.fetchUser()
  fetchUnread()
})
</script>

<template>
  <a-layout class="main-layout">
    <!-- Sidebar (Desktop only) -->
    <a-layout-sider
      v-if="!isMobile"
      :width="240"
      :hide-trigger="true"
      class="layout-sidebar"
    >
      <!-- Logo -->
      <div class="sidebar-logo">
        <div class="logo-icon">
          <House :size="22" :stroke-width="2.2" />
        </div>
        <span class="logo-text">家庭智能财务</span>
      </div>

      <!-- Menu -->
      <a-menu
        :selected-keys="selectedKeys"
        @menu-item-click="onMenuClick"
        class="sidebar-menu"
        :style="{ background: 'transparent' }"
      >
        <a-menu-item v-for="item in menuItems" :key="item.key">
          <template #icon>
            <component :is="item.icon" />
          </template>
          {{ item.label }}
          <template v-if="item.key === 'Notifications' && unreadCount > 0" #suffix>
            <a-badge :count="unreadCount" :dot-style="{ background: '#4CACBC' }" />
          </template>
        </a-menu-item>
      </a-menu>
    </a-layout-sider>

    <!-- Right area -->
    <a-layout class="layout-right">
      <!-- Header -->
      <a-layout-header class="layout-header">
        <div class="header-left">
          <!-- Mobile: show logo icon -->
          <div v-if="isMobile" class="mobile-logo-mini">
            <div class="logo-icon logo-icon--small">
              <House :size="16" :stroke-width="2.2" />
            </div>
          </div>
          <h3 class="page-title">{{ (route.meta.title as string) || '首页' }}</h3>
        </div>
        <div class="header-right">
          <!-- Notification bell -->
          <a-badge :count="unreadCount" :offset="[-2, 2]" @click="router.push('/notifications')">
            <a-button shape="circle" class="header-icon-btn">
              <icon-notification />
            </a-button>
          </a-badge>

          <!-- User dropdown -->
          <a-dropdown trigger="click">
            <div class="user-info">
              <a-avatar :size="36" class="user-avatar">
                {{ userStore.userInfo?.nickname?.charAt(0) || 'U' }}
              </a-avatar>
              <span v-if="userStore.userInfo && !isMobile" class="user-name">
                {{ userStore.userInfo.nickname || userStore.userInfo.username }}
              </span>
            </div>
            <template #content>
              <a-doption @click="router.push('/profile')">
                <template #icon><icon-user /></template>
                个人中心
              </a-doption>
              <a-doption @click="handleLogout">
                <template #icon><icon-poweroff /></template>
                退出登录
              </a-doption>
            </template>
          </a-dropdown>
        </div>
      </a-layout-header>

      <!-- Content -->
      <a-layout-content class="layout-content" :class="{ 'layout-content--mobile': isMobile }">
        <router-view />
      </a-layout-content>
    </a-layout>

    <!-- Mobile Bottom Tab Bar -->
    <div v-if="isMobile" class="mobile-tab-bar">
      <div
        v-for="tab in bottomTabs"
        :key="tab.key"
        class="mobile-tab-item"
        :class="{ 'mobile-tab-item--active': isTabActive(tab) }"
        @click="onTabClick(tab)"
      >
        <component :is="tab.icon" class="mobile-tab-icon" />
        <span class="mobile-tab-label">{{ tab.label }}</span>
        <!-- Notification dot on more tab -->
        <span
          v-if="tab.key === 'more' && unreadCount > 0"
          class="mobile-tab-dot"
        />
      </div>
    </div>

    <!-- More Drawer (Mobile) -->
    <a-drawer
      v-model:visible="moreDrawerVisible"
      placement="bottom"
      :height="420"
      :footer="false"
      class="more-drawer"
    >
      <template #title>
        <span class="more-drawer-title">更多功能</span>
      </template>
      <div class="more-menu-grid">
        <div
          v-for="item in moreMenuItems"
          :key="item.key"
          class="more-menu-item"
          :class="{ 'more-menu-item--active': route.name === item.key }"
          @click="onMoreMenuClick(item)"
        >
          <div class="more-menu-icon-wrap">
            <component :is="item.icon" class="more-menu-icon" />
          </div>
          <span class="more-menu-label">{{ item.label }}</span>
          <!-- badge for notifications -->
          <a-badge
            v-if="item.key === 'Notifications' && unreadCount > 0"
            :count="unreadCount"
            class="more-menu-badge"
          />
        </div>
      </div>
      <div class="more-drawer-logout" @click="handleLogout">
        <icon-poweroff />
        <span>退出登录</span>
      </div>
    </a-drawer>
  </a-layout>
</template>

<style scoped>
.main-layout {
  height: 100vh;
  overflow: hidden;
}

/* ── Sidebar ───────────────────────────────── */
.layout-sidebar {
  background: linear-gradient(180deg, #1e2233 0%, #151823 100%) !important;
  display: flex;
  flex-direction: column;
  position: relative;
  box-shadow: 4px 0 24px rgba(0, 0, 0, 0.15);
  z-index: 10;
}

.sidebar-logo {
  display: flex;
  align-items: center;
  padding: 20px 24px;
  gap: 12px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
  min-height: 72px;
  transition: padding 0.3s ease;
}
.sidebar-logo--collapsed {
  padding: 20px 16px;
  justify-content: center;
}
.logo-icon {
  flex-shrink: 0;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #FF8C42, #E07030);
  border-radius: 10px;
  box-shadow: 0 4px 12px rgba(255, 140, 66, 0.3);
}
.logo-icon--small {
  width: 32px;
  height: 32px;
  border-radius: 8px;
}
.logo-icon :deep(svg) {
  color: #fff;
}
.logo-text {
  font-size: 17px;
  font-weight: 700;
  color: rgba(255, 255, 255, 0.95);
  white-space: nowrap;
  letter-spacing: 0.5px;
}

/* Menu overrides for dark sidebar */
.sidebar-menu {
  flex: 1;
  overflow-y: auto;
  padding: 12px 10px;
}
/* Force transparent background on all menu layers */
.sidebar-menu :deep(.arco-menu),
.sidebar-menu :deep(.arco-menu-inner),
.sidebar-menu :deep(.arco-menu-pop),
.sidebar-menu:deep() {
  background: transparent !important;
  background-color: transparent !important;
  border-right: none !important;
}
/* Default menu item style: semi-transparent white text */
.sidebar-menu :deep(.arco-menu-item),
.sidebar-menu :deep(.arco-menu-item .arco-menu-item-inner),
.sidebar-menu :deep(.arco-menu-inline-header),
.sidebar-menu :deep(.arco-menu-inline-header .arco-menu-item-inner) {
  color: rgba(255, 255, 255, 0.6) !important;
  border-radius: 10px !important;
  margin-bottom: 4px;
  padding: 0 16px;
  height: 44px;
  line-height: 44px;
  transition: all 0.25s ease;
  font-size: 14px;
}
/* Hover state: slightly brighter */
.sidebar-menu :deep(.arco-menu-item:hover),
.sidebar-menu :deep(.arco-menu-item:hover .arco-menu-item-inner) {
  background: rgba(255, 255, 255, 0.06) !important;
  background-color: rgba(255, 255, 255, 0.06) !important;
  color: rgba(255, 255, 255, 0.9) !important;
}
/* Selected state: warm orange accent — only on OUTER element */
.sidebar-menu :deep(.arco-menu-item.arco-menu-selected) {
  background: rgba(255, 140, 66, 0.15) !important;
  background-color: rgba(255, 140, 66, 0.15) !important;
  color: #FF8C42 !important;
  font-weight: 600;
  box-shadow: inset 3px 0 0 #FF8C42;
}
/* Inner element: transparent, only inherit color */
.sidebar-menu :deep(.arco-menu-item.arco-menu-selected .arco-menu-item-inner) {
  background: transparent !important;
  background-color: transparent !important;
  color: #FF8C42 !important;
  font-weight: 600;
}
/* Force icon colors to inherit */
.sidebar-menu :deep(.arco-menu-icon),
.sidebar-menu :deep(.arco-icon),
.sidebar-menu :deep(.arco-menu-icon-suffix),
.sidebar-menu :deep(.arco-menu-item .arco-icon),
.sidebar-menu :deep(svg) {
  color: inherit !important;
}
/* Tooltip text for collapsed sidebar */
.sidebar-menu :deep(.arco-menu-collapsed .arco-menu-item) {
  color: rgba(255, 255, 255, 0.6) !important;
}


/* ── Header ──────────────────────────────────── */
.layout-right {
  background: var(--color-cream);
}
.layout-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 28px;
  height: 64px;
  background: #fff !important;
  border-bottom: 1px solid var(--color-border);
  box-shadow: 0 2px 8px rgba(255, 140, 66, 0.06);
}
.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}
.mobile-logo-mini {
  display: flex;
  align-items: center;
}
.page-title {
  font-size: 18px;
  font-weight: 600;
  color: var(--color-text);
}
.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
}
.header-icon-btn {
  border: none !important;
  background: var(--color-cream) !important;
  color: var(--color-text-secondary) !important;
  font-size: 18px;
  cursor: pointer;
  transition: all 0.2s;
}
.header-icon-btn:hover {
  background: var(--color-cream-dark) !important;
  color: var(--color-primary) !important;
}
.user-info {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: var(--radius-sm);
  transition: background 0.2s;
}
.user-info:hover {
  background: var(--color-cream);
}
.user-avatar {
  background: linear-gradient(135deg, var(--color-primary), var(--color-primary-dark)) !important;
  color: #fff !important;
  font-weight: 600;
}
.user-name {
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text);
}

/* ── Content ─────────────────────────────────── */
.layout-content {
  padding: 24px;
  overflow-y: auto;
  background: var(--color-cream);
}
.layout-content--mobile {
  padding: 16px;
  padding-bottom: 80px; /* space for bottom tab bar */
}

/* ── Mobile Bottom Tab Bar ────────────────────── */
.mobile-tab-bar {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: 64px;
  background: #fff;
  border-top: 1px solid var(--color-border);
  display: flex;
  align-items: center;
  justify-content: space-around;
  z-index: 100;
  box-shadow: 0 -2px 12px rgba(0, 0, 0, 0.06);
  padding-bottom: env(safe-area-inset-bottom, 0px);
}

.mobile-tab-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 2px;
  flex: 1;
  cursor: pointer;
  padding: 8px 0;
  position: relative;
  transition: all 0.2s;
}
.mobile-tab-icon {
  font-size: 22px;
  color: var(--color-text-light);
  transition: color 0.2s;
}
.mobile-tab-label {
  font-size: 11px;
  color: var(--color-text-light);
  transition: color 0.2s;
}
.mobile-tab-item--active .mobile-tab-icon {
  color: var(--color-primary);
}
.mobile-tab-item--active .mobile-tab-label {
  color: var(--color-primary);
  font-weight: 600;
}
.mobile-tab-dot {
  position: absolute;
  top: 6px;
  right: 50%;
  margin-right: -14px;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #F5222D;
}

/* ── More Drawer ─────────────────────────────── */
.more-drawer-title {
  font-size: 16px;
  font-weight: 600;
}
.more-menu-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px 12px;
  padding: 8px 0;
}
.more-menu-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  position: relative;
  padding: 8px;
  border-radius: var(--radius-sm);
  transition: background 0.2s;
}
.more-menu-item:active {
  background: var(--color-cream);
}
.more-menu-item--active .more-menu-icon-wrap {
  background: rgba(255, 140, 66, 0.15);
}
.more-menu-item--active .more-menu-icon {
  color: var(--color-primary) !important;
}
.more-menu-item--active .more-menu-label {
  color: var(--color-primary);
  font-weight: 600;
}
.more-menu-icon-wrap {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  background: var(--color-cream);
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s;
}
.more-menu-icon {
  font-size: 22px;
  color: var(--color-text-secondary);
}
.more-menu-label {
  font-size: 12px;
  color: var(--color-text-secondary);
  text-align: center;
}
.more-menu-badge {
  position: absolute;
  top: 0;
  right: 8px;
}

.more-drawer-logout {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-top: 24px;
  padding: 14px;
  border-radius: var(--radius-sm);
  border: 1px solid var(--color-border);
  color: #F5222D;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: background 0.2s;
}
.more-drawer-logout:active {
  background: #FFF0F0;
}

/* ── Mobile Header ───────────────────────────── */
@media (max-width: 768px) {
  .layout-header {
    padding: 0 16px;
    height: 56px;
  }
  .page-title {
    font-size: 16px;
  }
  .header-right {
    gap: 10px;
  }
}

/* ── Transitions ─────────────────────────────── */
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
