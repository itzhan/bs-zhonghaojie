import request from '@/utils/request'

/* ───────────────────── Auth ───────────────────── */

export const login = (username: string, password: string) =>
  request.post('/auth/login', { username, password })

export const register = (data: Record<string, any>) =>
  request.post('/auth/register', data)

export const getCurrentUser = () =>
  request.get('/users/current')

/* ───────────────────── User Profile ───────────────── */

export const updateProfile = (data: Record<string, any>) =>
  request.put('/users/profile', data)

export const changePassword = (data: Record<string, any>) =>
  request.put('/users/password', data)

/* ───────────────────── Account ───────────────────── */

export const getAccounts = () =>
  request.get('/accounts')

export const createAccount = (data: Record<string, any>) =>
  request.post('/accounts', data)

export const updateAccount = (id: number, data: Record<string, any>) =>
  request.put(`/accounts/${id}`, data)

export const deleteAccount = (id: number) =>
  request.delete(`/accounts/${id}`)

/* ───────────────────── Category ───────────────────── */

export const getCategoryTree = (type?: string) =>
  request.get('/categories/tree', { params: { type } })

export const createCategory = (data: Record<string, any>) =>
  request.post('/categories', data)

export const updateCategory = (id: number, data: Record<string, any>) =>
  request.put(`/categories/${id}`, data)

export const deleteCategory = (id: number) =>
  request.delete(`/categories/${id}`)

/* ───────────────────── Tag ───────────────────── */

export const getTags = () =>
  request.get('/tags')

export const createTag = (data: Record<string, any>) =>
  request.post('/tags', data)

export const updateTag = (id: number, data: Record<string, any>) =>
  request.put(`/tags/${id}`, data)

export const deleteTag = (id: number) =>
  request.delete(`/tags/${id}`)

/* ───────────────────── Transaction ───────────────────── */

/** params 可含 page, size, type, accountId, categoryId, startDate, endDate 等 */
export const getTransactions = (params: Record<string, any>) =>
  request.get('/transactions', { params })

export const createTransaction = (data: Record<string, any>) =>
  request.post('/transactions', data)

export const updateTransaction = (id: number, data: Record<string, any>) =>
  request.put(`/transactions/${id}`, data)

export const deleteTransaction = (id: number) =>
  request.delete(`/transactions/${id}`)

export const getTransactionDetail = (id: number) =>
  request.get(`/transactions/${id}`)

/* ───────────────────── Budget ───────────────────── */

export const getBudgets = (params: Record<string, any>) =>
  request.get('/budgets', { params })

export const createBudget = (data: Record<string, any>) =>
  request.post('/budgets', data)

export const updateBudget = (id: number, data: Record<string, any>) =>
  request.put(`/budgets/${id}`, data)

export const deleteBudget = (id: number) =>
  request.delete(`/budgets/${id}`)

/* ───────────────────── SavingsGoal ───────────────────── */

export const getSavingsGoals = () =>
  request.get('/savings-goals')

export const createSavingsGoal = (data: Record<string, any>) =>
  request.post('/savings-goals', data)

export const updateSavingsGoal = (id: number, data: Record<string, any>) =>
  request.put(`/savings-goals/${id}`, data)

export const deleteSavingsGoal = (id: number) =>
  request.delete(`/savings-goals/${id}`)

/** 存入金额（amount 单位：分） */
export const depositSavingsGoal = (id: number, amount: number) =>
  request.post(`/savings-goals/${id}/deposit`, { amount })

/* ───────────────────── Schedule ───────────────────── */

export const getSchedules = (params: Record<string, any>) =>
  request.get('/schedules', { params })

export const createSchedule = (data: Record<string, any>) =>
  request.post('/schedules', data)

export const updateSchedule = (id: number, data: Record<string, any>) =>
  request.put(`/schedules/${id}`, data)

export const completeSchedule = (id: number) =>
  request.put(`/schedules/${id}/complete`)

export const deleteSchedule = (id: number) =>
  request.delete(`/schedules/${id}`)

/** 获取即将到来的日程 */
export const getUpcoming = () =>
  request.get('/schedules/upcoming')

/* ───────────────────── Notification ───────────────────── */

export const getNotifications = (params: Record<string, any>) =>
  request.get('/notifications', { params })

export const getUnreadCount = () =>
  request.get('/notifications/unread-count')

export const markRead = (id: number) =>
  request.put(`/notifications/${id}/read`)

export const markAllRead = () =>
  request.put('/notifications/read-all')

export const deleteNotification = (id: number) =>
  request.delete(`/notifications/${id}`)

/* ───────────────────── Statistics ───────────────────── */

export const getOverview = () =>
  request.get('/statistics/overview')

export const getExpenseByCategory = (startDate: string, endDate: string) =>
  request.get('/statistics/expense-by-category', { params: { startDate, endDate } })

export const getTrend = (startDate: string, endDate: string) =>
  request.get('/statistics/trend', { params: { startDate, endDate } })
