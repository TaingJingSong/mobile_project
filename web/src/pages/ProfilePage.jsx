import React, { useState, useEffect } from 'react';
import { Form, Input, Select, Button, message, DatePicker } from 'antd';
import { useAuthStore } from '../stores/authStore';
import { usersApi, fileApi } from '../api';
import UploadImage from '../components/common/UploadImage';
import dayjs from 'dayjs';

const avatarColor = id => {
  const palette = ['#0B6CE0', '#0B9FD8', '#3D5FA0', '#43C6AC', '#FFA94D', '#FF6B6B'];
  return palette[(id?.charCodeAt?.(id.length - 1) ?? 0) % palette.length];
};

const memberName = u =>
  [u?.first_name, u?.last_name].filter(Boolean).join(' ') || u?.username || '—';

const memberInitials = u =>
  ((u?.first_name?.[0] ?? '') + (u?.last_name?.[0] ?? '')).toUpperCase() ||
  u?.username?.[0]?.toUpperCase() || '?';

const pill = (color, bg) => ({
  display: 'inline-flex', alignItems: 'center', gap: 4,
  padding: '3px 10px', borderRadius: 20, fontSize: 11, fontWeight: 600,
  background: bg, color, border: `0.5px solid ${color}40`,
});

function SectionHeader({ title, color = '#0B6CE0' }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 16 }}>
      <div style={{ width: 3, height: 14, borderRadius: 2, background: color, flexShrink: 0 }} />
      <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)' }}>{title}</span>
    </div>
  );
}

