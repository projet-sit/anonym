export type PublicProfile = {
  username: string;
  displayName: string | null;
  avatarUrl: string | null;
  biography: string | null;
  isActive: boolean;
};

export type AuthResponse = {
  accessToken: string;
  refreshToken?: string;
  tokenType: string;
  username: string;
  email: string;
  role: string;
};

export type UserProfile = PublicProfile & {
  id: string;
  email: string;
  publicLink: string | null;
  createdAt: string;
};

export type AnonymousLink = { publicToken: string; linkUrl: string; isActive: boolean };
export type AnonymMessage = { id: string; content: string; senderSignature: string | null; isRead: boolean; createdAt: string; readAt: string | null };
export type MessagePage = { content: AnonymMessage[]; totalPages: number; totalElements: number; currentPage: number };
export type AppNotification = { id: string; title: string; body: string | null; isRead: boolean; type: string; data: string; createdAt: string };
export type CurrentSubscription = { plan: string; status: string; expiresAt: string | null };
export type UserSettings = { theme: 'light' | 'dark' | 'system'; notificationPreferences: Record<string, boolean>; privacyPreferences: Record<string, boolean> };
