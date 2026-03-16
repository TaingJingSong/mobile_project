import React, { useState, useEffect, useCallback } from 'react';
import {
  Button, Drawer, Form, Input, Select, Space,
  Popconfirm, Tooltip, Row, Col, Tabs, DatePicker, message,
} from 'antd';
import {
  PlusOutlined, EditOutlined, DeleteOutlined, TeamOutlined,
  UserDeleteOutlined, ArrowLeftOutlined, CalendarOutlined,
  FileTextOutlined, CheckCircleOutlined, CloseCircleOutlined,
  ClockCircleOutlined, BellOutlined, SearchOutlined,
  BookOutlined,
} from '@ant-design/icons';
import dayjs from 'dayjs';
import { classesApi } from '../api';
import SchedulesTab from './ScheduleTab';
import StudentsTab from './StudentsTab';
import AttendanceTab from './AttendanceTab';
import AssignmentsTab from './AssignmentsTab';
import { ScheduleEditor } from './ClassesPage';

export const fmt = d => d ? dayjs(d).format('DD MMM YYYY') : '—';
export const isPast = d => d && dayjs(d).isBefore(dayjs());

export const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

export const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.email || u?.username || '—';

export const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.email?.[0]?.toUpperCase() || '?';

export const getUserRole = (members, userId) =>
  members.find(m => (m.user_id || m.member_user?.id) === userId)?.role ?? null;

export const isAdminOrOwner = (members, userId) =>
  ['ADMIN', 'OWNER'].includes(getUserRole(members, userId));

export const card = {
  background: 'var(--color-background-primary)',
  border: '0.5px solid var(--color-border-tertiary)',
  borderRadius: 14,
  padding: '16px',
  marginBottom: 12,
};

export const sectionLabel = {
  display: 'flex',
  alignItems: 'center',
  gap: 8,
  marginBottom: 12,
};

export const sectionBar = {
  width: 3,
  height: 14,
  borderRadius: 2,
  background: '#0B6CE0',
  flexShrink: 0,
};

export const pill = (color, bg) => ({
  display: 'inline-flex',
  alignItems: 'center',
  gap: 4,
  padding: '3px 10px',
  borderRadius: 20,
  fontSize: 11,
  fontWeight: 600,
  background: bg,
  color: color,
  border: `0.5px solid ${color}40`,
});

export const STATUS_OPTIONS = [
  { value: 'PRESENT',    label: 'Present',    color: '#43C6AC', bg: '#43C6AC18', icon: <CheckCircleOutlined /> },
  { value: 'ABSENT',     label: 'Absent',     color: '#FF6B6B', bg: '#FF6B6B18', icon: <CloseCircleOutlined /> },
  { value: 'LATE',       label: 'Late',       color: '#FFA94D', bg: '#FFA94D18', icon: <ClockCircleOutlined /> },
  { value: 'PERMISSION', label: 'Permission', color: '#0B9FD8', bg: '#0B9FD818', icon: <BellOutlined /> },
];
export const optionFor = val => STATUS_OPTIONS.find(o => o.value === val) ?? STATUS_OPTIONS[0];