export function ProfilePage() {
  const { user, setUser, init } = useAuthStore();
  const [form]         = Form.useForm();
  const [saving,       setSaving]       = useState(false);
  const [images,       setImages]       = useState([]);
  const [changingPw,   setChangingPw]   = useState(false);
  const [pwForm]       = Form.useForm();
  const [checkingPw,   setCheckingPw]   = useState(true);
  const [hasPassword,  setHasPassword]  = useState(true);
  const [isGoogle,     setIsGoogle]     = useState(false);

  useEffect(() => {
    if (!user) return;
    form.setFieldsValue({
      first_name:   user.first_name,
      last_name:    user.last_name,
      username:     user.username,
      email:        user.email,
      gender:       user.gender,
      date_of_birth: user.date_of_birth ? dayjs(user.date_of_birth) : null,
      phone:        user.phone,
    });
    setImages(user.image_link ? [{ uid: '1', name: user.image_link, status: 'done', url: user.image_link }] : []);
  }, [user]);

  useEffect(() => {
    const check = async () => {
      try {
        const res = await usersApi.checkGoogleSignin(); 
        setIsGoogle(res?.data?.is_google_signin ?? false);
        setHasPassword(res?.data?.is_set_password ?? true);
      } catch { }
      finally { setCheckingPw(false); }
    };
    check();
  }, []);

  const handleSave = async (vals) => {
    setSaving(true);
    try {
      const updated = await usersApi.update(user.id, {
        first_name:    vals.first_name,
        last_name:     vals.last_name,
        username:      vals.username,
        email:         vals.email,
        gender:        vals.gender,
        date_of_birth: vals.date_of_birth?.toISOString().split('T')[0] ?? null,
        phone:         vals.phone,
      });

      if (images.length > 0 && images[0].originFileObj) {
        await fileApi.upload(images[0].originFileObj, 'users');
      }

      if (setUser && updated?.data) setUser(updated.data);
      message.success('Profile updated');
      init();
    } catch (e) { message.error(e.message); }
    finally { setSaving(false); }
  };

  const handleChangePassword = async (vals) => {
    setChangingPw(true);
    try {
      await usersApi.updatePassword(user.id, {
        old_password: hasPassword ? vals.old_password : undefined,
        new_password: vals.new_password,
      });
      message.success('Password updated');
      pwForm.resetFields();
    } catch (e) {
      message.error(e?.response?.data?.message ?? e.message ?? 'Failed to update password');
    } finally { setChangingPw(false); }
  };

  if (!user) return null;

  const accent = avatarColor(user.id ?? user.username ?? '');

  return (
    <div style={{ maxWidth: 720, margin: '0 auto', display: 'flex', flexDirection: 'column', gap: 20 }}>

      {/* ── Profile header card ────────────────────────────────────────── */}
      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 16, overflow: 'hidden',
      }}>
        <div style={{ height: 4, background: `linear-gradient(90deg, #0B6CE0, #0B9FD8)` }} />
        <div style={{ padding: '20px 24px', display: 'flex', alignItems: 'center', gap: 20 }}>
          {/* Avatar */}
          <div style={{ position: 'relative', flexShrink: 0 }}>
            <div style={{
              width: 72, height: 72, borderRadius: '50%',
              background: `${accent}18`, overflow: 'hidden',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontWeight: 700, fontSize: 24, color: accent,
              border: `2px solid ${accent}30`,
            }}>
              {user.image_link
                ? <img src={user.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                : memberInitials(user)}
            </div>
          </div>

          {/* Info */}
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: 18, fontWeight: 700, color: 'var(--color-text-primary)', marginBottom: 4 }}>
              {memberName(user)}
            </div>
            <div style={{ fontSize: 13, color: 'var(--color-text-secondary)', marginBottom: 8 }}>
              @{user.username} {user.email && `· ${user.email}`}
            </div>
            <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
              <span style={pill(accent, `${accent}12`)}>
                {(user.roles?.[0]?.name) ?? (user.is_superuser ? 'Superuser' : 'User')}
              </span>
              <span style={user.is_active ? pill('#43C6AC', '#43C6AC12') : pill('var(--color-text-secondary)', 'var(--color-background-secondary)')}>
                {user.is_active ? 'Active' : 'Inactive'}
              </span>
              {isGoogle && <span style={pill('#0B9FD8', '#0B9FD812')}>Google account</span>}
            </div>
          </div>
        </div>
      </div>

      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 16, padding: '24px',
      }}>
        <SectionHeader title="Personal Information" />

        <Form form={form} layout="vertical" onFinish={handleSave} requiredMark={false}>
          {/* Avatar upload */}
          <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 20 }}>
            <UploadImage value={images} onChange={setImages} max={1} />
          </div>

          {/* Name */}
          <div style={{ display: 'flex', gap: 12 }}>
            <Form.Item name="first_name" label="First Name" rules={[{ required: true }]} style={{ flex: 1 }}>
              <Input placeholder="First name" size="large" />
            </Form.Item>
            <Form.Item name="last_name" label="Last Name" rules={[{ required: true }]} style={{ flex: 1 }}>
              <Input placeholder="Last name" size="large" />
            </Form.Item>
          </div>

          {/* Username + email */}
          <div style={{ display: 'flex', gap: 12 }}>
            <Form.Item
              name="username" label="Username"
              rules={[{ required: true }, { pattern: /^[a-zA-Z0-9_]+$/, message: 'Only letters, numbers, _ allowed' }]}
              style={{ flex: 1 }}
            >
              <Input placeholder="username" size="large" />
            </Form.Item>
            <Form.Item name="email" label="Email" rules={[{ type: 'email' }]} style={{ flex: 1 }}>
              <Input placeholder="email@example.com" size="large" />
            </Form.Item>
          </div>

          {/* Phone + gender + DOB */}
          <div style={{ display: 'flex', gap: 12 }}>
            <Form.Item name="phone" label="Phone" style={{ flex: 1 }}>
              <Input placeholder="+1 234 567 890" size="large" />
            </Form.Item>
            <Form.Item name="gender" label="Gender" style={{ flex: 1 }}>
              <Select size="large" placeholder="Select gender"
                options={[{ value: 'Male', label: 'Male' }, { value: 'Female', label: 'Female' }]}
              />
            </Form.Item>
            <Form.Item name="date_of_birth" label="Date of Birth" style={{ flex: 1 }}>
              <DatePicker style={{ width: '100%' }} size="large" />
            </Form.Item>
          </div>

          <Button type="primary" htmlType="submit" loading={saving} style={{ height: 40, paddingInline: 32 }}>
            Save changes
          </Button>
        </Form>
      </div>

      <div style={{
        background: 'var(--color-background-primary)',
        border: '0.5px solid var(--color-border-tertiary)',
        borderRadius: 16, padding: '24px',
      }}>
        <SectionHeader title={hasPassword ? 'Change Password' : 'Set Password'} color="#FFA94D" />

        {isGoogle && !hasPassword && (
          <div style={{
            padding: '10px 14px', borderRadius: 10, marginBottom: 16,
            background: '#43C6AC08', border: '0.5px solid #43C6AC25',
            display: 'flex', alignItems: 'center', gap: 8,
            fontSize: 12, color: 'var(--color-text-secondary)',
          }}>
            <span style={{ fontSize: 14 }}>ℹ️</span>
            You signed in with Google and have no password yet. Set one below to enable username login.
          </div>
        )}

        <Form form={pwForm} layout="vertical" onFinish={handleChangePassword} requiredMark={false}>
          {hasPassword && (
            <Form.Item name="old_password" label="Current Password" rules={[{ required: true, message: 'Enter your current password' }]}>
              <Input.Password placeholder="Current password" size="large" />
            </Form.Item>
          )}
          <div style={{ display: 'flex', gap: 12 }}>
            <Form.Item
              name="new_password" label="New Password"
              rules={[{ required: true }, { min: 6, message: 'Min. 6 characters' }]}
              style={{ flex: 1 }}
            >
              <Input.Password placeholder="New password" size="large" />
            </Form.Item>
            <Form.Item
              name="confirm_password" label="Confirm Password"
              dependencies={['new_password']}
              rules={[
                { required: true },
                ({ getFieldValue }) => ({
                  validator(_, value) {
                    if (!value || getFieldValue('new_password') === value) return Promise.resolve();
                    return Promise.reject('Passwords do not match');
                  },
                }),
              ]}
              style={{ flex: 1 }}
            >
              <Input.Password placeholder="Confirm password" size="large" />
            </Form.Item>
          </div>
          <Button type="primary" htmlType="submit" loading={changingPw} style={{ height: 40, paddingInline: 32, background: '#FFA94D', borderColor: '#FFA94D' }}>
            {hasPassword ? 'Update password' : 'Set password'}
          </Button>
        </Form>
      </div>
    </div>
  );
}