// src/pages/DashboardPage.jsx
import React, { useEffect, useState, useCallback } from 'react';
import { Table, Space, Spin } from 'antd';
import { Row, Col } from 'antd';
import { IdBadge, RoleTag, EmptyState } from '../components/ui';
import { GET } from '../api';
import { useAuthStore } from '../stores/authStore';
import {
  TeamOutlined, BookOutlined, CalendarOutlined,
  FileTextOutlined, RiseOutlined, ClockCircleOutlined,
} from '@ant-design/icons';

// ── Helpers ────────────────────────────────────────────────────────────────
const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.username || '—';

const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.username?.[0]?.toUpperCase() || '?';

const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

const fmt = d => d ? new Date(d).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : '—';

const greeting = () => {
  const h = new Date().getHours();
  return h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
};

// ── Stat card ──────────────────────────────────────────────────────────────
function DashStatCard({ icon, label, value, color, sub }) {
  return (
    <div style={{
      background: 'var(--color-background-primary)',
      border: '0.5px solid var(--color-border-tertiary)',
      borderRadius: 14, padding: '18px 20px',
      display: 'flex', alignItems: 'center', gap: 16,
    }}>
      <div style={{
        width: 48, height: 48, borderRadius: 13, flexShrink: 0,
        background: `${color}12`,
        display: 'flex', alignItems: 'center', justifyContent: 'center',
      }}>
        <span style={{ fontSize: 22, color }}>{icon}</span>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', fontWeight: 500, marginBottom: 2 }}>
          {label}
        </div>
        <div style={{ fontSize: 26, fontWeight: 800, color: 'var(--color-text-primary)', lineHeight: 1.1 }}>
          {value ?? '—'}
        </div>
        {/* {sub && (
          <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 3 }}>{sub}</div>
        )} */}
      </div>
    </div>
  );
}

// ── Section header ─────────────────────────────────────────────────────────
function SectionHeader({ title, count, color = '#0B6CE0' }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 14 }}>
      <div style={{ width: 3, height: 14, borderRadius: 2, background: color, flexShrink: 0 }} />
      <span style={{ fontSize: 14, fontWeight: 600, color: 'var(--color-text-primary)' }}>{title}</span>
      {count !== undefined && (
        <span style={{
          display: 'inline-flex', alignItems: 'center', padding: '2px 9px',
          borderRadius: 20, fontSize: 11, fontWeight: 600,
          background: `${color}12`, color, border: `0.5px solid ${color}30`,
        }}>
          {count}
        </span>
      )}
    </div>
  );
}

