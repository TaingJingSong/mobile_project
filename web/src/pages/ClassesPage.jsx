// src/pages/ClassesPage.jsx
import React, { useState, useEffect, useCallback } from 'react';
import {
  Table, Button, Drawer, Form, Input, Select, Space,
  Popconfirm, Tooltip, message, Row, Col, TimePicker,
} from 'antd';
import {
  PlusOutlined, EditOutlined, DeleteOutlined,
  TeamOutlined, UserDeleteOutlined, EyeOutlined,
  SearchOutlined, CloseCircleOutlined, CalendarOutlined,
  ClockCircleOutlined, EnvironmentOutlined,
} from '@ant-design/icons';
import { PageHeader, IdBadge, EmptyState } from '../components/ui';
import { ClassDetailPage } from './ClassDetailPage';
import { classesApi, usersApi } from '../api';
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

const getUserRole    = (members, userId) =>
  members.find(m => (m.user_id || m.member_user?.id) === userId)?.role ?? null;
const canManageClass = (members, userId) =>
  ['ADMIN', 'OWNER'].includes(getUserRole(members, userId));

const pill = (color, bg) => ({
  display: 'inline-flex', alignItems: 'center', gap: 4,
  padding: '3px 10px', borderRadius: 20, fontSize: 11, fontWeight: 600,
  background: bg, color, border: `0.5px solid ${color}40`,
});

const sectionLabel = { display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 };
const sectionBar   = (color = '#0B6CE0') => ({ width: 3, height: 14, borderRadius: 2, background: color, flexShrink: 0 });

const DAY_NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const DAY_COLORS = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B', '#9B59B6'];
const dayColor = dow => DAY_COLORS[dow] ?? '#0B6CE0';

export function ScheduleEditor({ value = [], onChange }) {
  const usedDays = new Set(value.map(s => s.day_of_week));
  const availableDays = DAY_NAMES
    .map((name, idx) => ({ name, idx }))
    .filter(d => !usedDays.has(d.idx));

  const addDay = (dow) => {
    onChange([...value, { day_of_week: dow, start_time: '08:00', end_time: '10:00', room: '' }]);
  };

  const removeDay = (dow) => {
    onChange(value.filter(s => s.day_of_week !== dow));
  };

  const updateField = (dow, field, val) => {
    onChange(value.map(s => s.day_of_week === dow ? { ...s, [field]: val } : s));
  };

  const sorted = [...value].sort((a, b) => a.day_of_week - b.day_of_week);

  return (
    <div>
      {/* Existing schedules */}
      {sorted.length > 0 && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginBottom: 12 }}>
          {sorted.map(s => {
            const color = dayColor(s.day_of_week);
            return (
              <div key={s.day_of_week} style={{
                borderRadius: 12, overflow: 'hidden',
                border: `0.5px solid ${color}30`,
                background: 'var(--color-background-primary)',
              }}>
                {/* Day header */}
                <div style={{
                  display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                  padding: '8px 12px', background: `${color}10`,
                }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                    <div style={{
                      padding: '2px 10px', borderRadius: 20, fontSize: 11, fontWeight: 700,
                      background: color, color: '#fff',
                    }}>
                      {DAY_NAMES[s.day_of_week]}
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => removeDay(s.day_of_week)}
                    style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#FF6B6B', fontSize: 13, padding: 4 }}
                  >
                    <DeleteOutlined />
                  </button>
                </div>

                {/* Fields */}
                <div style={{ padding: '10px 12px', display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                  {/* Start time */}
                  <div style={{ flex: 1, minWidth: 100 }}>
                    <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginBottom: 4, fontWeight: 500 }}>Start</div>
                    <TimePicker
                      format="HH:mm"
                      value={s.start_time ? dayjs(s.start_time, 'HH:mm') : null}
                      onChange={(_, str) => updateField(s.day_of_week, 'start_time', str)}
                      size="small"
                      style={{ width: '100%' }}
                      allowClear={false}
                    />
                  </div>

                  {/* End time */}
                  <div style={{ flex: 1, minWidth: 100 }}>
                    <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginBottom: 4, fontWeight: 500 }}>End</div>
                    <TimePicker
                      format="HH:mm"
                      value={s.end_time ? dayjs(s.end_time, 'HH:mm') : null}
                      onChange={(_, str) => updateField(s.day_of_week, 'end_time', str)}
                      size="small"
                      style={{ width: '100%' }}
                      allowClear={false}
                    />
                  </div>

                  {/* Room */}
                  <div style={{ flex: 1, minWidth: 100 }}>
                    <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginBottom: 4, fontWeight: 500 }}>Room</div>
                    <Input
                      placeholder="e.g. B201"
                      value={s.room}
                      onChange={e => updateField(s.day_of_week, 'room', e.target.value)}
                      size="small"
                    />
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Add day buttons */}
      {availableDays.length > 0 && (
        <div>
          <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginBottom: 6, fontWeight: 500 }}>
            Add schedule day {value.length > 0 ? `(${value.length}/7)` : ''}
          </div>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
            {availableDays.map(d => (
              <button
                key={d.idx}
                type="button"
                onClick={() => addDay(d.idx)}
                style={{
                  padding: '4px 12px', borderRadius: 20, cursor: 'pointer',
                  fontSize: 12, fontWeight: 600,
                  background: `${dayColor(d.idx)}12`,
                  color: dayColor(d.idx),
                  border: `0.5px solid ${dayColor(d.idx)}40`,
                  transition: 'all .12s',
                }}
                onMouseEnter={e => e.currentTarget.style.background = `${dayColor(d.idx)}25`}
                onMouseLeave={e => e.currentTarget.style.background = `${dayColor(d.idx)}12`}
              >
                + {d.name.slice(0, 3)}
              </button>
            ))}
          </div>
        </div>
      )}

      {value.length === 7 && (
        <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', fontStyle: 'italic', marginTop: 4 }}>
          Maximum 7 schedules reached (one per day)
        </div>
      )}
    </div>
  );
}

