import {
  Button, Space,
  Popconfirm, Tooltip
} from 'antd';
import {
  EditOutlined, DeleteOutlined, TeamOutlined
} from '@ant-design/icons';

export default function ClassCard({ cls, onView, onEdit, onDelete, currentUserId }) {
  const initials = cls.name?.trim().split(' ').slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';
  const accentColor = avatarColor(cls.id);

  return (
    <div style={{
      ...card,
      padding: 0,
      overflow: 'hidden',
      cursor: 'pointer',
      transition: 'border-color .15s',
    }}
      onMouseEnter={e => e.currentTarget.style.borderColor = '#0B6CE060'}
      onMouseLeave={e => e.currentTarget.style.borderColor = 'var(--color-border-tertiary)'}
    >
      {/* Accent top bar */}
      <div style={{ height: 3, background: `linear-gradient(90deg, ${accentColor}, ${accentColor}40)` }} />

      <div style={{ padding: '14px 16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
          {/* Initials avatar */}
          <div style={{
            width: 46, height: 46, borderRadius: 12, flexShrink: 0,
            background: `${accentColor}18`,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontWeight: 700, fontSize: 16, color: accentColor,
          }}>
            {initials}
          </div>

          {/* Name + meta */}
          <div style={{ flex: 1, minWidth: 0 }} onClick={() => onView(cls)}>
            <div style={{ fontWeight: 600, fontSize: 14, color: 'var(--color-text-primary)', marginBottom: 4, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {cls.name}
            </div>
            <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
              {cls.year && (
                <span style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>
                  {cls.year}{cls.semester ? ` · ${cls.semester}` : ''}
                </span>
              )}
            </div>
          </div>

          {/* Actions */}
          <Space size={4} onClick={e => e.stopPropagation()}>
            <Tooltip title="Edit">
              <Button size="small" icon={<EditOutlined />} onClick={() => onEdit(cls)} />
            </Tooltip>
            <Popconfirm title="Delete this class?" okText="Delete" okButtonProps={{ danger: true }} onConfirm={() => onDelete(cls.id)}>
              <Button size="small" danger icon={<DeleteOutlined />} />
            </Popconfirm>
          </Space>
        </div>

        {/* Footer */}
        <div
          style={{ marginTop: 12, paddingTop: 10, borderTop: '0.5px solid var(--color-border-tertiary)', display: 'flex', alignItems: 'center', cursor: 'pointer' }}
          onClick={() => onView(cls)}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: 4, flex: 1 }}>
            <TeamOutlined style={{ fontSize: 12, color: 'var(--color-text-secondary)' }} />
            <span style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>
              {cls.member_count ?? 0} members
            </span>
          </div>
          <span style={{ fontSize: 11, color: '#0B6CE0', fontWeight: 600 }}>View details →</span>
        </div>
      </div>
    </div>
  );
}