// ── Main ───────────────────────────────────────────────────────────────────
export function DashboardPage() {
  const { user } = useAuthStore();

  const [loading,      setLoading]      = useState(true);
  const [stats,        setStats]        = useState({ users: null, classes: null, attendance: null, assignments: null });
  const [recentUsers,  setRecentUsers]  = useState([]);
  const [recentClasses,setRecentClasses]= useState([]);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [usersRes, classesRes, attRes, asgnRes] = await Promise.all([
        GET('/users',        { limit: 8 }),
        GET('/class',        { limit: 6 }),
        GET('/attendance',   { limit: 1 }),
        GET('/assignment',   { limit: 1 }),
      ]);

      const usersList   = Array.isArray(usersRes?.data)   ? usersRes.data   : (Array.isArray(usersRes)   ? usersRes   : []);
      const classesList = Array.isArray(classesRes?.data) ? classesRes.data : (Array.isArray(classesRes) ? classesRes : []);

      setStats({
        users:       usersRes?.total   ?? usersList.length,
        classes:     classesRes?.total ?? classesList.length,
        attendance:  attRes?.total     ?? 0,
        assignments: asgnRes?.total    ?? 0,
      });
      setRecentUsers(usersList.slice(0, 8));
      setRecentClasses(classesList.slice(0, 6));
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { load(); }, [load]);

  const userCols = [
    {
      title: 'User', key: 'user',
      render: (_, r) => {
        const color = avatarColor(r.id);
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{
              width: 34, height: 34, borderRadius: 9, flexShrink: 0,
              background: `${color}18`, overflow: 'hidden',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 12, color,
            }}>
              {r.image_link
                ? <img src={r.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                : memberInitials(r)}
            </div>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {memberName(r)}
              </div>
              <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>{r.email}</div>
            </div>
          </div>
        );
      },
    },
    {
      title: 'Username', dataIndex: 'username', key: 'username', width: 140,
      render: v => <span style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>{v}</span>,
    },
    {
      title: 'Roles', dataIndex: 'roles', key: 'roles', width: 180,
      render: roles => (
        <Space wrap size={4}>
          {(roles || []).map(r => <RoleTag key={r.id} role={r} />)}
        </Space>
      ),
    },
    {
      title: 'Status', dataIndex: 'is_active', key: 'status', width: 90,
      render: v => (
        <span style={{
          fontSize: 11, fontWeight: 600, padding: '3px 10px', borderRadius: 20,
          background: v ? '#43C6AC12' : 'var(--color-background-secondary)',
          color: v ? '#43C6AC' : 'var(--color-text-secondary)',
          border: `0.5px solid ${v ? '#43C6AC30' : 'var(--color-border-tertiary)'}`,
        }}>
          {v ? 'Active' : 'Inactive'}
        </span>
      ),
    },
  ];

  if (loading) {
    return (
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: 300 }}>
        <Spin size="large" />
      </div>
    );
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>

      {/* ── Greeting ──────────────────────────────────────────────────────── */}
      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 16, padding: '20px 24px',
        display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 16,
      }}>
        <div>
          <div style={{ fontSize: 20, fontWeight: 700, color: 'var(--color-text-primary)', letterSpacing: '-0.02em' }}>
            {greeting()},{' '}
            <span style={{ color: '#0B6CE0' }}>{memberName(user)}</span>
          </div>
          <div style={{ fontSize: 13, color: 'var(--color-text-secondary)', marginTop: 4 }}>
            Here's what's happening in your class today.
          </div>
        </div>
        <div style={{
          fontSize: 11, fontWeight: 600, padding: '4px 12px', borderRadius: 20,
          background: '#0B6CE012', color: '#0B6CE0',
          border: '0.5px solid #0B6CE030', flexShrink: 0,
        }}>
          {new Date().toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })}
        </div>
      </div>

      {/* ── Stats ──────────────────────────────────────────────────────────── */}
      <Row gutter={[12, 12]}>
        {[
          { icon: <TeamOutlined />,     label: 'Total Users',        value: stats.users,       color: '#0B6CE0', sub: 'All accounts'    },
          { icon: <BookOutlined />,     label: 'Total Classes',      value: stats.classes,     color: '#0B9FD8', sub: 'This semester'   },
          { icon: <CalendarOutlined />, label: 'Attendance Records', value: stats.attendance,  color: '#43C6AC', sub: 'All time'        },
          { icon: <FileTextOutlined />, label: 'Assignments',        value: stats.assignments, color: '#FFA94D', sub: 'Active & past'   },
        ].map(s => (
          <Col key={s.label} xs={24} sm={12} xl={6}>
            <DashStatCard {...s} />
          </Col>
        ))}
      </Row>

      {/* ── Bottom row: Recent classes + Recent users ──────────────────────── */}
      <Row gutter={[16, 16]}>

        {/* Recent classes */}
        <Col xs={24} lg={10}>
          <div style={{
            background: 'var(--color-background-primary)',
            border: '0.5px solid var(--color-border-tertiary)',
            borderRadius: 14, padding: '18px 20px', height: '100%',
          }}>
            <SectionHeader title="Recent Classes" count={recentClasses.length} color="#0B9FD8" />
            {recentClasses.length === 0
              ? <EmptyState text="No classes yet" />
              : <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {recentClasses.map(cls => {
                    const color = avatarColor(cls.id);
                    const initials = cls.name?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';
                    return (
                      <div key={cls.id} style={{
                        display: 'flex', alignItems: 'center', gap: 12,
                        padding: '10px 12px',
                        background: 'var(--color-background-secondary)',
                        border: '0.5px solid var(--color-border-tertiary)',
                        borderRadius: 10,
                      }}>
                        <div style={{
                          width: 38, height: 38, borderRadius: 10, flexShrink: 0,
                          background: `${color}18`,
                          display: 'flex', alignItems: 'center', justifyContent: 'center',
                          fontWeight: 700, fontSize: 13, color,
                        }}>
                          {initials}
                        </div>
                        <div style={{ flex: 1, minWidth: 0 }}>
                          <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                            {cls.name}
                          </div>
                          <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 1 }}>
                            {cls.year}{cls.semester ? ` · ${cls.semester}` : ''}
                          </div>
                        </div>
                        <div style={{
                          display: 'inline-flex', alignItems: 'center', gap: 4,
                          fontSize: 11, fontWeight: 600, padding: '2px 8px', borderRadius: 20,
                          background: `${color}12`, color, border: `0.5px solid ${color}30`,
                        }}>
                          <TeamOutlined style={{ fontSize: 10 }} />
                          {cls.member_count ?? 0}
                        </div>
                      </div>
                    );
                  })}
                </div>
            }
          </div>
        </Col>

        {/* Recent users */}
        <Col xs={24} lg={14}>
          <div style={{
            background: 'var(--color-background-primary)',
            border: '0.5px solid var(--color-border-tertiary)',
            borderRadius: 14, padding: '18px 20px',
          }}>
            <SectionHeader title="Recent Users" count={recentUsers.length} color="#0B6CE0" />
            <Table
              dataSource={recentUsers}
              columns={userCols}
              rowKey="id"
              pagination={false}
              size="small"
              style={{ background: 'transparent' }}
              locale={{ emptyText: <EmptyState text="No users yet" /> }}
            />
          </div>
        </Col>
      </Row>
    </div>
  );
}