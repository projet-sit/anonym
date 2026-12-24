import { api, setAccessToken } from './client';
import type { AuthResponse, UserProfile } from './types';

export async function login(emailOrUsername: string, password: string) {
  const result = await api.post<AuthResponse>('/auth/login', { emailOrUsername, password });
  setAccessToken(result.accessToken);
  return result;
}

export async function register(email: string, username: string, password: string) {
  const result = await api.post<AuthResponse>('/auth/register', { email, username, password });
  setAccessToken(result.accessToken);
  return result;
}

export async function requestPasswordReset(email: string) {
  return api.post<{ message: string }>('/auth/forgot-password', { email });
}

export async function getMyProfile() {
  return api.get<UserProfile>('/users/me');
}

export async function refreshSession(refreshToken?: string) {
  const result = await api.post<AuthResponse>('/auth/refresh', refreshToken ? { refreshToken } : undefined);
  setAccessToken(result.accessToken);
  return result;
}

export async function logout(refreshToken?: string) {
  try { await api.post('/auth/logout', refreshToken ? { refreshToken } : undefined); } finally { setAccessToken(null); }
}
