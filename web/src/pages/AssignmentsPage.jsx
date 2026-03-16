// src/pages/AssignmentsPage.jsx
import React, { useState, useEffect, useCallback, useRef } from 'react';
import {
  Table, Button, Drawer, Form, Input, Select, DatePicker,
  Space, Popconfirm, Tooltip, message, Row, Col,
} from 'antd';
import { Upload } from 'antd';
import { UploadOutlined, FileOutlined, CloseCircleOutlined } from '@ant-design/icons';
import {
  PlusOutlined, EditOutlined, DeleteOutlined,
  EyeOutlined, LinkOutlined, TrophyOutlined,
  FilterOutlined, CalendarOutlined, TeamOutlined,
} from '@ant-design/icons';
import { PageHeader, IdBadge, EmptyState } from '../components/ui';
import { assignmentsApi, classesApi } from '../api';
import dayjs from 'dayjs';

// ── Helpers ────────────────────────────────────────────────────────────────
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
const isPast = d => d && dayjs(d).isBefore(dayjs());

const pill = (color, bg) => ({
  display: 'inline-flex', alignItems: 'center', gap: 4,
  padding: '3px 10px', borderRadius: 20,
  fontSize: 11, fontWeight: 600,
  background: bg, color,
  border: `0.5px solid ${color}40`,
});

