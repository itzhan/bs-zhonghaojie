import { request } from '../request';

// ==================== 用户管理 ====================
/** 分页查询用户 */
export function fetchUserList(params: { page: number; size: number; keyword?: string; role?: number; status?: number }) {
  return request({ url: '/users', method: 'get', params });
}
/** 获取用户详情 */
export function fetchUserDetail(id: number) {
  return request({ url: `/users/${id}`, method: 'get' });
}
/** 更新用户 */
export function fetchUpdateUser(id: number, data: any) {
  return request({ url: `/users/${id}`, method: 'put', data });
}
/** 删除用户 */
export function fetchDeleteUser(id: number) {
  return request({ url: `/users/${id}`, method: 'delete' });
}

// ==================== 家庭管理 ====================
export function fetchFamilyList(params: { page: number; size: number; keyword?: string }) {
  return request({ url: '/families', method: 'get', params });
}
export function fetchFamilyDetail(id: number) {
  return request({ url: `/families/${id}`, method: 'get' });
}
export function fetchCreateFamily(data: any) {
  return request({ url: '/families', method: 'post', data });
}
export function fetchUpdateFamily(id: number, data: any) {
  return request({ url: `/families/${id}`, method: 'put', data });
}
export function fetchDeleteFamily(id: number) {
  return request({ url: `/families/${id}`, method: 'delete' });
}
export function fetchFamilyMembers(id: number) {
  return request({ url: `/families/${id}/members`, method: 'get' });
}
export function fetchAddFamilyMember(familyId: number, userId: number) {
  return request({ url: `/families/${familyId}/members/${userId}`, method: 'post' });
}
export function fetchRemoveFamilyMember(familyId: number, userId: number) {
  return request({ url: `/families/${familyId}/members/${userId}`, method: 'delete' });
}

// ==================== 账户管理 ====================
export function fetchAccountList() {
  return request({ url: '/accounts', method: 'get' });
}
export function fetchAccountListByUser(userId: number) {
  return request({ url: `/accounts/user/${userId}`, method: 'get' });
}
export function fetchCreateAccount(data: any) {
  return request({ url: '/accounts', method: 'post', data });
}
export function fetchUpdateAccount(id: number, data: any) {
  return request({ url: `/accounts/${id}`, method: 'put', data });
}
export function fetchDeleteAccount(id: number) {
  return request({ url: `/accounts/${id}`, method: 'delete' });
}

// ==================== 分类管理 ====================
export function fetchCategoryTree(type?: number) {
  return request({ url: '/categories/tree/all', method: 'get', params: { type } });
}
export function fetchCategoryList(type?: number) {
  return request({ url: '/categories', method: 'get', params: { type } });
}
export function fetchCreateCategory(data: any) {
  return request({ url: '/categories', method: 'post', data });
}
export function fetchUpdateCategory(id: number, data: any) {
  return request({ url: `/categories/${id}`, method: 'put', data });
}
export function fetchDeleteCategory(id: number) {
  return request({ url: `/categories/${id}`, method: 'delete' });
}

// ==================== 标签管理 ====================
export function fetchTagList() {
  return request({ url: '/tags', method: 'get' });
}

// ==================== 交易记录管理 ====================
export function fetchTransactionList(params: any) {
  return request({ url: '/transactions/all', method: 'get', params });
}
export function fetchTransactionDetail(id: number) {
  return request({ url: `/transactions/${id}`, method: 'get' });
}
export function fetchAuditTransaction(id: number, data: { auditStatus: number; auditRemark?: string }) {
  return request({ url: `/transactions/${id}/audit`, method: 'put', data });
}
export function fetchDeleteTransaction(id: number) {
  return request({ url: `/transactions/${id}`, method: 'delete' });
}

// ==================== 预算管理 ====================
export function fetchBudgetList(params?: { year?: number; month?: number }) {
  return request({ url: '/budgets/all', method: 'get', params });
}
export function fetchCreateBudget(data: any) {
  return request({ url: '/budgets', method: 'post', data });
}
export function fetchUpdateBudget(id: number, data: any) {
  return request({ url: `/budgets/${id}`, method: 'put', data });
}
export function fetchDeleteBudget(id: number) {
  return request({ url: `/budgets/${id}`, method: 'delete' });
}

// ==================== 储蓄目标 ====================
export function fetchSavingsGoalList() {
  return request({ url: '/savings-goals/all', method: 'get' });
}
export function fetchCreateSavingsGoal(data: any) {
  return request({ url: '/savings-goals', method: 'post', data });
}
export function fetchUpdateSavingsGoal(id: number, data: any) {
  return request({ url: `/savings-goals/${id}`, method: 'put', data });
}
export function fetchDeleteSavingsGoal(id: number) {
  return request({ url: `/savings-goals/${id}`, method: 'delete' });
}

// ==================== 日程管理 ====================
export function fetchScheduleList(params: { page: number; size: number; status?: number }) {
  return request({ url: '/schedules/all', method: 'get', params });
}
export function fetchCreateSchedule(data: any) {
  return request({ url: '/schedules', method: 'post', data });
}
export function fetchUpdateSchedule(id: number, data: any) {
  return request({ url: `/schedules/${id}`, method: 'put', data });
}
export function fetchCompleteSchedule(id: number) {
  return request({ url: `/schedules/${id}/complete`, method: 'put' });
}
export function fetchDeleteSchedule(id: number) {
  return request({ url: `/schedules/${id}`, method: 'delete' });
}

// ==================== 通知管理 ====================
export function fetchNotificationList(params: { page: number; size: number; type?: number; isRead?: number }) {
  return request({ url: '/notifications/all', method: 'get', params });
}
export function fetchUnreadCount() {
  return request({ url: '/notifications/unread-count', method: 'get' });
}
export function fetchMarkNotificationRead(id: number) {
  return request({ url: `/notifications/${id}/read`, method: 'put' });
}
export function fetchMarkAllNotificationRead() {
  return request({ url: '/notifications/read-all', method: 'put' });
}
export function fetchDeleteNotification(id: number) {
  return request({ url: `/notifications/${id}`, method: 'delete' });
}

// ==================== 系统配置 ====================
export function fetchSystemConfigList() {
  return request({ url: '/system-configs', method: 'get' });
}
export function fetchCreateSystemConfig(data: any) {
  return request({ url: '/system-configs', method: 'post', data });
}
export function fetchUpdateSystemConfig(id: number, data: any) {
  return request({ url: `/system-configs/${id}`, method: 'put', data });
}
export function fetchDeleteSystemConfig(id: number) {
  return request({ url: `/system-configs/${id}`, method: 'delete' });
}

// ==================== 审计日志 ====================
export function fetchAuditLogList(params: any) {
  return request({ url: '/audit-logs', method: 'get', params });
}

// ==================== 数据统计 ====================
export function fetchOverview() {
  return request({ url: '/statistics/overview', method: 'get' });
}
export function fetchExpenseByCategory(startDate: string, endDate: string) {
  return request({ url: '/statistics/expense-by-category', method: 'get', params: { startDate, endDate } });
}
export function fetchTrend(startDate: string, endDate: string) {
  return request({ url: '/statistics/trend', method: 'get', params: { startDate, endDate } });
}
export function fetchAdminOverview() {
  return request({ url: '/statistics/admin-overview', method: 'get' });
}