function AddMembersDrawer({ open, onClose, classId, existingIds, onAdded }) {
  const [search,    setSearch]    = useState('');
  const [results,   setResults]   = useState([]);
  const [selected,  setSelected]  = useState([]);
  const [searching, setSearching] = useState(false);
  const [adding,    setAdding]    = useState(false);

  const doSearch = async (q) => {
    setSearch(q);
    if (!q.trim()) { setResults([]); return; }
    setSearching(true);
    try {
      const res  = await usersApi.list({ search: q });
      const list = Array.isArray(res) ? res : (res?.data ?? []);
      setResults(list.filter(u => !existingIds.has(u.id) && !selected.find(s => s.id === u.id)));
    } catch { setResults([]); }
    finally { setSearching(false); }
  };

  const selectUser    = (u) => { setSelected(prev => [...prev, u]); setResults(prev => prev.filter(r => r.id !== u.id)); };
  const removeSelected = (id) => setSelected(prev => prev.filter(u => u.id !== id));

  const handleAdd = async () => {
    if (!selected.length) return;
    setAdding(true);
    let successCount = 0;
    const failed = [];
    for (const u of selected) {
      try { await classesApi.addMember(classId, u.id); successCount++; }
      catch { failed.push(memberName(u)); }
    }
    if (failed.length) message.warning(`${successCount} added. Already a member: ${failed.join(', ')}`);
    else message.success(`${successCount} member(s) added`);
    await onAdded();
    setSelected([]); setSearch(''); setResults([]);
    onClose(); setAdding(false);
  };

  const handleClose = () => { setSelected([]); setSearch(''); setResults([]); onClose(); };

  return (
    <Drawer title="Add Members" open={open} onClose={handleClose} width={440} destroyOnClose>
      {selected.length > 0 && (
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 14, padding: '10px 12px', background: 'var(--color-background-secondary)', borderRadius: 10, border: '0.5px solid var(--color-border-tertiary)' }}>
          {selected.map(u => (
            <div key={u.id} style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '4px 8px 4px 6px', background: '#0B6CE018', borderRadius: 20, border: '0.5px solid #0B6CE040' }}>
              <div style={{ width: 20, height: 20, borderRadius: '50%', background: '#0B6CE030', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 10, fontWeight: 700, color: '#0B6CE0' }}>
                {memberInitials(u)}
              </div>
              <span style={{ fontSize: 12, fontWeight: 500, color: '#0B6CE0', maxWidth: 120, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{memberName(u)}</span>
              <CloseCircleOutlined style={{ fontSize: 13, color: '#0B6CE0', cursor: 'pointer' }} onClick={() => removeSelected(u.id)} />
            </div>
          ))}
        </div>
      )}
      <Input prefix={<SearchOutlined style={{ color: 'var(--color-text-secondary)' }} />} placeholder="Search by name or email…" value={search} onChange={e => doSearch(e.target.value)} size="large" allowClear onClear={() => { setSearch(''); setResults([]); }} style={{ marginBottom: 12 }} />
      <div style={{ minHeight: 120, marginBottom: 24 }}>
        {searching && <div style={{ textAlign: 'center', padding: '24px 0', color: 'var(--color-text-secondary)', fontSize: 13 }}>Searching…</div>}
        {!searching && search && results.length === 0 && <div style={{ textAlign: 'center', padding: '24px 0', color: 'var(--color-text-secondary)', fontSize: 13 }}>No users found</div>}
        {!searching && !search && <div style={{ textAlign: 'center', padding: '24px 0', color: 'var(--color-text-secondary)', fontSize: 13 }}>Type a name or email to search</div>}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          {results.map(u => {
            const color = avatarColor(u.id);
            return (
              <div key={u.id} onClick={() => selectUser(u)} style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '10px 14px', borderRadius: 12, cursor: 'pointer', background: 'var(--color-background-primary)', border: '0.5px solid var(--color-border-tertiary)', transition: 'border-color .15s' }}
                onMouseEnter={e => e.currentTarget.style.borderColor = '#0B6CE060'}
                onMouseLeave={e => e.currentTarget.style.borderColor = 'var(--color-border-tertiary)'}
              >
                <div style={{ width: 40, height: 40, borderRadius: 11, flexShrink: 0, background: `${color}18`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 14, color, overflow: 'hidden' }}>
                  {u.image_link ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover', borderRadius: 11 }} alt="" /> : memberInitials(u)}
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 500, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{memberName(u)}</div>
                  <div style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>{u.email}</div>
                </div>
                <div style={{ width: 28, height: 28, borderRadius: '50%', border: '0.5px solid #0B6CE040', background: '#0B6CE010', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#0B6CE0', fontSize: 14 }}>
                  <PlusOutlined />
                </div>
              </div>
            );
          })}
        </div>
      </div>
      <div style={{ display: 'flex', gap: 8 }}>
        <Button type="primary" loading={adding} disabled={!selected.length} style={{ flex: 1, height: 40 }} onClick={handleAdd}>
          {selected.length > 0 ? `Add ${selected.length} member${selected.length > 1 ? 's' : ''}` : 'Add members'}
        </Button>
        <Button style={{ height: 40 }} onClick={handleClose}>Cancel</Button>
      </div>
    </Drawer>
  );
}

