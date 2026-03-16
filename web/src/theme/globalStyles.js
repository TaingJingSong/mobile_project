// src/theme/globalStyles.js
import { C, FONTS } from './tokens';

export function injectGlobalStyles() {
  if (document.getElementById('classly-global')) return;
  const s = document.createElement('style');
  s.id = 'classly-global';
  s.textContent = `
    ${FONTS}

    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    html, body, #root { height: 100%; }
    body {
      font-family: 'Plus Jakarta Sans', sans-serif;
      background: ${C.bg};
      color: ${C.text};
      -webkit-font-smoothing: antialiased;
    }
    ::-webkit-scrollbar { width: 5px; height: 5px; }
    ::-webkit-scrollbar-track { background: transparent; }
    ::-webkit-scrollbar-thumb { background: ${C.border}; border-radius: 99px; }
    ::-webkit-scrollbar-thumb:hover { background: ${C.borderHover}; }

    /* ── Ant Design overrides ── */

    /* Sidebar */
    .cl-sider {
      background: ${C.sider} !important;
      border-right: 1px solid ${C.border} !important;
    }
    .cl-sider .ant-menu {
      background: transparent !important;
      border: none !important;
    }
    .cl-sider .ant-menu-item {
      margin: 1px 8px !important;
      border-radius: 8px !important;
      height: 38px !important;
      line-height: 38px !important;
      font-size: 13.5px !important;
      font-weight: 500 !important;
      color: ${C.textSub} !important;
      transition: all .12s !important;
    }
    .cl-sider .ant-menu-item:hover {
      background: ${C.bg} !important;
      color: ${C.text} !important;
    }
    .cl-sider .ant-menu-item-selected {
      background: ${C.siderActive} !important;
      color: ${C.primary} !important;
      font-weight: 600 !important;
    }
    .cl-sider .ant-menu-item-selected .anticon { color: ${C.primary} !important; }
    .cl-sider .ant-menu-item .anticon { font-size: 15px !important; }

    /* Header */
    .cl-header {
      background: ${C.surface} !important;
      border-bottom: 1px solid ${C.border} !important;
      padding: 0 24px !important;
      display: flex !important;
      align-items: center !important;
      justify-content: space-between !important;
      height: 56px !important;
      line-height: 56px !important;
    }

    /* Tables */
    .ant-table-wrapper .ant-table {
      background: transparent !important;
      font-size: 13.5px !important;
    }
    .ant-table-thead > tr > th {
      background: ${C.bg} !important;
      border-bottom: 1px solid ${C.border} !important;
      color: ${C.textSub} !important;
      font-size: 11.5px !important;
      font-weight: 600 !important;
      letter-spacing: .05em !important;
      text-transform: uppercase !important;
      padding: 10px 14px !important;
    }
    .ant-table-tbody > tr > td {
      border-bottom: 1px solid ${C.border} !important;
      padding: 11px 14px !important;
      color: ${C.text} !important;
    }
    .ant-table-tbody > tr:last-child > td { border-bottom: none !important; }
    .ant-table-tbody > tr:hover > td { background: ${C.bg} !important; }

    /* Inputs */
    .ant-input,
    .ant-input-affix-wrapper,
    .ant-select-selector,
    .ant-picker {
      border-color: ${C.border} !important;
      border-radius: 8px !important;
      font-size: 13.5px !important;
      background: ${C.surface} !important;
    }
    .ant-input:focus,
    .ant-input-affix-wrapper-focused,
    .ant-select-focused .ant-select-selector,
    .ant-picker-focused {
      border-color: ${C.primary} !important;
      box-shadow: 0 0 0 3px rgba(37,99,235,.1) !important;
    }
    .ant-input::placeholder { color: ${C.textMuted} !important; }

    /* Buttons */
    .ant-btn { border-radius: 8px !important; font-size: 13.5px !important; font-weight: 500 !important; height: 36px !important; }
    .ant-btn-primary { background: ${C.primary} !important; border-color: ${C.primary} !important; }
    .ant-btn-primary:hover { background: ${C.primaryHover} !important; border-color: ${C.primaryHover} !important; }
    .ant-btn-sm { height: 30px !important; padding: 0 10px !important; font-size: 12.5px !important; }

    /* Cards */
    .cl-card {
      background: ${C.surface};
      border: 1px solid ${C.border};
      border-radius: 12px;
      overflow: hidden;
    }

    /* Modals */
    .ant-modal-content {
      border-radius: 14px !important;
      box-shadow: ${C.shadowLg} !important;
      border: 1px solid ${C.border} !important;
    }
    .ant-modal-header {
      border-bottom: 1px solid ${C.border} !important;
      padding: 18px 24px 14px !important;
    }
    .ant-modal-title {
      font-size: 15px !important;
      font-weight: 700 !important;
      color: ${C.text} !important;
    }
    .ant-modal-body { padding: 20px 24px !important; }
    .ant-modal-footer { border-top: 1px solid ${C.border} !important; padding: 12px 24px !important; }

    /* Drawers */
    .ant-drawer-header {
      border-bottom: 1px solid ${C.border} !important;
      padding: 16px 20px !important;
    }
    .ant-drawer-title { font-size: 15px !important; font-weight: 700 !important; color: ${C.text} !important; }
    .ant-drawer-body { padding: 20px !important; }

    /* Dropdowns */
    .ant-select-dropdown {
      border: 1px solid ${C.border} !important;
      border-radius: 10px !important;
      box-shadow: ${C.shadowMd} !important;
    }
    .ant-select-item-option-selected {
      background: ${C.primaryLight} !important;
      color: ${C.primary} !important;
      font-weight: 600 !important;
    }
    .ant-select-item-option-active { background: ${C.bg} !important; }

    /* Form labels */
    .ant-form-item-label > label {
      font-size: 12.5px !important;
      font-weight: 600 !important;
      color: ${C.textSub} !important;
      letter-spacing: .02em !important;
    }

    /* Tabs */
    .ant-tabs-tab { font-size: 13.5px !important; font-weight: 500 !important; color: ${C.textSub} !important; padding: 10px 0 !important; }
    .ant-tabs-tab-active .ant-tabs-tab-btn { color: ${C.primary} !important; font-weight: 600 !important; }
    .ant-tabs-ink-bar { background: ${C.primary} !important; height: 2px !important; }
    .ant-tabs-nav::before { border-color: ${C.border} !important; }

    /* Pagination */
    .ant-pagination-item {
      border-radius: 6px !important;
      border-color: ${C.border} !important;
      font-size: 13px !important;
    }
    .ant-pagination-item-active {
      background: ${C.primary} !important;
      border-color: ${C.primary} !important;
    }
    .ant-pagination-item-active a { color: #fff !important; }

    /* Popconfirm */
    .ant-popover-inner { border-radius: 10px !important; border: 1px solid ${C.border} !important; box-shadow: ${C.shadowMd} !important; }

    /* Tags */
    .ant-tag { border-radius: 5px !important; font-size: 11.5px !important; font-weight: 600 !important; line-height: 20px !important; padding: 0 7px !important; }

    /* Upload */
    .ant-upload-drag {
      border-color: ${C.border} !important;
      border-radius: 10px !important;
      background: ${C.bg} !important;
    }
    .ant-upload-drag:hover { border-color: ${C.primary} !important; }

    /* Date picker panel */
    .ant-picker-panel-container { border-radius: 12px !important; box-shadow: ${C.shadowLg} !important; border: 1px solid ${C.border} !important; }
    .ant-picker-cell-selected .ant-picker-cell-inner { background: ${C.primary} !important; border-radius: 6px !important; }
    .ant-picker-today-btn { color: ${C.primary} !important; }

    /* Page fade-in */
    @keyframes fadeUp {
      from { opacity: 0; transform: translateY(8px); }
      to   { opacity: 1; transform: translateY(0); }
    }
    .cl-page { animation: fadeUp .2s ease; }

    /* Divider */
    .ant-divider { border-color: ${C.border} !important; }
  `;
  document.head.appendChild(s);
}