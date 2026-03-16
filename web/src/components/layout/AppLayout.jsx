// src/components/layout/AppLayout.jsx
import React, { useState } from 'react';
import { Layout, Avatar, Dropdown } from 'antd';
import {
  BookOutlined, CalendarOutlined, FileTextOutlined,
  MenuFoldOutlined, MenuUnfoldOutlined, LogoutOutlined,
  UserOutlined, DashboardOutlined, ArrowLeftOutlined,
} from '@ant-design/icons';
import { useNavigate, useLocation, useParams } from 'react-router-dom';
import { useAuthStore } from '../../stores/authStore';
import { ROUTES } from '../../constant/appPath';
import Logo from 'assets/svgs/logo.svg';
import SvgIcon from '../common/CustomIcon';

const SIDER_WIDTH           = 220;
const SIDER_COLLAPSED_WIDTH = 60;

const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.username || '—';

const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.username?.[0]?.toUpperCase() || '?';

export function AppLayout({ children }) {
  const [collapsed, setCollapsed] = useState(false);
  const { user, logout, is_superuser } = useAuthStore();
  const navigate  = useNavigate();
  const location  = useLocation();

  // ── Nav config by role ─────────────────────────────────────────────────
  const NAV_USER = [
    { key: 'classes',     label: 'Classes',     route: ROUTES.CLASSES,     icon: <BookOutlined /> },
  ];

  const NAV_SUPERUSER = [
    { key: 'dashboard',   label: 'Dashboard',   route: ROUTES.DASHBOARD,   icon: <DashboardOutlined /> },
    { key: 'users',       label: 'Users',        route: ROUTES.USERS,       icon: <UserOutlined /> },
    { key: 'classes',     label: 'Classes',      route: ROUTES.CLASSES,     icon: <BookOutlined /> },
    { key: 'attendance',  label: 'Attendance',   route: ROUTES.ATTENDANCE,  icon: <CalendarOutlined /> },
    { key: 'assignments', label: 'Assignments',  route: ROUTES.ASSIGNMENTS, icon: <FileTextOutlined /> },
  ];

  const NAV = is_superuser ? NAV_SUPERUSER : NAV_USER;

  // Determine active nav key from current path
  const isClassDetail  = location.pathname.startsWith('/classes/');
  const activeKey      = isClassDetail
    ? 'classes'
    : NAV.find(n => location.pathname === n.route)?.key ?? '';

  const currentNavLabel = isClassDetail
    ? 'Class Detail'
    : location.pathname === ROUTES.PROFILE
      ? 'My Profile'
      : NAV.find(n => n.key === activeKey)?.label ?? '';

  const accent      = avatarColor(user?.id ?? user?.username ?? '');
  const displayName = memberName(user);
  const initials    = memberInitials(user);
  const siderWidth  = collapsed ? SIDER_COLLAPSED_WIDTH : SIDER_WIDTH;

  const userMenu = {
    items: [
      {
        key: 'profile-header',
        label: (
          <div style={{ padding: '4px 0', pointerEvents: 'none' }}>
            <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)' }}>{displayName}</div>
            <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 1 }}>{user?.email ?? user?.username}</div>
            <div style={{ marginTop: 4 }}>
              <span style={{
                fontSize: 10, fontWeight: 600, padding: '2px 8px', borderRadsideius: 20,
                background: is_superuser ? '#0B6CE018' : '#43C6AC18',
                color: is_superuser ? '#0B6CE0' : '#43C6AC',
                border: `0.5px solid ${is_superuser ? '#0B6CE040' : '#43C6AC40'}`,
              }}>
                {is_superuser ? 'Superuser' : 'User'}
              </span>
            </div>
          </div>
        ),
        disabled: true,
      },
      { type: 'divider' },
      {
        key: 'profile',
        label: 'My Profile',
        icon: <UserOutlined />,
        onClick: () => navigate(ROUTES.PROFILE),
      },
      { type: 'divider' },
      { key: 'logout', label: 'Sign out', icon: <LogoutOutlined />, danger: true, onClick: logout },
    ],
  };

  return (
    <div style={{ display: 'flex', minHeight: '100vh', background: 'var(--color-background-tertiary)' }}>

      <Layout.Sider
        collapsed={collapsed}
        width={SIDER_WIDTH}
        collapsedWidth={SIDER_COLLAPSED_WIDTH}
        style={{
          position: 'fixed', top: 0, left: 0, bottom: 0, zIndex: 100,
          background: 'var(--color-background-primary)',
          borderRight: '0.5px solid var(--color-border-tertiary)',
          display: 'flex', flexDirection: 'column', overflow: 'hidden',
        }}
      >
        {/* Logo */}
        <div style={{
          height: 56, display: 'flex', alignItems: 'center',
          padding: collapsed ? '0 16px' : '0 18px', gap: 10,
          borderBottom: '0.5px solid var(--color-border-tertiary)',
          flexShrink: 0, overflow: 'hidden',
          justifyContent: collapsed ? 'center' : 'flex-start',
        }}>
          <div style={{
            width: 30, height: 30, borderRadius: 9, flexShrink: 0,
            background: 'linear-gradient(135deg, #0B6CE0, #0B9FD8)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <SvgIcon src={Logo} style={{ width: 16, height: 16, color: '#fff' }} />
          </div>
          {!collapsed && (
            <span style={{ fontSize: 15, fontWeight: 700, color: 'var(--color-text-primary)', whiteSpace: 'nowrap', letterSpacing: '-0.02em' }}>
              Edu Management
            </span>
          )}
        </div>

        {/* Portal label */}
        {!collapsed && (
          <div style={{ padding: '10px 18px 0' }}>
            <div style={{ fontSize: 10, fontWeight: 600, letterSpacing: '0.06em', textTransform: 'uppercase', color: 'var(--color-text-secondary)', marginBottom: 4 }}>
              {is_superuser ? 'Admin Console' : 'Student Portal'}
            </div>
          </div>
        )}

        {/* Nav */}
        <div style={{ flex: 1, overflowY: 'auto', overflowX: 'hidden', padding: '6px 8px' }}>
          {NAV.map(n => {
            const isActive = activeKey === n.key;
            return (
              <button
                key={n.key}
                onClick={() => navigate(n.route)}
                title={collapsed ? n.label : undefined}
                style={{
                  position: 'relative', width: '100%',
                  display: 'flex', alignItems: 'center', gap: 10,
                  padding: collapsed ? '9px 0' : '9px 12px',
                  justifyContent: collapsed ? 'center' : 'flex-start',
                  borderRadius: 9, border: 'none', cursor: 'pointer',
                  marginBottom: 2, fontSize: 13,
                  fontWeight: isActive ? 600 : 400,
                  transition: 'all .15s',
                  background: isActive ? '#0B6CE012' : 'transparent',
                  color: isActive ? '#0B6CE0' : 'var(--color-text-secondary)',
                }}
                onMouseEnter={e => { if (!isActive) e.currentTarget.style.background = 'var(--color-background-secondary)'; }}
                onMouseLeave={e => { if (!isActive) e.currentTarget.style.background = 'transparent'; }}
              >
                {isActive && (
                  <div style={{ position: 'absolute', left: 0, width: 3, height: 20, borderRadius: '0 2px 2px 0', background: '#0B6CE0' }} />
                )}
                <span style={{ fontSize: 15, flexShrink: 0, color: isActive ? '#0B6CE0' : 'var(--color-text-secondary)' }}>
                  {n.icon}
                </span>
                {!collapsed && <span style={{ whiteSpace: 'nowrap' }}>{n.label}</span>}
              </button>
            );
          })}
        </div>

        <div style={{ borderTop: '0.5px solid var(--color-border-tertiary)', padding: '10px 8px', flexShrink: 0 }}>
          <button
            onClick={() => setCollapsed(c => !c)}
            style={{
              width: '100%', display: 'flex', alignItems: 'center', gap: 8,
              padding: collapsed ? '7px 0' : '7px 10px',
              justifyContent: collapsed ? 'center' : 'flex-start',
              borderRadius: 8, border: 'none', background: 'transparent',
              cursor: 'pointer', fontSize: 13, fontWeight: 500,
              color: 'var(--color-text-secondary)', transition: 'background .12s',
            }}
            onMouseEnter={e => e.currentTarget.style.background = 'var(--color-background-secondary)'}
            onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
          >
            {collapsed ? <MenuUnfoldOutlined style={{ fontSize: 14 }} /> : <MenuFoldOutlined style={{ fontSize: 14 }} />}
            {!collapsed && <span>Collapse</span>}
          </button>
        </div>
      </Layout.Sider>

      {/* Spacer */}
      <div style={{ width: siderWidth, flexShrink: 0, transition: 'width .2s' }} />

      {/* ── Main ─────────────────────────────────────────────────────────── */}
      <Layout style={{ flex: 1, minWidth: 0, background: 'var(--color-background-tertiary)' }}>

        {/* Topbar */}
        <Layout.Header style={{
          position: 'sticky', top: 0, zIndex: 50,
          height: 56, lineHeight: '56px',
          background: 'var(--color-background-primary)',
          borderBottom: '0.5px solid var(--color-border-tertiary)',
          padding: '0 24px',
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        }}>
          {/* Breadcrumb */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            {isClassDetail && (
              <>
                <button
                  onClick={() => navigate(ROUTES.CLASSES)}
                  style={{
                    display: 'flex', alignItems: 'center', gap: 5,
                    background: 'none', border: 'none', cursor: 'pointer',
                    padding: '5px 8px', borderRadius: 8, fontSize: 13, fontWeight: 500,
                    color: 'var(--color-text-secondary)', transition: 'background .12s',
                  }}
                  onMouseEnter={e => e.currentTarget.style.background = 'var(--color-background-secondary)'}
                  onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
                >
                  <ArrowLeftOutlined style={{ fontSize: 12 }} /> Classes
                </button>
                <span style={{ color: 'var(--color-border-secondary)', fontSize: 15 }}>/</span>
              </>
            )}
            <span style={{ fontSize: 15, fontWeight: 700, color: 'var(--color-text-primary)', letterSpacing: '-0.01em' }}>
              {currentNavLabel}
            </span>
          </div>

          {/* User dropdown */}
          <Dropdown menu={userMenu} trigger={['click']} placement="bottomRight">
            <button style={{
              display: 'flex', alignItems: 'center', gap: 8,
              background: 'none', border: 'none', cursor: 'pointer',
              padding: '5px 8px', borderRadius: 8, transition: 'background .12s',
            }}
              onMouseEnter={e => e.currentTarget.style.background = 'var(--color-background-secondary)'}
              onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
            >
              {user?.image_link
                ? <Avatar src={user.image_link} size={28} />
                : (
                  <div style={{ width: 28, height: 28, borderRadius: '50%', background: accent, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, fontWeight: 700, color: '#fff', flexShrink: 0 }}>
                    {initials}
                  </div>
                )
              }
              <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)', maxWidth: 140, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {displayName}
              </span>
            </button>
          </Dropdown>
        </Layout.Header>

        <Layout.Content style={{ padding: 28, minHeight: 'calc(100vh - 56px)' }}>
          {children}
        </Layout.Content>
      </Layout>
    </div>
  );
}