import React, { useState, useEffect, useCallback } from 'react';
import {
  Table, Button, Input, Drawer, Form, Select, Space,
  Popconfirm, Tooltip, message, Row, Col,
} from 'antd';
import {
  PlusOutlined, EditOutlined, DeleteOutlined,
  SearchOutlined, FilterOutlined,
} from '@ant-design/icons';
import { PageHeader, IdBadge, EmptyState } from '../components/ui';
import { usersApi, rolesApi, fileApi } from '../api';
import UploadImage from '../components/common/UploadImage';
import dayjs from 'dayjs';

const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.username || '—';

const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.username?.[0]?.toUpperCase() || '?';

const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

const pill = (color, bg) => ({
  display: 'inline-flex', alignItems: 'center', gap: 4,
  padding: '3px 10px', borderRadius: 20,
  fontSize: 11, fontWeight: 600,
  background: bg, color,
  border: `0.5px solid ${color}40`,
});

export function UsersPage() {
  const [users,   setUsers]   = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving,  setSaving]  = useState(false);
  const [search,  setSearch]  = useState('');
  const [open,    setOpen]    = useState(false);
  const [editing, setEditing] = useState(null);
  const [images,  setImages]  = useState([]);
  const [statusFilter, setStatusFilter] = useState('');
  const [form] = Form.useForm();

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await usersApi.list();
      setUsers(Array.isArray(res.data) ? res.data : (Array.isArray(res) ? res : []));
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, []);

  useEffect(() => { load(); }, [load]);

  const openCreate = () => {
    setEditing(null);
    setImages([]);
    form.resetFields();
    setOpen(true);
  };

  const openEdit = (u) => {
    setEditing(u);
    setImages(u.image_link ? [{ uid: '1', name: u.image_link, status: 'done', url: u.image_link }] : []);
    form.setFieldsValue({
      username:   u.username,
      email:      u.email,
      first_name: u.first_name,
      last_name:  u.last_name,
      gender:     u.gender,
      is_active:  u.is_active,
    });
    setOpen(true);
  };

  const handleSave = async (vals) => {
    setSaving(true);
    try {
      if (editing) {
        await usersApi.update(editing.id, vals);
        await usersApi.assignRole(editing.id, 'ROLE0002');
        message.success('User updated');
        if (images.length > 0 && images[0].originFileObj) {
          await fileApi.upload(images[0].originFileObj, 'users', editing?.id, null, null);
        }
      } else {
        const newUser = await usersApi.create(vals);
        const userId = newUser?.data?.id ?? newUser?.id;
        await usersApi.assignRole(userId, 'ROLE0002');
        if (images.length > 0 && images[0].originFileObj) {
          await fileApi.upload(images[0].originFileObj, 'users', userId, null, null);
        }
        message.success('User created');
      }
      setOpen(false);
      load();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async (id) => {
    try { await usersApi.delete(id); message.success('User deleted'); load(); }
    catch (e) { message.error(e.message); }
  };

  const activeCount   = users.filter(u => u.is_active).length;
  const inactiveCount = users.filter(u => !u.is_active).length;
  const hasFilters    = search || statusFilter;

  const filtered = users.filter(u => {
    const matchSearch = !search ||
      u.username?.toLowerCase().includes(search.toLowerCase()) ||
      u.email?.toLowerCase().includes(search.toLowerCase()) ||
      u.first_name?.toLowerCase().includes(search.toLowerCase()) ||
      u.last_name?.toLowerCase().includes(search.toLowerCase()) ||
      u.id?.toLowerCase().includes(search.toLowerCase());
    const matchStatus =
      !statusFilter ||
      (statusFilter === 'active'   &&  u.is_active) ||
      (statusFilter === 'inactive' && !u.is_active);
    return matchSearch && matchStatus;
  });

  const cols = [
    {
      title: 'User', key: 'user',
      render: (_, r) => {
        const color = avatarColor(r.id);
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{
              width: 38, height: 38, borderRadius: 10, flexShrink: 0,
              background: `${color}18`, overflow: 'hidden',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 13, color,
            }}>
              {r.image_link
                ? <img src={r.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                : memberInitials(r)}
            </div>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {memberName(r)}
              </div>
              <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>@{r.username}</div>
            </div>
          </div>
        );
      },
    },
    {
      title: 'Email', dataIndex: 'email', key: 'email', width: 220,
      render: v => <span style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>{v || '—'}</span>,
    },
    {
      title: 'Gender', dataIndex: 'gender', key: 'gender', width: 90,
      render: v => v
        ? <span style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>{v}</span>
        : <span style={{ fontSize: 12, color: 'var(--color-text-secondary)', fontStyle: 'italic' }}>—</span>,
    },
    {
      title: 'Roles', dataIndex: 'roles', key: 'roles', width: 160,
      render: roles => (
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4 }}>
          {(roles || []).length === 0
            ? <span style={{ fontSize: 11, color: 'var(--color-text-secondary)', fontStyle: 'italic' }}>No role</span>
            : (roles || []).map(r => (
                <span key={r.id ?? r.name} style={pill('#0B6CE0', '#0B6CE012')}>
                  {r.name}
                </span>
              ))
          }
        </div>
      ),
    },
    {
      title: 'Status', dataIndex: 'is_active', key: 'status', width: 100,
      render: v => (
        <span style={v
          ? pill('#43C6AC', '#43C6AC12')
          : pill('var(--color-text-secondary)', 'var(--color-background-secondary)')
        }>
          {v ? 'Active' : 'Inactive'}
        </span>
      ),
    },
    {
      title: '', key: 'actions', width: 90, fixed: 'right',
      render: (_, r) => (
        <Space size={4}>
          <Tooltip title="Edit">
            <Button size="small" icon={<EditOutlined />} onClick={() => openEdit(r)} />
          </Tooltip>
          <Popconfirm
            title="Delete this user?"
            okText="Delete" okButtonProps={{ danger: true }}
            onConfirm={() => handleDelete(r.id)}
          >
            <Tooltip title="Delete">
              <Button size="small" danger icon={<DeleteOutlined />} />
            </Tooltip>
          </Popconfirm>
        </Space>
      ),
    },
  ];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>

      <PageHeader
        title="Users"
        subtitle={`${users.length} total${hasFilters ? ` · ${filtered.length} shown` : ''}`}
        action={<Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>New User</Button>}
      />

      <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
        {[
          { label: 'Active',   count: activeCount,   color: '#43C6AC', status: 'active'   },
          { label: 'Inactive', count: inactiveCount, color: '#FF6B6B', status: 'inactive' },
        ].map(s => {
          const isActive = statusFilter === s.status;
          return (
            <button
              key={s.status}
              onClick={() => setStatusFilter(isActive ? '' : s.status)}
              style={{
                display: 'flex', alignItems: 'center', gap: 8,
                padding: '9px 16px', borderRadius: 10, cursor: 'pointer',
                border: `0.5px solid ${isActive ? s.color : `${s.color}30`}`,
                background: isActive ? `${s.color}12` : 'var(--color-background-primary)',
                transition: 'all .15s',
              }}
            >
              <span style={{ color: s.color, fontWeight: 600, fontSize: 13 }}>{s.label}</span>
              <span style={{ background: `${s.color}20`, color: s.color, fontWeight: 700, fontSize: 11, padding: '1px 8px', borderRadius: 20 }}>
                {s.count}
              </span>
            </button>
          );
        })}
      </div>

      <div style={{
        display: 'flex', gap: 10, flexWrap: 'wrap', alignItems: 'center',
        padding: '14px 16px',
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 12,
      }}>
        <FilterOutlined style={{ fontSize: 13, color: 'var(--color-text-secondary)' }} />
        <Input
          prefix={<SearchOutlined style={{ color: 'var(--color-text-secondary)' }} />}
          placeholder="Search by name, username, email or ID…"
          value={search}
          onChange={e => setSearch(e.target.value)}
          allowClear
          style={{ maxWidth: 320 }}
        />
        <Select
          placeholder="All statuses"
          allowClear
          style={{ width: 150 }}
          value={statusFilter || undefined}
          onChange={v => setStatusFilter(v ?? '')}
          options={[
            { value: 'active',   label: 'Active'   },
            { value: 'inactive', label: 'Inactive' },
          ]}
        />
        {hasFilters && (
          <button
            onClick={() => { setSearch(''); setStatusFilter(''); }}
            style={{
              padding: '5px 12px', borderRadius: 8,
              border: '0.5px solid var(--color-border-tertiary)',
              background: 'transparent', cursor: 'pointer', fontSize: 12,
              color: 'var(--color-text-secondary)', transition: 'background .12s',
            }}
            onMouseEnter={e => e.currentTarget.style.background = 'var(--color-background-secondary)'}
            onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
          >
            Clear filters
          </button>
        )}
      </div>

      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 14, overflow: 'hidden',
      }}>
        <Table
          dataSource={filtered} columns={cols} rowKey="id"
          loading={loading} size="middle" scroll={{ x: 800 }}
          pagination={{
            pageSize: 12, showSizeChanger: false,
            showTotal: (t, r) => (
              <span style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>
                {r[0]}–{r[1]} of {t}
              </span>
            ),
          }}
          locale={{ emptyText: <EmptyState text="No users found" /> }}
          style={{ background: 'transparent' }}
        />
      </div>

      {/* ── Create / Edit drawer ─────────────────────────────────────────── */}
      <Drawer
        title={editing ? `Edit User` : 'New User'}
        open={open}
        onClose={() => setOpen(false)}
        width={440}
        destroyOnClose
      >
        <Form form={form} layout="vertical" onFinish={handleSave} requiredMark={false}>

          {/* Avatar upload */}
          <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 20 }}>
            <UploadImage value={images} onChange={setImages} max={1} />
          </div>

          {/* Name row */}
          <Row gutter={12}>
            <Col span={12}>
              <Form.Item name="first_name" label="First Name" rules={[{ required: true }]}>
                <Input placeholder="First name" size="large" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="last_name" label="Last Name" rules={[{ required: true }]}>
                <Input placeholder="Last name" size="large" />
              </Form.Item>
            </Col>
          </Row>

          {/* Username */}
          <Form.Item
            name="username" label="Username"
            rules={[
              { required: true },
              { pattern: /^[a-zA-Z0-9_]+$/, message: 'Only letters, numbers, _ allowed' },
            ]}
          >
            <Input placeholder="username" size="large" />
          </Form.Item>

          {/* Email */}
          <Form.Item name="email" label="Email" rules={[{ type: 'email' }]}>
            <Input placeholder="email@example.com" size="large" />
          </Form.Item>

          {/* Password (create only) */}
          {!editing && (
            <Form.Item name="password" label="Password" rules={[{ required: true, min: 6, message: 'Min. 6 characters' }]}>
              <Input.Password placeholder="Min. 6 characters" size="large" />
            </Form.Item>
          )}

          {/* Gender + Status row */}
          <Row gutter={12}>
            <Col span={12}>
              <Form.Item name="gender" label="Gender" initialValue="Male">
                <Select size="large" placeholder="Select gender"
                  options={[{ value: 'Male', label: 'Male' }, { value: 'Female', label: 'Female' }]}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="is_active" label="Status" initialValue={true}>
                <Select size="large" placeholder="Select status"
                  options={[{ value: true, label: 'Active' }, { value: false, label: 'Inactive' }]}
                />
              </Form.Item>
            </Col>
          </Row>

          {/* Default role notice */}
          {/* <div style={{
            padding: '10px 14px', borderRadius: 10, marginBottom: 16,
            background: '#0B6CE008',
            border: '0.5px solid #0B6CE025',
            display: 'flex', alignItems: 'center', gap: 8,
            fontSize: 12, color: 'var(--color-text-secondary)',
          }}>
            <span style={{ fontSize: 14 }}>ℹ️</span>
            New users are assigned the <span style={{ fontWeight: 600, color: '#0B6CE0', margin: '0 3px' }}>USER</span> role by default.
          </div> */}

          <div style={{ display: 'flex', gap: 8 }}>
            <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>
              {editing ? 'Save changes' : 'Create user'}
            </Button>
            <Button style={{ height: 40 }} onClick={() => setOpen(false)}>Cancel</Button>
          </div>
        </Form>
      </Drawer>
    </div>
  );
}