import { useState, useEffect, useCallback, useRef } from 'react';
import {
  Button, Drawer, Form, Input, Space,
  Popconfirm, Row, Col, DatePicker, message,
} from 'antd';
import {
  PlusOutlined, DeleteOutlined, TeamOutlined,
  CalendarOutlined,
  UploadOutlined, LinkOutlined, TrophyOutlined,
} from '@ant-design/icons';
import dayjs from 'dayjs';
import { EmptyState } from '../components/ui';
import { assignmentsApi } from '../api';
import { avatarColor, card, isAdminOrOwner, memberInitials, memberName, pill, sectionLabel, sectionBar, STATUS_OPTIONS, optionFor, isPast, fmt } from './ClassDetailPage';

const buildFileUrl = (url) => {
  if (!url) return null;
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  const base = import.meta.env.VITE_API_URL ?? process.env.EXPO_PUBLIC_API_URL ?? '';
  return url;
};

export default function AssignmentsTab({ classId, members, currentUserId, isSuperuser }) {
  const canManage  = isAdminOrOwner(members, currentUserId);
  const canCreate  = canManage && !isSuperuser;  
  const canSubmit  = !canManage && !isSuperuser; 

  const [assignments,  setAssignments]  = useState([]);
  const [loading,      setLoading]      = useState(true);
  const [saving,       setSaving]       = useState(false);
  const [formOpen,     setFormOpen]     = useState(false);
  const [subOpen,      setSubOpen]      = useState(false);
  const [activeAsn,    setActiveAsn]    = useState(null);
  const [subs,         setSubs]         = useState([]);
  const [submitOpen,   setSubmitOpen]   = useState(false);
  const [submitAsn,    setSubmitAsn]    = useState(null);
  const [submitting,   setSubmitting]   = useState(false);
  const [grading,      setGrading]      = useState({});
  const [description,  setDescription]  = useState('');
  const [fileUrl,      setFileUrl]      = useState('');
  const gradeRefs = useRef({});
  const [form] = Form.useForm();

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await assignmentsApi.list({ class_id: classId, limit: 100 });
      setAssignments(Array.isArray(res) ? res : (res?.data ?? []));
    } catch (e) { message.error(e.message); }
    finally { setLoading(false); }
  }, [classId]);

  useEffect(() => { load(); }, [load]);

  const openSubs = async (asn) => {
    setActiveAsn(asn); setSubOpen(true); setSubs([]);
    try {
      const res = await assignmentsApi.submissions(asn.id);
      setSubs(Array.isArray(res) ? res : (res?.data ?? []));
    } catch { setSubs([]); }
  };

  const openSubmit = (asn) => {
    setSubmitAsn(asn);
    setDescription('');
    setFileUrl('');
    setSubmitOpen(true);
  };

  // Check if current user already submitted
  const mySubmission = (asn) =>
    subs.find(s => (s.user_id === currentUserId || s.member_user?.id === currentUserId));

  const handleCreate = async (vals) => {
    setSaving(true);
    try {
      await assignmentsApi.create({
        ...vals,
        class_id: classId,
        due_date: vals.due_date?.toISOString(),
        description: vals.description || null,
        file_url: vals.file_url || null,
      });
      message.success('Assignment created');
      setFormOpen(false); form.resetFields(); load();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleDelete = async (id) => {
    try { await assignmentsApi.delete(id); message.success('Deleted'); load(); }
    catch (e) { message.error(e.message); }
  };

  // Member submits their work
  const handleSubmit = async () => {
    if (!submitAsn) return;
    setSubmitting(true);
    try {
      await assignmentsApi.createSubmission(submitAsn.id, {
        user_id:     currentUserId,
        description: description || null,
        file_url:    fileUrl     || null,
      });
      message.success('Assignment submitted');
      setSubmitOpen(false);
      // Refresh submissions if panel is open for same assignment
      if (activeAsn?.id === submitAsn.id) openSubs(submitAsn);
    } catch (e) {
      const detail = e?.response?.data?.message ?? e?.message ?? 'Failed to submit';
      message.error(detail);
    } finally { setSubmitting(false); }
  };

  const handleGrade = async (asn, subId) => {
    const grade = gradeRefs.current[subId]?.value?.trim();
    if (!grade) return;
    setGrading(g => ({ ...g, [subId]: true }));
    try {
      await assignmentsApi.updateSubmission(asn.id, subId, { grade });
      message.success('Grade saved');
      setSubs(prev => prev.map(s => s.id === subId ? { ...s, grade } : s));
    } catch (e) { message.error(e.message); }
    finally { setGrading(g => ({ ...g, [subId]: false })); }
  };

  const handleDeleteSub = async (asn, subId) => {
    try {
      await assignmentsApi.deleteSubmission(asn.id, subId);
      message.success('Submission deleted');
      setSubs(prev => prev.filter(s => s.id !== subId));
    } catch (e) { message.error(e.message); }
  };

  const isPast = d => d && dayjs(d).isBefore(dayjs());

  return (
    <div style={{ padding: '20px 0' }}>

      {canCreate && (
        <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: 16 }}>
          <Button type="primary" icon={<PlusOutlined />} onClick={() => { form.resetFields(); setFormOpen(true); }}>
            New Assignment
          </Button>
        </div>
      )}

      {/* {canManage && (
        <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: 16 }}>
          <Button type="primary" icon={<PlusOutlined />} onClick={() => { form.resetFields(); setFormOpen(true); }}>
            New Assignment
          </Button>
        </div>
      )} */}

            {loading
        ? <div style={{ textAlign: 'center', padding: 32, color: 'var(--color-text-secondary)' }}>Loading…</div>
        : assignments.length === 0
          ? <EmptyState text="No assignments yet" />
          : <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {assignments.map(asn => {
                const dueColor = isPast(asn.due_date) ? '#FF6B6B' : '#43C6AC';
                const initials = asn.title?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';

                return (
                  <div key={asn.id} style={{ ...card, padding: 0, overflow: 'hidden' }}>
                    <div style={{ height: 3, background: dueColor }} />
                    <div style={{ padding: '14px 16px' }}>

                      {/* Header */}
                      <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
                        <div style={{ width: 42, height: 42, borderRadius: 11, background: `${dueColor}18`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 14, color: dueColor, flexShrink: 0 }}>
                          {initials}
                        </div>
                        <div style={{ flex: 1, minWidth: 0 }}>
                          <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 8 }}>
                            <span style={{ fontWeight: 600, fontSize: 14, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                              {asn.title}
                            </span>
                            <span style={{ ...pill(dueColor, `${dueColor}18`), flexShrink: 0, fontSize: 11 }}>
                              {isPast(asn.due_date) ? 'Overdue' : 'Active'}
                            </span>
                          </div>
                          {asn.description && (
                            <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 3, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                              {asn.description}
                            </div>
                          )}
                        </div>
                      </div>

                      {/* Footer */}
                      <div style={{ marginTop: 12, paddingTop: 10, borderTop: '0.5px solid var(--color-border-tertiary)', display: 'flex', alignItems: 'center', gap: 10, flexWrap: 'wrap' }}>
                        <span style={{ fontSize: 12, color: 'var(--color-text-secondary)', display: 'flex', alignItems: 'center', gap: 4 }}>
                          <CalendarOutlined style={{ fontSize: 12 }} />
                          {fmt(asn.due_date)}
                        </span>
                        {asn.file_url && (
                          <a
                            href={buildFileUrl(asn.file_url)}
                            target="_blank" rel="noreferrer"
                            onClick={e => e.stopPropagation()}
                            style={{
                              display: 'inline-flex', alignItems: 'center', gap: 4,
                              fontSize: 12, color: '#0B6CE0', fontWeight: 500,
                              padding: '2px 8px', borderRadius: 6,
                              background: '#0B6CE010', border: '0.5px solid #0B6CE030',
                              textDecoration: 'none',
                            }}
                          >
                            <LinkOutlined style={{ fontSize: 11 }} /> Attachment
                          </a>
                        )}
                        <div style={{ flex: 1 }} />

                        {/* Admin/owner/superuser — view submissions + delete (no create) */}
                        {(canManage || isSuperuser) && (
                          <Space size={4}>
                            <Button size="small" icon={<TeamOutlined />} onClick={() => openSubs(asn)}>
                              Submissions
                            </Button>
                            {/* Delete only for canManage (not readonly superuser) */}
                            {canManage && (
                              <Popconfirm title="Delete?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDelete(asn.id)}>
                                <Button size="small" danger icon={<DeleteOutlined />} />
                              </Popconfirm>
                            )}
                          </Space>
                        )}

                        {/* Submit — regular members only, not superuser */}
                        {canSubmit && (
                          <button
                            onClick={() => openSubmit(asn)}
                            disabled={isPast(asn.due_date)}
                            style={{
                              ...pill(
                                isPast(asn.due_date) ? 'var(--color-text-secondary)' : '#0B6CE0',
                                isPast(asn.due_date) ? 'var(--color-background-secondary)' : '#0B6CE018'
                              ),
                              cursor: isPast(asn.due_date) ? 'not-allowed' : 'pointer',
                              border: `0.5px solid ${isPast(asn.due_date) ? 'var(--color-border-tertiary)' : '#0B6CE040'}`,
                              fontSize: 12,
                              opacity: isPast(asn.due_date) ? 0.6 : 1,
                            }}
                          >
                            <UploadOutlined style={{ fontSize: 12 }} />
                            {isPast(asn.due_date) ? 'Closed' : 'Submit'}
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
      }

      {/* ── New assignment drawer (admin/owner) ───────────────────────── */}
      <Drawer title="New Assignment" open={formOpen} onClose={() => setFormOpen(false)} width={460} destroyOnClose>
        <Form form={form} layout="vertical" onFinish={handleCreate} requiredMark={false}>
          <Form.Item name="title" label="Title" rules={[{ required: true }]}>
            <Input placeholder="e.g. Chapter 3 Essay" size="large" />
          </Form.Item>
          <Form.Item name="description" label="Description">
            <Input.TextArea rows={3} placeholder="Instructions…" />
          </Form.Item>
          <Row gutter={12}>
            <Col span={12}>
              <Form.Item name="due_date" label="Due Date" rules={[{ required: true }]}>
                <DatePicker showTime size="large" style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="file_url" label="File URL (optional)">
                <Input placeholder="https://…" size="large" />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <Button type="primary" htmlType="submit" loading={saving} style={{ flex: 1, height: 40 }}>Create</Button>
            <Button style={{ height: 40 }} onClick={() => setFormOpen(false)}>Cancel</Button>
          </div>
        </Form>
      </Drawer>

      {/* ── Submissions drawer (admin/owner) ──────────────────────────── */}
      <Drawer
        title={activeAsn ? `${activeAsn.title} — Submissions` : 'Submissions'}
        open={subOpen} onClose={() => setSubOpen(false)} width={500}
      >
        {subs.length === 0
            ? <EmptyState text="No submissions yet" />
            : <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                {subs.map(s => {
                    const m = members.find(x => (x.user_id || x.member_user?.id) === s.user_id);
                    const u = m?.member_user ?? {};
                    return (
                    <div key={s.id} style={{ ...card, padding: 0, overflow: 'hidden' }}>
                        <div style={{ height: 3, background: 'linear-gradient(90deg, #43C6AC, #0B9FD8)' }} />
                        <div style={{ padding: '12px 14px' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                            <div style={{ width: 32, height: 32, borderRadius: 9, background: '#0B6CE018', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 12, color: '#0B6CE0', flexShrink: 0 }}>
                            {u.image_link
                                ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover', borderRadius: 9 }} alt="" />
                                : memberInitials(u)}
                            </div>
                            <div style={{ flex: 1, minWidth: 0 }}>
                            <div style={{ fontWeight: 500, fontSize: 13, color: 'var(--color-text-primary)' }}>
                                {memberName(u) !== '—' ? memberName(u) : s.user_id}
                            </div>
                            <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>{fmt(s.submitted_at)}</div>
                            </div>
                            <Popconfirm title="Delete this submission?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => handleDeleteSub(activeAsn, s.id)}>
                            <Button size="small" danger icon={<DeleteOutlined />} />
                            </Popconfirm>
                        </div>
                        {s.description && (
                            <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 8, padding: '8px 10px', background: 'var(--color-background-secondary)', borderRadius: 8 }}>
                            {s.description}
                            </div>
                        )}
                        {s.file_link && (
                            <a href={s.file_link} target="_blank" rel="noreferrer"
                            style={{ display: 'inline-flex', alignItems: 'center', gap: 5, color: '#0B6CE0', fontSize: 12, fontWeight: 500, marginTop: 8 }}>
                            <LinkOutlined /> View submitted file
                            </a>
                        )}
                        </div>
                    </div>
                    );
                })}
                </div>
            }
      </Drawer>

      {/* ── Submit assignment drawer (member) ─────────────────────────── */}
      <Drawer
        title={submitAsn ? `Submit — ${submitAsn.title}` : 'Submit Assignment'}
        open={submitOpen} onClose={() => setSubmitOpen(false)} width={440} destroyOnClose
      >
        {submitAsn && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>

            {/* Assignment info */}
            <div style={{ ...card, marginBottom: 0, background: 'var(--color-background-secondary)' }}>
              <div style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)', marginBottom: 4 }}>
                {submitAsn.title}
              </div>
              {submitAsn.description && (
                <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginBottom: 6 }}>
                  {submitAsn.description}
                </div>
              )}
              <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-text-secondary)' }}>
                <CalendarOutlined style={{ fontSize: 12 }} />
                Due {fmt(submitAsn.due_date)}
              </div>
              {submitAsn.file_link && (
                <a
                    href={buildFileUrl(submitAsn.file_link)}
                    target="_blank"
                    rel="noreferrer"
                    style={{
                    display: 'inline-flex', alignItems: 'center', gap: 4,
                    color: '#0B6CE0', fontSize: 12, marginTop: 6,
                    textDecoration: 'none',
                    }}
                >
                    <LinkOutlined /> View attachment
                </a>
                )}
            </div>

            {/* Description */}
            <div>
              <div style={{ fontSize: 12, fontWeight: 500, color: 'var(--color-text-secondary)', marginBottom: 6, textTransform: 'uppercase', letterSpacing: '0.04em' }}>
                Your answer
              </div>
              <Input.TextArea
                rows={4}
                placeholder="Write your answer or notes here…"
                value={description}
                onChange={e => setDescription(e.target.value)}
                style={{ borderRadius: 10 }}
              />
            </div>

            {/* File URL */}
            <div>
              <div style={{ fontSize: 12, fontWeight: 500, color: 'var(--color-text-secondary)', marginBottom: 6, textTransform: 'uppercase', letterSpacing: '0.04em' }}>
                File URL (optional)
              </div>
              <Input
                placeholder="https://drive.google.com/…"
                prefix={<LinkOutlined style={{ color: 'var(--color-text-secondary)' }} />}
                value={fileUrl}
                onChange={e => setFileUrl(e.target.value)}
                size="large"
                style={{ borderRadius: 10 }}
              />
              <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 5 }}>
                Accepted: Google Drive, Dropbox, OneDrive, or any public link
              </div>
            </div>

            {/* Submit button */}
            <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
              <Button type="primary" loading={submitting} style={{ flex: 1, height: 40 }} onClick={handleSubmit}>
                Submit Assignment
              </Button>
              <Button style={{ height: 40 }} onClick={() => setSubmitOpen(false)}>Cancel</Button>
            </div>
          </div>
        )}
      </Drawer>
    </div>
  );
}