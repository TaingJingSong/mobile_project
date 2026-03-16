// src/components/ui/index.jsx
import React from 'react';
import { Empty, Spin, Tag } from 'antd';
import {
  UserOutlined, BookOutlined, CalendarOutlined, FileTextOutlined,
  CheckCircleOutlined, CloseCircleOutlined, ClockCircleOutlined, BellOutlined,
} from '@ant-design/icons';
import { C, STATUS } from '../../theme/tokens';

// ── ID Badge ──────────────────────────────────────────────────
export function IdBadge({ value }) {
  return (
    <code style={{
      fontSize: 11.5,
      fontWeight: 600,
      color: C.primary,
      background: C.primaryLight,
      border: `1px solid ${C.primaryMid}`,
      padding: '1px 7px',
      borderRadius: 5,
      letterSpacing: '.02em',
      fontFamily: "'Fira Code', 'Cascadia Code', monospace",
    }}>
      {value}
    </code>
  );
}

// ── Status Badge ──────────────────────────────────────────────
const STATUS_ICONS = {
  present:    <CheckCircleOutlined />,
  absent:     <CloseCircleOutlined />,
  late:       <ClockCircleOutlined />,
  permission: <BellOutlined />,
};

export function StatusBadge({ status }) {
  const s = STATUS[status] || { color: C.textSub, bg: C.bg, border: C.border, label: status };
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 4,
      padding: '3px 9px', borderRadius: 20,
      background: s.bg, color: s.color,
      border: `1px solid ${s.border}`,
      fontSize: 11.5, fontWeight: 700,
      letterSpacing: '.03em', textTransform: 'capitalize',
    }}>
      {STATUS_ICONS[status]} {s.label}
    </span>
  );
}

// ── Role Tag ──────────────────────────────────────────────────
export function RoleTag({ role }) {
  if (!role) return null;
  return (
    <Tag key={role.name} style={{
      background: role.is_superuser ? '#fef9c3' : C.primaryLight,
      color:      role.is_superuser ? '#854d0e'  : C.primary,
      border: `1px solid ${role.is_superuser ? '#fde68a' : C.primaryMid}`,
      borderRadius: 5,
      fontSize: 11.5, fontWeight: 600,
    }}>
      {role.display_name || role.name}
    </Tag>
  );
}

const STAT_ICONS = {
  users:       { icon: <UserOutlined />,     color: C.primary,  bg: C.primaryLight },
  classes:     { icon: <BookOutlined />,     color: '#7c3aed',  bg: '#f5f3ff' },
  attendance:  { icon: <CalendarOutlined />, color: C.success,  bg: C.successBg },
  assignments: { icon: <FileTextOutlined />, color: C.warning,  bg: C.warningBg },
};

export function StatCard({ type, label, value, sub }) {
  const { icon, color, bg } = STAT_ICONS[type] || STAT_ICONS.users;
  return (
    <div style={{
      background: C.surface,
      border: `1px solid ${C.border}`,
      borderRadius: 12,
      padding: '20px 22px',
      display: 'flex', alignItems: 'flex-start', gap: 16,
      transition: 'box-shadow .15s, border-color .15s',
      cursor: 'default',
    }}
      onMouseEnter={e => { e.currentTarget.style.boxShadow = '0 4px 16px rgba(0,0,0,.08)'; e.currentTarget.style.borderColor = C.borderHover; }}
      onMouseLeave={e => { e.currentTarget.style.boxShadow = 'none'; e.currentTarget.style.borderColor = C.border; }}
    >
      <div style={{ width: 42, height: 42, borderRadius: 10, background: bg, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 18, color, flexShrink: 0 }}>
        {icon}
      </div>
      <div>
        <div style={{ fontSize: 12, fontWeight: 600, color: C.textSub, letterSpacing: '.04em', textTransform: 'uppercase', marginBottom: 4 }}>
          {label}
        </div>
        <div style={{ fontSize: 28, fontWeight: 800, color: C.text, lineHeight: 1 }}>
          {value ?? <Spin size="small" />}
        </div>
        {sub && <div style={{ fontSize: 12, color: C.textMuted, marginTop: 4 }}>{sub}</div>}
      </div>
    </div>
  );
}

// ── Page Header ───────────────────────────────────────────────
export function PageHeader({ title, subtitle, action }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', marginBottom: 24 }}>
      <div>
        <h1 style={{ fontSize: 20, fontWeight: 800, color: C.text, margin: 0, letterSpacing: '-.02em' }}>
          {title}
        </h1>
        {subtitle && <p style={{ fontSize: 13, color: C.textSub, marginTop: 3 }}>{subtitle}</p>}
      </div>
      {action}
    </div>
  );
}

// ── Empty State ───────────────────────────────────────────────
export function EmptyState({ text = 'No data' }) {
  return <Empty description={<span style={{ color: C.textMuted, fontSize: 13 }}>{text}</span>} style={{ padding: '40px 0' }} />;
}

// ── Loading Spinner ───────────────────────────────────────────
export function Loading() {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '60px 0' }}>
      <Spin size="large" />
    </div>
  );
}

// ── Card container ────────────────────────────────────────────
export function Card({ children, style, ...rest }) {
  return (
    <div className="cl-card" style={style} {...rest}>
      {children}
    </div>
  );
}

// ── Card Header ───────────────────────────────────────────────
export function CardHeader({ title, extra, style }) {
  return (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      padding: '14px 18px',
      borderBottom: `1px solid ${C.border}`,
      ...style,
    }}>
      <span style={{ fontSize: 13.5, fontWeight: 700, color: C.text }}>{title}</span>
      {extra}
    </div>
  );
}