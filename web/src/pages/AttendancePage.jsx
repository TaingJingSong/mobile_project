import React, { useState, useEffect, useCallback } from 'react';
import {
  Table, Button, Drawer, Form, Select, Input,
  Space, Popconfirm, Tooltip, message, Row, Col, DatePicker,
} from 'antd';
import {
  PlusOutlined, EditOutlined, DeleteOutlined,
  CheckCircleOutlined, CloseCircleOutlined,
  ClockCircleOutlined, BellOutlined, FilterOutlined,
} from '@ant-design/icons';
import { PageHeader, IdBadge, EmptyState } from '../components/ui';
import { attendanceApi, classesApi, usersApi } from '../api';
import dayjs from 'dayjs';

const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.email || u?.username || '—';

const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.email?.[0]?.toUpperCase() || '?';

const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

const fmt = d => d ? dayjs(d).format('DD MMM YYYY') : '—';

const STATUS_OPTIONS = [
  { value: 'PRESENT',    label: 'Present',    color: '#43C6AC', bg: '#43C6AC12', icon: <CheckCircleOutlined /> },
  { value: 'ABSENT',     label: 'Absent',     color: '#FF6B6B', bg: '#FF6B6B12', icon: <CloseCircleOutlined /> },
  { value: 'LATE',       label: 'Late',       color: '#FFA94D', bg: '#FFA94D12', icon: <ClockCircleOutlined /> },
  { value: 'PERMISSION', label: 'Permission', color: '#0B9FD8', bg: '#0B9FD812', icon: <BellOutlined /> },
];
const optionFor = val => STATUS_OPTIONS.find(o => o.value?.toUpperCase() === val?.toUpperCase()) ?? STATUS_OPTIONS[0];

const pill = (color, bg) => ({
  display: 'inline-flex', alignItems: 'center', gap: 4,
  padding: '3px 10px', borderRadius: 20,
  fontSize: 11, fontWeight: 600,
  background: bg, color,
  border: `0.5px solid ${color}40`,
});

