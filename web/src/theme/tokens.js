// src/theme/tokens.js
// Design system — clean light SaaS (Linear / Vercel aesthetic)

export const C = {
  // Backgrounds
  bg:        '#f8f9fb',
  surface:   '#ffffff',
  elevated:  '#ffffff',

  // Borders
  border:    '#e5e7eb',
  borderHover:'#d1d5db',

  // Text
  text:      '#111827',
  textSub:   '#6b7280',
  textMuted: '#9ca3af',
  textInverse:'#ffffff',

  // Brand / Primary
  primary:   '#2563eb',
  primaryHover:'#1d4ed8',
  primaryLight:'#eff6ff',
  primaryMid: '#dbeafe',

  // Status
  success:   '#16a34a',
  successBg: '#f0fdf4',
  warning:   '#d97706',
  warningBg: '#fffbeb',
  danger:    '#dc2626',
  dangerBg:  '#fef2f2',
  info:      '#0891b2',
  infoBg:    '#ecfeff',

  // Sidebar
  sider:     '#ffffff',
  siderActive:'#eff6ff',

  // Shadow
  shadow:    '0 1px 3px rgba(0,0,0,.08), 0 1px 2px rgba(0,0,0,.05)',
  shadowMd:  '0 4px 16px rgba(0,0,0,.08)',
  shadowLg:  '0 12px 40px rgba(0,0,0,.12)',
};

export const STATUS = {
  present:    { color: C.success, bg: C.successBg, border: '#bbf7d0', label: 'Present' },
  absent:     { color: C.danger,  bg: C.dangerBg,  border: '#fecaca', label: 'Absent' },
  late:       { color: C.warning, bg: C.warningBg, border: '#fde68a', label: 'Late' },
  permission: { color: C.info,    bg: C.infoBg,    border: '#a5f3fc', label: 'Permission' },
};

export const antdTheme = {
  token: {
    colorPrimary:       C.primary,
    colorBgContainer:   C.surface,
    colorBgElevated:    C.elevated,
    colorBorder:        C.border,
    colorText:          C.text,
    colorTextSecondary: C.textSub,
    colorBgLayout:      C.bg,
    borderRadius:       8,
    fontFamily:         "'Plus Jakarta Sans', sans-serif",
    boxShadow:          C.shadow,
    fontSize:           14,
  },
};

export const FONTS = `
  @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Instrument+Serif:ital@0;1&display=swap');
`;