// ══════════════════════════════════════════════════════════════════════════
export function AssignmentsPage() {
  const [assignments, setAssignments] = useState([]);
  const [classes,     setClasses]     = useState([]);
  const [loading,     setLoading]     = useState(true);
  const [saving,      setSaving]      = useState(false);
  const [formOpen,    setFormOpen]    = useState(false);
  const [editing,     setEditing]     = useState(null);
  const [filters,     setFilters]     = useState({ class_id: '', status: '' });

  // Submissions
  const [subOpen,   setSubOpen]   = useState(false);
  const [activeAsn, setActiveAsn] = useState(null);
  const [subs,      setSubs]      = useState([]);
  const [loadingSubs, setLoadingSubs] = useState(false);
  const [grading,   setGrading]   = useState({});
  const gradeRefs = useRef({});

  const [form] = Form.useForm();

  // ── Load classes once ────────────────────────────────────────────────────
  const loadClasses = useCallback(async () => {
    try {
      const res = await classesApi.list();
      const list = Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : []);
      setClasses(list);
    } catch { }
  }, []);

  // ── Load assignments (with filters) ─────────────────────────────────────
  const loadAssignments = useCallback(async () => {
    setLoading(true);
    try {
      const params = Object.fromEntries(Object.entries(filters).filter(([, v]) => v));
      const res = await assignmentsApi.list(params);
      const list = Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : []);
      setAssignments(list);
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, [filters]);

  useEffect(() => { loadClasses(); },     [loadClasses]);
  useEffect(() => { loadAssignments(); }, [loadAssignments]);

  // ── Submissions ──────────────────────────────────────────────────────────
  const openSubmissions = async (asn) => {
    setActiveAsn(asn); setSubOpen(true);
    setSubs([]); setLoadingSubs(true);
    try {
      const res = await assignmentsApi.submissions(asn.id);
      setSubs(Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : []));
    } catch { setSubs([]); }
    finally { setLoadingSubs(false); }
  };

  const handleGrade = async (asnId, subId) => {
    const grade = gradeRefs.current[subId]?.value?.trim();
    if (!grade) return;
    setGrading(g => ({ ...g, [subId]: true }));
    try {
      await assignmentsApi.updateSubmission(asnId, subId, { grade });
      message.success('Grade saved');
      setSubs(prev => prev.map(s => s.id === subId ? { ...s, grade } : s));
    } catch (e) { message.error(e.message); }
    finally { setGrading(g => ({ ...g, [subId]: false })); }
  };

  const handleDeleteSub = async (asnId, subId) => {
    try {
      await assignmentsApi.deleteSubmission(asnId, subId);
      message.success('Submission deleted');
      setSubs(prev => prev.filter(s => s.id !== subId));
    } catch (e) { message.error(e.message); }
  };

  // ── Form ─────────────────────────────────────────────────────────────────
  // const openCreate = () => { setEditing(null); form.resetFields(); setFormOpen(true); };
  const openEdit   = (a) => {
    setEditing(a);
    form.setFieldsValue({
      title:       a.title,
      class_id:    a.class_id,
      description: a.description,
      file_url:    a.file_url,
      due_date:    a.due_date ? dayjs(a.due_date) : null,
    });
    setFormOpen(true);
  };

  // Add file state alongside other state
  const [fileList, setFileList] = useState([]);

  // Reset file on openCreate / openEdit
  const openCreate = () => {
    setEditing(null); form.resetFields();
    setFileList([]);
    setFormOpen(true);
  };

  const handleSave = async (vals) => {
    setSaving(true);
    try {
      const payload = {
        ...vals,
        due_date: vals.due_date?.toISOString(),
        description: vals.description || null,
        file_url: '',   // always empty string initially, matching mobile
      };

      let result;
      if (editing) {
        result = await assignmentsApi.update(editing.id, payload);
      } else {
        result = await assignmentsApi.create(payload);
      }

      // Upload file if selected — matching mobile's uploadFile call
      if (fileList.length > 0 && fileList[0].originFileObj) {
        const classId = vals.class_id ?? editing?.class_id;
        try {
          await fileApi.upload(fileList[0].originFileObj, { folder: 'assignments', class_id: classId });
          message.success('File uploaded successfully');
        } catch { message.warning('Assignment saved but file upload failed'); }
      }

      message.success(editing ? 'Assignment updated' : 'Assignment created');
      setFormOpen(false);
      setFileList([]);
      loadAssignments();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async (id) => {
    try { await assignmentsApi.delete(id); message.success('Deleted'); loadAssignments(); }
    catch (e) { message.error(e.message); }
  };

  // ── Derived ───────────────────────────────────────────────────────────────
  const overdueCount = assignments.filter(a => isPast(a.due_date)).length;
  const activeCount  = assignments.filter(a => !isPast(a.due_date)).length;
  const hasFilters   = filters.class_id || filters.status;

  // ── Table columns ─────────────────────────────────────────────────────────
  const cols = [
    {
      title: 'Assignment', key: 'assignment',
      render: (_, r) => {
        const overdue  = isPast(r.due_date);
        const dueColor = overdue ? '#FF6B6B' : '#43C6AC';
        const initials = r.title?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{
              width: 36, height: 36, borderRadius: 10, flexShrink: 0,
              background: `${dueColor}18`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 12, color: dueColor,
            }}>
              {initials}
            </div>
            <div style={{ minWidth: 0 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                <button
                  onClick={() => openSubmissions(r)}
                  style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 0, textAlign: 'left' }}
                >
                  <span style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)' }}>{r.title}</span>
                </button>
                <span style={pill(dueColor, `${dueColor}18`)}>
                  {overdue ? 'Overdue' : 'Active'}
                </span>
              </div>
              {r.description && (
                <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 1, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', maxWidth: 280 }}>
                  {r.description}
                </div>
              )}
            </div>
          </div>
        );
      },
    },
    {
      title: 'Class', key: 'class', width: 180,
      render: (_, r) => {
        const cls   = r.class_ ?? r.class ?? classes.find(c => c.id === r.class_id);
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
      title: 'Due Date', dataIndex: 'due_date', key: 'due', width: 130,
      render: v => {
        const overdue = isPast(v);
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
            <CalendarOutlined style={{ fontSize: 12, color: overdue ? '#FF6B6B' : 'var(--color-text-secondary)' }} />
            <span style={{ fontSize: 13, fontWeight: overdue ? 600 : 400, color: overdue ? '#FF6B6B' : 'var(--color-text-secondary)' }}>
              {fmt(v)}
            </span>
          </div>
        );
      },
    },
    {
      title: 'Submissions', key: 'subs', width: 120,
      render: (_, r) => (
        <button
          onClick={() => openSubmissions(r)}
          style={{
            display: 'inline-flex', alignItems: 'center', gap: 5,
            background: '#0B6CE018', border: '0.5px solid #0B6CE030',
            borderRadius: 8, padding: '4px 10px',
            cursor: 'pointer', fontSize: 12, fontWeight: 600, color: '#0B6CE0',
          }}
        >
          <EyeOutlined style={{ fontSize: 12 }} /> View
        </button>
      ),
    },
    {
      title: 'Actions', key: 'actions', width: 100, fixed: 'right',
      render: (_, r) => (
        <Space size={4}>
          {/* <Tooltip title="Edit">
            <Button size="small" icon={<EditOutlined />} onClick={() => openEdit(r)} />
          </Tooltip> */}
          <Popconfirm title="Delete this assignment?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDelete(r.id)}>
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
        title="Assignments"
        subtitle={`${assignments.length} total${overdueCount ? ` · ${overdueCount} overdue` : ''}${hasFilters ? ' (filtered)' : ''}`}
        // action={<Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>New Assignment</Button>}
      />

      {/* ── Summary chips ────────────────────────────────────────────────── */}
      <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
        {[
          { label: 'Active',  count: activeCount,  color: '#43C6AC', status: 'active'  },
          { label: 'Overdue', count: overdueCount, color: '#FF6B6B', status: 'overdue' },
        ].map(s => {
          const isActive = filters.status === s.status;
          return (
            <button
              key={s.status}
              onClick={() => setFilters(f => ({ ...f, status: isActive ? '' : s.status }))}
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

      {/* ── Filters ──────────────────────────────────────────────────────── */}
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
          allowClear showSearch
          optionFilterProp="label"
          style={{ width: 240 }}
          value={filters.class_id || undefined}
          onChange={v => setFilters(f => ({ ...f, class_id: v ?? '' }))}
          options={classes.map(c => ({ value: c.id, label: c.name }))}
        />

        {/* Status filter */}
        <Select
          placeholder="All statuses"
          allowClear
          style={{ width: 160 }}
          value={filters.status || undefined}
          onChange={v => setFilters(f => ({ ...f, status: v ?? '' }))}
          options={[
            { value: 'active',  label: 'Active' },
            { value: 'overdue', label: 'Overdue' },
          ]}
        />

        {hasFilters && (
          <button
            onClick={() => setFilters({ class_id: '', status: '' })}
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

      {/* ── Table ────────────────────────────────────────────────────────── */}
      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 14, overflow: 'hidden',
      }}>
        <Table
          dataSource={assignments.filter(a => {
            if (filters.status === 'overdue') return isPast(a.due_date);
            if (filters.status === 'active')  return !isPast(a.due_date);
            return true;
          })}
          columns={cols} rowKey="id" loading={loading}
          size="middle" scroll={{ x: 800 }}
          pagination={{ pageSize: 12, showSizeChanger: false }}
          locale={{ emptyText: <EmptyState text="No assignments yet" /> }}
          style={{ background: 'transparent' }}
        />
      </div>

      {/* ── Create / Edit drawer ─────────────────────────────────────────── */}
      <Drawer
        title={editing ? 'Edit Assignment' : 'New Assignment'}
        open={formOpen} onClose={() => { setFormOpen(false); setFileList([]); }}
        width={460} destroyOnClose
      >
        <Form form={form} layout="vertical" onFinish={handleSave} requiredMark={false}>
          <Form.Item name="title" label="Title" rules={[{ required: true }]}>
            <Input placeholder="Assignment title" size="large" />
          </Form.Item>
          <Form.Item name="class_id" label="Class" rules={[{ required: true }]}>
            <Select
              size="large" placeholder="Select class"
              showSearch optionFilterProp="label"
              options={classes.map(c => ({ value: c.id, label: c.name }))}
            />
          </Form.Item>
          <Form.Item name="due_date" label="Due date" rules={[{ required: true }]}>
            <DatePicker showTime style={{ width: '100%' }} size="large" />
          </Form.Item>
          <Form.Item name="description" label="Description">
            <Input.TextArea rows={3} placeholder="Assignment instructions…" />
          </Form.Item>

          {/* File upload */}
          <Form.Item label="Attachment (optional)">
            {fileList.length === 0 ? (
              <Upload
                beforeUpload={() => false}
                maxCount={1}
                showUploadList={false}
                accept=".pdf,.doc,.docx,.ppt,.pptx,.xls,.xlsx,.zip,.png,.jpg,.jpeg"
                onChange={({ fileList: fl }) => setFileList(fl)}
              >
                <div style={{
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  flexDirection: 'column', gap: 8,
                  padding: '20px 0',
                  border: '0.5px dashed var(--color-border-tertiary)',
                  borderRadius: 10, cursor: 'pointer',
                  background: 'var(--color-background-secondary)',
                  transition: 'border-color .15s',
                }}
                  onMouseEnter={e => e.currentTarget.style.borderColor = '#0B6CE060'}
                  onMouseLeave={e => e.currentTarget.style.borderColor = 'var(--color-border-tertiary)'}
                >
                  <div style={{ width: 40, height: 40, borderRadius: '50%', background: '#0B6CE012', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <UploadOutlined style={{ fontSize: 18, color: '#0B6CE0' }} />
                  </div>
                  <div style={{ fontSize: 13, fontWeight: 500, color: '#0B6CE0' }}>Click to upload file</div>
                  <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>
                    PDF, DOC, PPT, XLS, ZIP, Images
                  </div>
                </div>
              </Upload>
            ) : (
              // File preview
              <div style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '10px 14px',
                background: 'var(--color-background-primary)',
                border: '0.5px solid #0B6CE030',
                borderRadius: 10,
              }}>
                <div style={{ width: 36, height: 36, borderRadius: 9, background: '#0B6CE012', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                  <FileOutlined style={{ fontSize: 16, color: '#0B6CE0' }} />
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                    {fileList[0].name}
                  </div>
                  <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 1 }}>
                    {fileList[0].size ? `${(fileList[0].size / 1024).toFixed(1)} KB` : 'Ready to upload'}
                  </div>
                </div>
                <CloseCircleOutlined
                  style={{ fontSize: 16, color: '#FF6B6B', cursor: 'pointer', flexShrink: 0 }}
                  onClick={() => setFileList([])}
                />
              </div>
            )}

            {/* Existing file link when editing */}
            {editing?.file_url && fileList.length === 0 && (
              <div style={{ marginTop: 8, display: 'flex', alignItems: 'center', gap: 6 }}>
                <LinkOutlined style={{ fontSize: 12, color: '#0B6CE0' }} />
                <a href={editing.file_url} target="_blank" rel="noreferrer" style={{ fontSize: 12, color: '#0B6CE0' }}>
                  View current attachment
                </a>
                <span style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>— upload a new file to replace</span>
              </div>
            )}
          </Form.Item>

          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>
              {editing ? 'Save changes' : 'Create assignment'}
            </Button>
            <Button style={{ height: 40 }} onClick={() => { setFormOpen(false); setFileList([]); }}>Cancel</Button>
          </div>
        </Form>
      </Drawer>

      {/* ── Submissions drawer ────────────────────────────────────────────── */}
      <Drawer
        title={activeAsn ? `Submissions — ${activeAsn.title}` : 'Submissions'}
        open={subOpen} onClose={() => setSubOpen(false)} width={500}
      >
        {loadingSubs ? (
          <div style={{ textAlign: 'center', padding: 40, color: 'var(--color-text-secondary)' }}>Loading…</div>
        ) : subs.length === 0 ? (
          <div style={{ textAlign: 'center', padding: '48px 0' }}>
            <div style={{ width: 52, height: 52, borderRadius: '50%', background: '#0B6CE018', margin: '0 auto 14px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <TeamOutlined style={{ fontSize: 22, color: '#0B6CE0' }} />
            </div>
            <div style={{ fontWeight: 500, fontSize: 14, color: 'var(--color-text-primary)', marginBottom: 4 }}>No submissions yet</div>
            <div style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>Students haven't submitted this assignment</div>
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {subs.map(sub => {
              const u     = sub.member_user ?? sub.user ?? {};
              const color = avatarColor(sub.user_id);
              return (
                <div key={sub.id} style={{
                  background: 'var(--color-background-primary)',
                  border: '0.5px solid var(--color-border-tertiary)',
                  borderRadius: 12, overflow: 'hidden',
                }}>
                  <div style={{ height: 3, background: 'linear-gradient(90deg, #43C6AC, #0B9FD8)' }} />
                  <div style={{ padding: '12px 14px' }}>

                    {/* Student header */}
                    <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: sub.description || sub.file_url ? 10 : 0 }}>
                      <div style={{
                        width: 36, height: 36, borderRadius: 10, background: `${color}18`,
                        display: 'flex', alignItems: 'center', justifyContent: 'center',
                        fontWeight: 700, fontSize: 12, color, flexShrink: 0, overflow: 'hidden',
                      }}>
                        {u.image_link
                          ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                          : memberInitials(u)}
                      </div>
                      <div style={{ flex: 1, minWidth: 0 }}>
                        <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                          {memberName(u) !== '—' ? memberName(u) : (u.email ?? sub.user_id)}
                        </div>
                        <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>
                          Submitted {fmt(sub.submitted_at)}
                        </div>
                      </div>
                      <Popconfirm title="Delete this submission?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDeleteSub(activeAsn?.id, sub.id)}>
                        <Button size="small" danger icon={<DeleteOutlined />} />
                      </Popconfirm>
                    </div>

                    {/* Description */}
                    {sub.description && (
                      <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginBottom: 8, padding: '8px 10px', background: 'var(--color-background-secondary)', borderRadius: 8 }}>
                        {sub.description}
                      </div>
                    )}

                    {/* File link */}
                    {sub.file_url && (
                      <a href={sub.file_url} target="_blank" rel="noreferrer"
                        style={{ display: 'inline-flex', alignItems: 'center', gap: 5, color: '#0B6CE0', fontSize: 12, fontWeight: 500 }}>
                        <LinkOutlined /> View submitted file
                      </a>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </Drawer>
    </div>
  );
}