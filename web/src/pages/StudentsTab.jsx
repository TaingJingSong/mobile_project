import { useState } from 'react';
import {
  Button, Drawer, Input,
  Popconfirm, message, Dropdown,
} from 'antd';
import {
  PlusOutlined, TeamOutlined,
  UserDeleteOutlined, CloseCircleOutlined,
  SearchOutlined, SwapOutlined,
  CrownOutlined, UserOutlined,
  UserSwitchOutlined,
} from '@ant-design/icons';
import { EmptyState } from '../components/ui';
import { classesApi, usersApi } from '../api';
import { memberInitials, memberName, pill, sectionLabel, isAdminOrOwner, sectionBar, getUserRole } from './ClassDetailPage';

export default function StudentsTab({ classId, members, setMembers, currentUserId }) {
  const [search,     setSearch]     = useState('');
  const [results,    setResults]    = useState([]);
  const [selected,   setSelected]   = useState([]);
  const [searching,  setSearching]  = useState(false);
  const [adding,     setAdding]     = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [promoting,  setPromoting]  = useState({});

  const existingIds  = new Set(members.map(m => m.user_id || m.member_user?.id));
  const canManage    = isAdminOrOwner(members, currentUserId);
  const currentRole  = getUserRole(members, currentUserId);
  const isOwner      = currentRole === 'OWNER';

  const handleRoleChange = async (uid, newRole) => {
    setPromoting(p => ({ ...p, [uid]: true }));
    try {
      await classesApi.updateMemberRole(classId, uid, newRole);
      setMembers(prev =>
        prev.map(m =>
          (m.user_id || m.member_user?.id) === uid
            ? { ...m, role: newRole }
            : m
        )
      );
      message.success(`Role updated to ${newRole}`);
    } catch (e) {
      message.error(e?.response?.data?.message ?? e.message ?? 'Failed to update role');
    } finally {
      setPromoting(p => ({ ...p, [uid]: false }));
    }
  };

  const doSearch = async (q) => {
    setSearch(q);
    if (!q.trim()) { setResults([]); return; }
    setSearching(true);
    try {
      const res = await usersApi.list({ search: q });
      const list = Array.isArray(res) ? res : (res?.data ?? []);
      setResults(list.filter(u => !existingIds.has(u.id) && !selected.find(s => s.id === u.id)));
    } catch { setResults([]); }
    finally { setSearching(false); }
  };

  const selectUser   = (u) => { setSelected(prev => [...prev, u]); setResults(prev => prev.filter(r => r.id !== u.id)); };
  const removeSelected = (id) => setSelected(prev => prev.filter(u => u.id !== id));

  const handleAdd = async () => {
    if (!selected.length) return;
    setAdding(true);
    let successCount = 0;
    for (const u of selected) {
      try { await classesApi.addMember(classId, u.id); successCount++; } catch { }
    }
    const res = await classesApi.members(classId);
    setMembers(Array.isArray(res) ? res : (res?.data ?? []));
    message.success(`${successCount} member(s) added`);
    setSelected([]); setSearch(''); setResults([]);
    setDrawerOpen(false);
    setAdding(false);
  };

  const handleRemove = async (userId) => {
    try {
      await classesApi.removeMember(classId, userId);
      setMembers(prev => prev.filter(m => (m.user_id || m.member_user?.id) !== userId));
      message.success('Member removed');
    } catch (e) { message.error(e.message); }
  };

  const roleMenuFor = (m) => {
    const uid      = m.user_id || m.member_user?.id;
    const isMe     = uid === currentUserId;
    const mRole    = m.role;

    if (!isOwner || isMe || mRole === 'OWNER') return null;

    const options = mRole === 'MEMBER'
      ? [{ key: 'ADMIN',  label: 'Change to Admin',  icon: <UserSwitchOutlined  style={{ color: '#0B9FD8' }} /> }]
      : [{ key: 'MEMBER', label: 'Change to Member',  icon: <UserSwitchOutlined   style={{ color: '#3D5FA0' }} /> }];

    return {
      items: options.map(o => ({
        key:   o.key,
        label: (
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 13 }}>
            {o.icon} {o.label}
          </div>
        ),
        onClick: () => handleRoleChange(uid, o.key),
      })),
    };
  };

  // ── Group render ─────────────────────────────────────────────────────────
  const owners  = members.filter(m => m.role === 'OWNER');
  const admins  = members.filter(m => m.role === 'ADMIN');
  const regular = members.filter(m => m.role === 'MEMBER');

  const renderGroup = (label, list, color) => {
    if (!list.length) return null;
    return (
      <div style={{ marginBottom: 20 }}>
        <div style={sectionLabel}>
          <div style={{ ...sectionBar, background: color }} />
          <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>{label}</span>
          <span style={{ ...pill(color, `${color}18`), marginLeft: 2 }}>{list.length}</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          {list.map(m => {
            const u      = m.member_user ?? {};
            const uid    = m.user_id || u.id;
            const isMe   = uid === currentUserId;
            const menu   = roleMenuFor(m);
            const isProm = promoting[uid];

            return (
              <div key={uid} style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '10px 14px',
                background: isMe ? `${color}06` : 'var(--color-background-primary)',
                border: `0.5px solid ${isMe ? `${color}30` : 'var(--color-border-tertiary)'}`,
                borderRadius: 12,
                transition: 'background .15s',
              }}>
                {/* Avatar */}
                <div style={{
                  width: 40, height: 40, borderRadius: 11, flexShrink: 0,
                  background: `${color}18`,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontWeight: 700, fontSize: 14, color, overflow: 'hidden',
                }}>
                  {u.image_link
                    ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                    : memberInitials(u)}
                </div>

                {/* Info */}
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                    <span style={{ fontWeight: 500, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                      {memberName(u)}
                    </span>
                    {isMe && (
                      <span style={{ ...pill(color, `${color}12`), fontSize: 10, padding: '1px 7px', flexShrink: 0 }}>
                        You
                      </span>
                    )}
                  </div>
                  <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 1 }}>
                    {u.email}
                  </div>
                </div>

                {/* Role pill */}
                <span style={pill(color, `${color}18`)}>{label.replace(/s$/, '')}</span>

                {/* Role change dropdown — owner only, not for self, not for other owners */}
                {menu && (
                  <Dropdown menu={menu} trigger={['click']} placement="bottomRight">
                    <Button
                      size="small"
                      icon={<SwapOutlined />}
                      loading={isProm}
                      style={{ color: 'var(--color-text-secondary)', marginLeft: 2 }}
                    />
                  </Dropdown>
                )}

                {/* Remove button — admin/owner can remove members */}
                {canManage && m.role === 'MEMBER' && !isMe && (
                  <Popconfirm
                    title="Remove this member?"
                    okText="Remove"
                    okButtonProps={{ danger: true }}
                    onConfirm={() => handleRemove(uid)}
                  >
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
    <div style={{ padding: '20px 0' }}>
      {canManage && (
        <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: 16 }}>
          <Button type="primary" icon={<PlusOutlined />} onClick={() => setDrawerOpen(true)}>
            Add Members
          </Button>
        </div>
      )}

      {members.length === 0
        ? <EmptyState icon={<TeamOutlined />} text="No members yet" />
        : <>
            {renderGroup('Owners', owners, '#0B6CE0')}
            {renderGroup('Admins', admins, '#0B9FD8')}
            {renderGroup('Members', regular, '#3D5FA0')}
          </>
      }

      {/* Add members drawer */}
      <Drawer
        title="Add Members"
        open={drawerOpen}
        onClose={() => { setDrawerOpen(false); setSelected([]); setSearch(''); setResults([]); }}
        width={440}
        destroyOnClose
      >
        {selected.length > 0 && (
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 12 }}>
            {selected.map(u => (
              <div key={u.id} style={{
                display: 'inline-flex', alignItems: 'center', gap: 6,
                padding: '4px 8px 4px 6px',
                background: '#0B6CE018', borderRadius: 20,
                border: '0.5px solid #0B6CE040', fontSize: 12,
              }}>
                <div style={{ width: 20, height: 20, borderRadius: '50%', background: '#0B6CE030', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 10, fontWeight: 700, color: '#0B6CE0' }}>
                  {memberInitials(u)}
                </div>
                <span style={{ fontWeight: 500, color: '#0B6CE0' }}>{memberName(u)}</span>
                <CloseCircleOutlined style={{ fontSize: 12, color: '#0B6CE0', cursor: 'pointer' }} onClick={() => removeSelected(u.id)} />
              </div>
            ))}
          </div>
        )}

        <Input
          prefix={<SearchOutlined style={{ color: 'var(--color-text-secondary)' }} />}
          placeholder="Search by name or email…"
          value={search}
          onChange={e => doSearch(e.target.value)}
          size="large"
          allowClear
          style={{ marginBottom: 12 }}
        />

        {searching && <div style={{ textAlign: 'center', padding: 24, color: 'var(--color-text-secondary)' }}>Searching…</div>}
        {!searching && results.length === 0 && search && (
          <div style={{ textAlign: 'center', padding: 24, color: 'var(--color-text-secondary)', fontSize: 13 }}>No users found</div>
        )}
        {!searching && results.length === 0 && !search && (
          <div style={{ textAlign: 'center', padding: 24, color: 'var(--color-text-secondary)', fontSize: 13 }}>Type to search users</div>
        )}

        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginBottom: 24 }}>
          {results.map(u => (
            <div key={u.id} onClick={() => selectUser(u)} style={{
              display: 'flex', alignItems: 'center', gap: 12, padding: '10px 14px',
              background: 'var(--color-background-secondary)',
              border: '0.5px solid var(--color-border-tertiary)', borderRadius: 12, cursor: 'pointer',
              transition: 'border-color .15s',
            }}
              onMouseEnter={e => e.currentTarget.style.borderColor = '#0B6CE060'}
              onMouseLeave={e => e.currentTarget.style.borderColor = 'var(--color-border-tertiary)'}
            >
              <div style={{ width: 40, height: 40, borderRadius: 11, background: '#0B6CE018', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 14, color: '#0B6CE0', flexShrink: 0 }}>
                {u.image_link
                  ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover', borderRadius: 11 }} alt="" />
                  : memberInitials(u)}
              </div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontWeight: 500, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                  {memberName(u)}
                </div>
                <div style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>{u.email}</div>
              </div>
              <PlusOutlined style={{ fontSize: 14, color: '#0B6CE0' }} />
            </div>
          ))}
        </div>

        <div style={{ display: 'flex', gap: 8 }}>
          <Button type="primary" loading={adding} disabled={!selected.length} style={{ flex: 1, height: 40 }} onClick={handleAdd}>
            Add {selected.length > 0 ? `(${selected.length})` : ''} members
          </Button>
          <Button style={{ height: 40 }} onClick={() => setDrawerOpen(false)}>Cancel</Button>
        </div>
      </Drawer>
    </div>
  );
}