export function AttendancePage() {
  const [records,  setRecords]  = useState([]);
  const [classes,  setClasses]  = useState([]);
  const [users,    setUsers]    = useState([]);
  const [loading,  setLoading]  = useState(true);
  const [saving,   setSaving]   = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [editing,  setEditing]  = useState(null);
  const [filters,  setFilters]  = useState({ class_id: '', status: '', user_id: '' });
  const [form] = Form.useForm();

  const loadRef = useCallback(async () => {
    try {
      const [cRes, uRes] = await Promise.all([
        classesApi.list(),
        usersApi.list(),
      ]);
      // Handle both { data: [] } and plain []
      const classList = Array.isArray(cRes)      ? cRes      : (Array.isArray(cRes?.data)  ? cRes.data  : []);
      const userList  = Array.isArray(uRes)      ? uRes      : (Array.isArray(uRes?.data)  ? uRes.data  : []);
      setClasses(classList);
      setUsers(userList);
    } catch (e) { message.error('Failed to load classes/users'); }
  }, []);

  const loadRecords = useCallback(async () => {
    setLoading(true);
    try {
      const params = Object.fromEntries(Object.entries(filters).filter(([, v]) => v));
      const res = await attendanceApi.list(params);
      setRecords(Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : []));
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, [filters]);

  useEffect(() => { loadRef(); },     [loadRef]);
  useEffect(() => { loadRecords(); }, [loadRecords]);

  const openCreate = () => { setEditing(null); form.resetFields(); setDrawerOpen(true); };
  const openEdit   = (r) => {
    setEditing(r);
    form.setFieldsValue({
      class_id: r.class_id,
      user_id:  r.user_id,
      status:   r.status?.toUpperCase(),
      remark:   r.remark,
      date:     r.date ? dayjs(r.date) : null,
    });
    setDrawerOpen(true);
  };

  const handleSave = async (vals) => {
    setSaving(true);
    try {
      const payload = { ...vals, date: vals.date?.toISOString() ?? null };
      editing
        ? await attendanceApi.update(editing.id, payload)
        : await attendanceApi.create(payload);
      message.success(editing ? 'Record updated' : 'Attendance recorded');
      setDrawerOpen(false);
      loadRecords();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async (id) => {
    try { await attendanceApi.delete(id); message.success('Deleted'); loadRecords(); }
    catch (e) { message.error(e.message); }
  };

  const counts = records.reduce((acc, r) => {
    const key = r.status?.toUpperCase();
    acc[key] = (acc[key] || 0) + 1;
    return acc;
  }, {});

  const hasFilters = filters.class_id || filters.status || filters.user_id;

  const cols = [
    {
      title: 'Student', key: 'student',
      render: (_, r) => {
        const u     = r.student ?? r.user ?? {};
        const color = avatarColor(r.user_id);
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{
              width: 32, height: 32, borderRadius: 9, flexShrink: 0,
              background: `${color}18`, overflow: 'hidden',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 11, color,
            }}>
              {u.image_link
                ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                : memberInitials(u)}
            </div>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontWeight: 500, fontSize: 13, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {memberName(u) !== '—' ? memberName(u) : r.user_id}
              </div>
              {u.email && <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>{u.email}</div>}
            </div>
          </div>
        );
      },
    },
    {
      title: 'Class', key: 'class', width: 280,
      render: (_, r) => {
        const cls = r.class_ ?? r.class ?? classes.find(c => c.id === r.class_id);
        const color = avatarColor(r.class_id);
        return cls ? (
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <div style={{
              width: 26, height: 26, borderRadius: 7, flexShrink: 0,
              background: `${color}18`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 10, color,
            }}>
              {cls.name?.slice(0, 2).toUpperCase()}
            </div>
            <span style={{ fontSize: 13, color: 'var(--color-text-primary)', fontWeight: 500, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {cls.name}
            </span>
          </div>
        ) : (
          <span style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>{r.class_id}</span>
        );
      },
    },
    {
      title: 'Date', dataIndex: 'date', key: 'date', width: 120,
      render: v => <span style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>{fmt(v)}</span>,
    },
    {
      title: 'Status', dataIndex: 'status', key: 'status', width: 130,
      render: s => {
        const o = optionFor(s);
        return (
          <span style={pill(o.color, o.bg)}>
            <span style={{ fontSize: 12 }}>{o.icon}</span> {o.label}
          </span>
        );
      },
    },
    // {
    //   title: 'Remark', dataIndex: 'remark', key: 'remark',
    //   render: v => <span style={{ fontSize: 12, color: 'var(--color-text-secondary)', fontStyle: v ? 'normal' : 'italic' }}>{v || '—'}</span>,
    // },
    {
      title: 'Actions', key: 'actions', width: 100, fixed: 'right',
      render: (_, r) => (
        <Space size={4}>
          {/* <Tooltip title="Edit">
            <Button size="small" icon={<EditOutlined />} onClick={() => openEdit(r)} />
          </Tooltip> */}
          <Popconfirm title="Delete this record?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDelete(r.id)}>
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
        title="Attendance"
        subtitle={`${records.length} record${records.length !== 1 ? 's' : ''}${hasFilters ? ' (filtered)' : ''}`}
        // action={<Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>Record Attendance</Button>}
      />

      {/* ── Summary chips ───────────────────────────────────────────────── */}
      <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
        {STATUS_OPTIONS.map(o => {
          const isActive = filters.status === o.value;
          return (
            <button
              key={o.value}
              onClick={() => setFilters(f => ({ ...f, status: isActive ? '' : o.value }))}
              style={{
                display: 'flex', alignItems: 'center', gap: 8,
                padding: '9px 16px', borderRadius: 10, cursor: 'pointer',
                border: `0.5px solid ${isActive ? o.color : `${o.color}30`}`,
                background: isActive ? o.bg : 'var(--color-background-primary)',
                transition: 'all .15s',
              }}
            >
              <span style={{ color: o.color, fontSize: 14 }}>{o.icon}</span>
              <span style={{ color: o.color, fontWeight: 600, fontSize: 13 }}>{o.label}</span>
              <span style={{
                background: `${o.color}20`, color: o.color,
                fontWeight: 700, fontSize: 11, padding: '1px 8px', borderRadius: 20,
              }}>
                {counts[o.value] ?? 0}
              </span>
            </button>
          );
        })}
      </div>

      {/* ── Filters ─────────────────────────────────────────────────────── */}
      <div style={{
        display: 'flex', gap: 10, flexWrap: 'wrap', alignItems: 'center',
        padding: '14px 16px',
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 12,
      }}>
        <FilterOutlined style={{ fontSize: 13, color: 'var(--color-text-secondary)' }} />

        {/* Class filter */}
        <Select
          placeholder="All classes"
          allowClear
          showSearch
          optionFilterProp="label"
          style={{ width: 220 }}
          value={filters.class_id || undefined}
          onChange={v => setFilters(f => ({ ...f, class_id: v ?? '' }))}
          options={classes.map(c => ({ value: c.id, label: c.name }))}
        />

        {/* Student filter */}
        <Select
          placeholder="All students"
          allowClear
          showSearch
          optionFilterProp="label"
          style={{ width: 220 }}
          value={filters.user_id || undefined}
          onChange={v => setFilters(f => ({ ...f, user_id: v ?? '' }))}
          options={users.map(u => ({ value: u.id, label: memberName(u) || u.email || u.id }))}
        />

        {/* Status filter */}
        <Select
          placeholder="All statuses"
          allowClear
          style={{ width: 150 }}
          value={filters.status || undefined}
          onChange={v => setFilters(f => ({ ...f, status: v ?? '' }))}
          options={STATUS_OPTIONS.map(o => ({
            value: o.value,
            label: (
              <span style={{ display: 'flex', alignItems: 'center', gap: 6, color: o.color }}>
                {o.icon} {o.label}
              </span>
            ),
          }))}
        />

        {hasFilters && (
          <button
            onClick={() => setFilters({ class_id: '', status: '', user_id: '' })}
            style={{
              padding: '5px 12px', borderRadius: 8, border: '0.5px solid var(--color-border-tertiary)',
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

      {/* ── Table ───────────────────────────────────────────────────────── */}
      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 14, overflow: 'hidden',
      }}>
        <Table
          dataSource={records} columns={cols} rowKey="id" loading={loading}
          size="middle" scroll={{ x: 900 }}
          pagination={{ pageSize: 15, showSizeChanger: false }}
          locale={{ emptyText: <EmptyState text="No attendance records" /> }}
          style={{ background: 'transparent' }}
        />
      </div>

      {/* ── Create / Edit drawer ─────────────────────────────────────────── */}
      <Drawer
        title={editing ? 'Edit Attendance Record' : 'Record Attendance'}
        open={drawerOpen}
        onClose={() => setDrawerOpen(false)}
        width={460}
        destroyOnClose
      >
        <Form form={form} layout="vertical" onFinish={handleSave} requiredMark={false}>
          <Row gutter={12}>
            <Col span={12}>
              <Form.Item name="class_id" label="Class" rules={[{ required: true }]}>
                <Select
                  placeholder="Select class" showSearch
                  optionFilterProp="label" size="large"
                  options={classes.map(c => ({ value: c.id, label: c.name }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="user_id" label="Student" rules={[{ required: true }]}>
                <Select
                  placeholder="Select student" showSearch
                  optionFilterProp="label" size="large"
                  options={users.map(u => ({ value: u.id, label: memberName(u) || u.email || u.id }))}
                />
              </Form.Item>
            </Col>
          </Row>
          <Row gutter={12}>
            <Col span={12}>
              <Form.Item name="status" label="Status" rules={[{ required: true }]}>
                <Select size="large" placeholder="Select status">
                  {STATUS_OPTIONS.map(o => (
                    <Select.Option key={o.value} value={o.value}>
                      <span style={{ display: 'flex', alignItems: 'center', gap: 6, color: o.color }}>
                        {o.icon} {o.label}
                      </span>
                    </Select.Option>
                  ))}
                </Select>
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="date" label="Date" rules={[{ required: true }]}>
                <DatePicker style={{ width: '100%' }} size="large" />
              </Form.Item>
            </Col>
          </Row>
          <Form.Item name="remark" label="Remark">
            <Input.TextArea rows={3} placeholder="Optional note…" />
          </Form.Item>
          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>
              {editing ? 'Save changes' : 'Record'}
            </Button>
            <Button style={{ height: 40 }} onClick={() => setDrawerOpen(false)}>Cancel</Button>
          </div>
        </Form>
      </Drawer>
    </div>
  );
}