function MembersDrawer({ open, onClose, activeClass, currentUserId }) {
  const [members, setMembers] = useState([]);
  const [loading, setLoading] = useState(false);
  const [addOpen, setAddOpen] = useState(false);

  const loadMembers = useCallback(async () => {
    if (!activeClass) return;
    setLoading(true);
    try {
      const res = await classesApi.members(activeClass.id);
      setMembers(Array.isArray(res) ? res : (res?.data ?? []));
    } catch { setMembers([]); }
    finally { setLoading(false); }
  }, [activeClass]);

  useEffect(() => { if (open) loadMembers(); }, [open, loadMembers]);

  const handleRemove = async (userId) => {
    try {
      await classesApi.removeMember(activeClass.id, userId);
      setMembers(prev => prev.filter(m => (m.user_id || m.member_user?.id) !== userId));
      message.success('Member removed');
    } catch (e) { message.error(e.message); }
  };

  const canManage   = canManageClass(members, currentUserId);
  const existingIds = new Set(members.map(m => m.user_id || m.member_user?.id));
  const owners      = members.filter(m => m.role === 'OWNER');
  const admins      = members.filter(m => m.role === 'ADMIN');
  const regular     = members.filter(m => m.role === 'MEMBER');

  const renderGroup = (label, list, color) => {
    if (!list.length) return null;
    return (
      <div style={{ marginBottom: 20 }}>
        <div style={sectionLabel}>
          <div style={sectionBar(color)} />
          <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>{label}</span>
          <span style={{ ...pill(color, `${color}18`), padding: '1px 8px' }}>{list.length}</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          {list.map(m => {
            const u   = m.member_user ?? {};
            const uid = m.user_id || u.id;
            return (
              <div key={uid} style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '10px 14px', borderRadius: 12, background: 'var(--color-background-primary)', border: '0.5px solid var(--color-border-tertiary)' }}>
                <div style={{ width: 40, height: 40, borderRadius: 11, flexShrink: 0, background: `${color}18`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 14, color, overflow: 'hidden' }}>
                  {u.image_link ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover', borderRadius: 11 }} alt="" /> : memberInitials(u)}
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 500, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{memberName(u)}</div>
                  <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 1 }}>{u.email}</div>
                </div>
                <span style={pill(color, `${color}18`)}>{label.replace(/s$/, '')}</span>
                {canManage && m.role === 'MEMBER' && (
                  <Popconfirm title="Remove this member?" okText="Remove" okButtonProps={{ danger: true }} onConfirm={() => handleRemove(uid)}>
                    <Button size="small" danger icon={<UserDeleteOutlined />} />
                  </Popconfirm>
                )}
              </div>
            );
          })}
        </div>
      </div>
    );
  };

  return (
    <>
      <Drawer
        title={activeClass ? `${activeClass.name} — Members` : 'Members'}
        open={open} onClose={onClose} width={480}
        extra={canManage && <Button type="primary" icon={<PlusOutlined />} size="small" onClick={() => setAddOpen(true)}>Add Members</Button>}
      >
        {loading
          ? <div style={{ textAlign: 'center', padding: 32, color: 'var(--color-text-secondary)' }}>Loading…</div>
          : members.length === 0
            ? <EmptyState text="No members yet" />
            : <>{renderGroup('Owners', owners, '#0B6CE0')}{renderGroup('Admins', admins, '#0B9FD8')}{renderGroup('Members', regular, '#3D5FA0')}</>
        }
      </Drawer>
      {activeClass && <AddMembersDrawer open={addOpen} onClose={() => setAddOpen(false)} classId={activeClass.id} existingIds={existingIds} onAdded={loadMembers} />}
    </>
  );
}

