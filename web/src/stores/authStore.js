// src/stores/authStore.js
import { create } from 'zustand';
import { authApi } from '../api';
import { usersApi } from '../api';

const readUser = () => {
  try { return JSON.parse(localStorage.getItem('user')) || usersApi.me(); } catch { return null; }
};

export const useAuthStore = create((set) => ({
  token: localStorage.getItem('access_token') || null,
  user: null, // start null, load asynchronously
  loading: false,
  error: null,
  is_superuser: false,

  init: async () => {
    set({ loading: true });
    const token = localStorage.getItem('access_token');
    if (!token) return;
    try {
      const user = await usersApi.me(); // async fetch
      set({ user: user.data, token, is_superuser: user?.data.roles[0].is_superuser });
    } catch {
      set({ user: null, token: null });
      localStorage.clear();
    } finally {
      set({ loading: false });
    }
  },

  login: async (username, password) => {
    set({ loading: true, error: null });
    try {
      const res = await authApi.login(username, password);

      // Handle cases where API returns 200 but with error in body
      if (res?.status === false || res?.status_code >= 400) {
        set({ error: res?.message ?? 'Invalid username or password', loading: false });
        return false;
      }

      const token = res?.data?.access_token ?? res?.access_token ?? res?.token;
      if (!token) {
        set({ error: 'Invalid username or password', loading: false });
        return false;
      }

      localStorage.setItem('access_token', token);
      set({ token, loading: false, error: null });

      try {
        const userRes = await usersApi.me();
        const user = userRes?.data ?? userRes;
        set({ user, is_superuser: user?.is_superuser ?? false });
      } catch { }

      return true;
    } catch (e) {
      // Handle HTTP error responses (401, 422, etc.)
      const msg =
        e?.response?.data?.message ??
        e?.response?.data?.detail ??
        (Array.isArray(e?.response?.data?.detail)
          ? e.response.data.detail.map(d => d.msg).join(', ')
          : null) ??
        e?.message ??
        'Invalid username or password';
      set({ error: msg, loading: false });
      return false;
    }
  },

  logout: () => {
    localStorage.clear();
    set({ token: null, user: null });
  },

  clearError: () => set({ error: null }),
}));