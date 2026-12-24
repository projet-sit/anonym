import { api } from './client';
import type { PublicProfile } from './types';

export function getPublicProfile(identifier: string) {
  return api.get<PublicProfile>(`/public/profiles/${encodeURIComponent(identifier)}`);
}

export function getPublicLink(identifier: string) {
  return api.get<{ username: string; isActive: boolean }>(`/public/links/${encodeURIComponent(identifier)}`);
}

export function sendAnonymousMessage(identifier: string, content: string, senderSignature?: string) {
  return api.post<{ message: string; messageId: string }>(`/public/messages/${encodeURIComponent(identifier)}`, { content, senderSignature: senderSignature || null });
}