export function ClassDetailPage({ classId, onBack, currentUserId, isSuperuser }) {
  const [cls,       setCls]       = useState(null);
  const [members,   setMembers]   = useState([]);
  const [schedules, setSchedules] = useState([]);
  const [loading,   setLoading]   = useState(true);
  const [editOpen,  setEditOpen]  = useState(false);
  const [deleting,  setDeleting]  = useState(false);
  const [saving,    setSaving]    = useState(false);
  const [scheduleState, setScheduleState] = useState([]);
  const [form] = Form.useForm();

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [clsRes, membersRes, schedulesRes] = await Promise.all([
        classesApi.get(classId),
        classesApi.members(classId),
        classesApi.schedules(classId),  
      ]);
      setCls(clsRes?.data ?? clsRes);
      setMembers(Array.isArray(membersRes?.data) ? membersRes.data : []);
      setSchedules(Array.isArray(schedulesRes?.data) ? schedulesRes.data : (Array.isArray(schedulesRes) ? schedulesRes : []));
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, [classId]);

  useEffect(() => { load(); }, [load]);

  const myRole    = getUserRole(members, currentUserId);
  const isOwner   = myRole === 'OWNER'  || isSuperuser;
  const isAdmin   = myRole === 'ADMIN';
  const canEdit   = isOwner || isAdmin;   
  const canDelete = isOwner;

  const openEdit = () => {
    form.setFieldsValue({
      name:         cls?.name,
      description:  cls?.description,
      subject_name: cls?.subject?.[0]?.name ?? '',
    });
    setScheduleState(
      (schedules ?? []).map(s => ({
        day_of_week: s.day_of_week - 1,
        start_time:  s.start_time?.slice(0, 5) ?? '08:00',
        end_time:    s.end_time?.slice(0, 5)   ?? '10:00',
        room:        s.room ?? '',
      }))
    );
    setEditOpen(true);
  };

  const handleEdit = async (vals) => {
    setSaving(true);
    try {
      const payload = {
        name:        vals.name,
        description: vals.description || null,
        subject:     { name: vals.subject_name || vals.name, description: null },
        schedules:   scheduleState.map(s => ({
          day_of_week: s.day_of_week + 1,
          start_time:  s.start_time,
          end_time:    s.end_time,
          room:        s.room || null,
        })),
      };
      await classesApi.update(classId, payload);
      message.success('Class updated');
      setEditOpen(false);
      load();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async () => {
    setDeleting(true);
    try {
      await classesApi.delete(classId);
      message.success('Class deleted');
      onBack();
    } catch (e) { message.error(e.message); }
    finally { setDeleting(false); }
  };

  const tabItems = [
    {
      key: 'schedules',
      label: (
        <span style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
          <CalendarOutlined />
          Schedules
          {schedules.length > 0 && (
            <span style={{ ...pill('#43C6AC', '#43C6AC18'), padding: '1px 6px' }}>
              {schedules.length}
            </span>
          )}
        </span>
      ),
      children: <SchedulesTab schedules={schedules} />,
    },
    {
      key: 'members',
      label: (
        <span style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
          <TeamOutlined /> Members{' '}
          {members.length > 0 && (
            <span style={{ ...pill('#0B6CE0', '#0B6CE018'), padding: '1px 6px' }}>
              {members.length}
            </span>
          )}
        </span>
      ),
      children: <StudentsTab classId={classId} members={members} setMembers={setMembers} currentUserId={currentUserId} />,
    },
    {
      key: 'attendance',
      label: <span style={{ display: 'flex', alignItems: 'center', gap: 6 }}><CalendarOutlined /> Attendance</span>,
      children: <AttendanceTab classId={classId} members={members} schedules={schedules} currentUserId={currentUserId} />,
    },
    {
      key: 'assignments',
      label: <span style={{ display: 'flex', alignItems: 'center', gap: 6 }}><FileTextOutlined /> Assignments</span>,
      children: <AssignmentsTab classId={classId} members={members} currentUserId={currentUserId} isSuperuser={isSuperuser} />,
    },
  ];
  
  const initials = cls?.name?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';

  const accent = avatarColor(cls?.id ?? cls?.name ?? '');

  return (
    <div>
      <Button type="text" icon={<ArrowLeftOutlined />} onClick={onBack}
        style={{ color: 'var(--color-text-secondary)', marginBottom: 16, paddingLeft: 0, fontWeight: 500 }}>
        Back to Classes
      </Button>

      {/* Class header card */}
      <div style={{ ...card, padding: 0, overflow: 'hidden', marginBottom: 16 }}>
        <div style={{ height: 4, background: `linear-gradient(90deg, ${accent}, ${accent}50)` }} />
        <div style={{ padding: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
            <div style={{ width: 52, height: 52, borderRadius: 14, background: `${accent}18`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 18, color: accent, flexShrink: 0 }}>
              {loading ? '?' : initials}
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontWeight: 700, fontSize: 17, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {loading ? '—' : cls?.name}
              </div>
              <div style={{ display: 'flex', gap: 8, marginTop: 4, flexWrap: 'wrap' }}>
                {myRole && <span style={{ ...pill(accent, `${accent}18`), fontSize: 11 }}>{myRole}</span>}
                {isSuperuser && !myRole && <span style={{ ...pill('#0B6CE0', '#0B6CE018'), fontSize: 11 }}>Superuser</span>}
              </div>
            </div>

            {/* Member count */}
            <div style={{ ...pill('#0B6CE0', '#0B6CE018'), flexShrink: 0 }}>
              <TeamOutlined style={{ fontSize: 12 }} /> {members.length}
            </div>

            {/* Action buttons — role gated */}
            {canEdit && (
              <Tooltip title="Edit class">
                <Button
                  icon={<EditOutlined />}
                  size="small"
                  onClick={openEdit}
                  style={{ flexShrink: 0 }}
                />
              </Tooltip>
            )}
            {canDelete && (
              <Popconfirm
                title="Delete this class?"
                description="This action cannot be undone."
                okText="Delete"
                okButtonProps={{ danger: true }}
                onConfirm={handleDelete}
              >
                <Tooltip title="Delete class">
                  <Button
                    icon={<DeleteOutlined />}
                    size="small"
                    danger
                    loading={deleting}
                    style={{ flexShrink: 0 }}
                  />
                </Tooltip>
              </Popconfirm>
            )}
          </div>
          {cls?.description && (
            <div style={{ marginTop: 10, paddingTop: 10, borderTop: '0.5px solid var(--color-border-tertiary)', fontSize: 13, color: 'var(--color-text-secondary)' }}>
              {cls.description}
            </div>
          )}
        </div>
      </div>

      {/* Tabs */}
      <div style={{ background: 'var(--color-background-primary)', border: '0.5px solid var(--color-border-tertiary)', borderRadius: 14, overflow: 'hidden' }}>
        <Tabs defaultActiveKey="schedules" items={tabItems} style={{ padding: '0 20px' }}
          tabBarStyle={{ marginBottom: 0, borderBottom: '0.5px solid var(--color-border-tertiary)' }} />
      </div>

      {/* Edit drawer */}
      <Drawer title="Edit Class" open={editOpen} onClose={() => setEditOpen(false)} width={500} destroyOnClose>
        <Form form={form} layout="vertical" onFinish={handleEdit} requiredMark={false}>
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
              {scheduleState.length > 0 && (
                <span style={{ ...pill('#43C6AC', '#43C6AC12'), fontSize: 10, padding: '1px 8px' }}>
                  {scheduleState.length} / 7
                </span>
              )}
            </div>
            <ScheduleEditor value={scheduleState} onChange={setScheduleState} />
          </div>
          <div style={{ display: 'flex', gap: 8 }}>
            <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>Save changes</Button>
            <Button style={{ height: 40 }} onClick={() => setEditOpen(false)}>Cancel</Button>
          </div>
        </Form>
      </Drawer>
    </div>
  );
}