export function ClassesPage({ currentUserId, isSuperuser }) {
  const [classes,     setClasses]     = useState([]);
  const [loading,     setLoading]     = useState(true);
  const [saving,      setSaving]      = useState(false);
  const [formOpen,    setFormOpen]    = useState(false);
  const [editing,     setEditing]     = useState(null);
  const [detailId,    setDetailId]    = useState(null);
  const [memberOpen,  setMemberOpen]  = useState(false);
  const [activeClass, setActiveClass] = useState(null);
  const [schedules,   setSchedules]   = useState([]);
  const [form] = Form.useForm();

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await classesApi.mobileList();
      setClasses(Array.isArray(res.data) ? res.data : (Array.isArray(res) ? res : []));
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, []);

  useEffect(() => { load(); }, [load]);

  const openCreate = () => {
    setEditing(null);
    setSchedules([]);
    form.resetFields();
    setFormOpen(true);
  };

  const openEdit = (c) => {
    setEditing(c);
    setSchedules(
      (c.schedules ?? []).map(s => ({
        day_of_week: s.day_of_week - 1,          // ← 1→0, 2→1, ... 7→6
        start_time:  s.start_time?.slice(0, 5) ?? '08:00',
        end_time:    s.end_time?.slice(0, 5)   ?? '10:00',
        room:        s.room ?? '',
      }))
    );
    form.setFieldsValue({
      name:         c.name,
      description:  c.description,
      subject_name: c.subject?.firstOrNull?.name ?? c.subject?.[0]?.name ?? '',
    });
    setFormOpen(true);
  };

  const handleSave = async (vals) => {
    setSaving(true);
    try {
      const payload = {
        name:        vals.name,
        description: vals.description || null,
        subject:     { name: vals.subject_name || vals.name, description: null },
        schedules:   schedules.map(s => ({
          day_of_week: s.day_of_week + 1,  
          start_time:  s.start_time,
          end_time:    s.end_time,
          room:        s.room || null,
        })),
      };
      editing
        ? await classesApi.update(editing.id, payload)
        : await classesApi.mobileCreate(payload);
      message.success(editing ? 'Class updated' : 'Class created');
      setFormOpen(false);
      load();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async (id) => {
    try { await classesApi.delete(id); message.success('Class deleted'); load(); }
    catch (e) { message.error(e.message); }
  };

  if (detailId) {
    return (
      <ClassDetailPage
        classId={detailId}
        onBack={() => setDetailId(null)}
        currentUserId={currentUserId}
        isSuperuser={isSuperuser}
      />
    );
  }

  const cols = [
    {
      title: 'Class', key: 'class',
      render: (_, r) => {
        const color    = avatarColor(r.id);
        const initials = r.name?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{ width: 38, height: 38, borderRadius: 10, flexShrink: 0, background: `${color}18`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 13, color }}>
              {initials}
            </div>
            <div style={{ minWidth: 0 }}>
              <button style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 0, textAlign: 'left' }} onClick={() => setDetailId(r.id)}>
                <span style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)' }}>{r.name}</span>
              </button>
              {r.description && (
                <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', maxWidth: 260 }}>
                  {r.description}
                </div>
              )}
            </div>
          </div>
        );
      },
    },
    {
      title: 'Schedules', key: 'schedules', width: 200,
      render: (_, r) => {
        const scheds = r.schedules ?? [];
        if (!scheds.length) return <span style={{ fontSize: 12, color: 'var(--color-text-secondary)', fontStyle: 'italic' }}>No schedules</span>;
        return (
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4 }}>
            {scheds.slice(0, 4).map(s => (
              <span key={s.id ?? s.day_of_week} style={{
                fontSize: 10, fontWeight: 700, padding: '2px 7px', borderRadius: 20,
                background: `${dayColor(s.day_of_week - 1)}18`,
                color: dayColor(s.day_of_week - 1),
              }}>
                {DAY_NAMES[s.day_of_week - 1]?.slice(0, 3).toUpperCase()}
              </span>
            ))}
            {scheds.length > 4 && <span style={{ fontSize: 10, color: 'var(--color-text-secondary)' }}>+{scheds.length - 4}</span>}
          </div>
        );
      },
    },
    {
      title: 'Members', key: 'members', width: 110,
      render: (_, r) => (
        <button
          style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 0, color: '#0B6CE0', fontWeight: 600, fontSize: 13, display: 'flex', alignItems: 'center', gap: 4 }}
          onClick={() => { setActiveClass(r); setMemberOpen(true); }}
        >
          <TeamOutlined /> Manage
        </button>
      ),
    },
    {
      // Only show actions column to superuser
      title: '', key: 'actions', width: isSuperuser ? 110 : 60, fixed: 'right',
      render: (_, r) => (
        <Space size={4}>
          <Tooltip title="View detail">
            <Button size="small" icon={<EyeOutlined />} onClick={() => setDetailId(r.id)} />
          </Tooltip>
          {/* Edit + Delete only for superuser in list view */}
          {isSuperuser && (
            <>
              <Tooltip title="Edit">
                <Button size="small" icon={<EditOutlined />} onClick={() => openEdit(r)} />
              </Tooltip>
              <Popconfirm title="Delete this class?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDelete(r.id)}>
                <Button size="small" danger icon={<DeleteOutlined />} />
              </Popconfirm>
            </>
          )}
        </Space>
      ),
    },
  ];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
      <PageHeader
        title="Classes"
        subtitle={`${classes.length} class${classes.length !== 1 ? 'es' : ''}`}
        action={
          // Only superuser (not regular user) can create classes
          !isSuperuser ? null : (
            <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>
              New Class
            </Button>
          )
        }
      />

      {/* Table */}
      <div style={{ background: 'var(--color-background-primary)', border: '0.5px solid var(--color-border-tertiary)', borderRadius: 14, overflow: 'hidden' }}>
        <Table
          dataSource={classes} columns={cols} rowKey="id"
          loading={loading} size="middle" scroll={{ x: 700 }}
          pagination={{ pageSize: 12, showSizeChanger: false }}
          locale={{ emptyText: <EmptyState text="No classes yet" /> }}
          style={{ background: 'transparent' }}
        />
      </div>

      {/* Create / Edit drawer — superuser only */}
      {isSuperuser && (
        <Drawer
          title={editing ? 'Edit Class' : 'New Class'}
          open={formOpen} onClose={() => setFormOpen(false)}
          width={500} destroyOnClose
        >
          <Form form={form} layout="vertical" onFinish={handleSave} requiredMark={false}>
            <Form.Item name="name" label="Class Name" rules={[{ required: true }]}>
              <Input placeholder="e.g. Mathematics Grade 10A" size="large" />
            </Form.Item>
            <Form.Item name="subject_name" label="Subject">
              <Input placeholder="e.g. Mathematics" size="large" />
            </Form.Item>
            <Form.Item name="description" label="Description">
              <Input.TextArea rows={2} placeholder="Class description…" />
            </Form.Item>
            <div style={{ marginBottom: 24 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 10 }}>
                <div style={{ width: 3, height: 14, borderRadius: 2, background: '#43C6AC', flexShrink: 0 }} />
                <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)' }}>Schedules</span>
                {schedules.length > 0 && (
                  <span style={{ ...pill('#43C6AC', '#43C6AC12'), fontSize: 10, padding: '1px 8px' }}>
                    {schedules.length} / 7
                  </span>
                )}
              </div>
              <ScheduleEditor value={schedules} onChange={setSchedules} />
            </div>
            <div style={{ display: 'flex', gap: 8 }}>
              <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>
                {editing ? 'Save changes' : 'Create class'}
              </Button>
              <Button style={{ height: 40 }} onClick={() => setFormOpen(false)}>Cancel</Button>
            </div>
          </Form>
        </Drawer>
      )}

      <MembersDrawer open={memberOpen} onClose={() => setMemberOpen(false)} activeClass={activeClass} currentUserId={currentUserId} />
    </div>
  );
}