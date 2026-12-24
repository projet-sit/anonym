import { api } from './client';
import type { AnonymousLink, AppNotification, CurrentSubscription, MessagePage, UserSettings } from './types';

export function getMyLink() { return api.get<AnonymousLink>('/anonymous-links/me'); }
export function getMessages(params: { page?: number; size?: number; unreadOnly?: boolean; readOnly?: boolean } = {}) { const query = new URLSearchParams({ page: String(params.page ?? 0), size: String(params.size ?? 20) }); if (params.unreadOnly) query.set('unreadOnly', 'true'); if (params.readOnly) query.set('readOnly', 'true'); return api.get<MessagePage>(`/messages?${query}`); }
export function markMessageRead(id: string) { return api.patch(`/messages/${encodeURIComponent(id)}/read`); }
export function deleteMessage(id: string) { return api.delete(`/messages/${encodeURIComponent(id)}`); }
export function reportMessage(id: string, reason: string) { return api.post(`/messages/${encodeURIComponent(id)}/report?reason=${encodeURIComponent(reason)}`); }
export function getNotifications() { return api.get<AppNotification[]>('/notifications?size=30'); }
export function getUnreadNotificationCount() { return api.get<number>('/notifications/unread-count'); }
export function markNotificationRead(id: string) { return api.patch(`/notifications/${encodeURIComponent(id)}/read`); }
export function getSubscription() { return api.get<CurrentSubscription>('/subscriptions/me'); }
export function updateProfile(body: { username?: string; displayName?: string; biography?: string; avatarUrl?: string | null }) { return api.put('/users/me', body); }
export function toggleLink(active: boolean) { return api.patch<AnonymousLink>('/anonymous-links/status', { active }); }
export function getSettings() { return api.get<UserSettings>('/users/me/settings'); }
export function updateSettings(body: Partial<UserSettings>) { return api.patch<UserSettings>('/users/me/settings', body); }
