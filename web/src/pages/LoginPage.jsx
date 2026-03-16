// src/pages/LoginPage.jsx
import React from 'react';
import { Form, Input, Button } from 'antd';
import { useAuthStore } from '../stores/authStore';
import { LockOutlined, UserOutlined } from '@ant-design/icons';
import Logo from '../assets/images/Brand Logo.png';
import SvgIcon from '../components/common/CustomIcon';

export function LoginPage({ onLogin }) {
  const { login, loading, error } = useAuthStore();
  const [form] = Form.useForm();

  const handleLogin = async (vals) => {
    const ok = await login(vals.username, vals.password);
    if (ok) onLogin();
  };

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      background: 'var(--color-background-tertiary)',
    }}>

      {/* Left branding */}
      <div style={{
        width: 460,
        flexShrink: 0,
        background: 'linear-gradient(135deg, #0B6CE0 0%, #0B9FD8 100%)',
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'space-between',
        padding: '48px 44px',
        position: 'relative',
        overflow: 'hidden',
      }}>
        {/* Decorative circles */}
        <div style={{ position: 'absolute', width: 300, height: 300, borderRadius: '50%', background: 'rgba(255,255,255,0.06)', top: -80, right: -80, pointerEvents: 'none' }} />
        <div style={{ position: 'absolute', width: 200, height: 200, borderRadius: '50%', background: 'rgba(255,255,255,0.05)', bottom: 60, left: -60, pointerEvents: 'none' }} />

        {/* Logo + name */}
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 56 }}>
            <div style={{
              width: 40, height: 40, borderRadius: 12,
              background: 'rgba(255,255,255,0.2)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 20,
            }}>
              <img src={Logo} alt="Logo" style={{ width: 20, height: 20 }} />
            </div>
            <span style={{ fontSize: 18, fontWeight: 700, color: '#fff', letterSpacing: '-0.02em' }}>
              Edu Management
            </span>
          </div>

          {/* Headline */}
          <div style={{ fontSize: 32, fontWeight: 700, color: '#fff', lineHeight: 1.25, marginBottom: 16, letterSpacing: '-0.02em' }}>
            Manage your class,<br />effortlessly.
          </div>
          <p style={{ color: 'rgba(255,255,255,0.75)', fontSize: 14, lineHeight: 1.75, marginBottom: 40 }}>
            One dashboard for attendance, assignments, classes, and students — built for users and administrators.
          </p>

          {/* Feature pills */}
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            {['Attendance', 'Classes', 'Assignments', 'Students'].map(f => (
              <span key={f} style={{
                background: 'rgba(255,255,255,0.15)',
                color: '#fff', padding: '5px 14px',
                borderRadius: 20, fontSize: 12, fontWeight: 600,
                border: '0.5px solid rgba(255,255,255,0.25)',
              }}>
                {f}
              </span>
            ))}
          </div>
        </div>

        {/* Bottom quote */}
        <div style={{ borderTop: '0.5px solid rgba(255,255,255,0.2)', paddingTop: 24 }}>
          <p style={{ color: 'rgba(255,255,255,0.6)', fontSize: 12, margin: 0, fontStyle: 'italic' }}>
            "Education is the most powerful weapon which you can use to change the world."
          </p>
          <p style={{ color: 'rgba(255,255,255,0.4)', fontSize: 11, marginTop: 6 }}>— Nelson Mandela</p>
        </div>
      </div>

      {/* Right form panel */}
      <div style={{
        flex: 1,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '32px 24px',
      }}>
        <div style={{ width: '100%', maxWidth: 400 }}>

          {/* Header */}
          <div style={{ marginBottom: 36 }}>
            <div style={{ fontSize: 26, fontWeight: 700, color: 'var(--color-text-primary)', letterSpacing: '-0.02em', marginBottom: 6 }}>
              Welcome back
            </div>
            <div style={{ fontSize: 14, color: 'var(--color-text-secondary)' }}>
              Sign in to your account
            </div>
          </div>

          {/* Form */}
          <Form 
            form={form} 
            layout="vertical" 
            onFinish={handleLogin} 
            requiredMark={false}
            onValuesChange={() => {
              if (error) useAuthStore.getState().clearError();
            }}
          >

            <Form.Item
              name="username"
              label={<span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>Username</span>}
              rules={[{ required: true, message: 'Enter your username' }]}
            >
              <Input
                size="large"
                placeholder="Enter your username"
                prefix={<UserOutlined style={{ color: 'var(--color-text-secondary)', marginRight: 4 }} />}
                autoFocus
                style={{ borderRadius: 10 }}
              />
            </Form.Item>

            <Form.Item
              name="password"
              label={<span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>Password</span>}
              rules={[{ required: true, message: 'Enter your password' }]}
              style={{ marginBottom: error ? 12 : 24 }}
            >
              <Input.Password
                size="large"
                placeholder="Enter your password"
                prefix={<LockOutlined style={{ color: 'var(--color-text-secondary)', marginRight: 4 }} />}
                style={{ borderRadius: 10 }}
              />
            </Form.Item>

            {/* Error banner */}
            {error && (
              <div style={{
                display: 'flex', alignItems: 'center', gap: 8,
                background: '#FF6B6B10',
                border: '0.5px solid #FF6B6B40',
                borderRadius: 10, padding: '10px 14px',
                fontSize: 13, color: '#FF6B6B',
                marginBottom: 20,
              }}>
                <span style={{ fontSize: 15 }}>⚠️</span>
                {error}
              </div>
            )}

            <Form.Item style={{ marginBottom: 0 }}>
              <Button
                type="primary"
                htmlType="submit"
                size="large"
                block
                style={{
                  height: 46,
                  fontWeight: 600,
                  fontSize: 14,
                  borderRadius: 10,
                  background: 'linear-gradient(135deg, #0B6CE0, #0B9FD8)',
                  border: 'none',
                }}
              >
                Sign In
              </Button>
            </Form.Item>
          </Form>

          {/* Footer */}
          <div style={{
            marginTop: 32, paddingTop: 24,
            borderTop: '0.5px solid var(--color-border-tertiary)',
            textAlign: 'center',
            fontSize: 12, color: 'var(--color-text-secondary)',
          }}>
            Edu Management © 2026
          </div>
        </div>
      </div>
    </div>
  );
}