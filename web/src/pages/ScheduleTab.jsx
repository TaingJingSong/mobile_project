import {
  CalendarOutlined,
  ClockCircleOutlined,
  EnvironmentOutlined,
} from '@ant-design/icons';
import { pill, sectionLabel, sectionBar } from './ClassDetailPage';

const DAY_NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const dayName   = dow => DAY_NAMES[dow] ?? '—';

const DAY_COLORS = [
  '#0B6CE0', // Mon
  '#0B9FD8', // Tue
  '#3D5FA0', // Wed
  '#43C6AC', // Thu
  '#FFA94D', // Fri
  '#FF6B6B', // Sat
  '#9B59B6', // Sun
];
const dayColor = dow => DAY_COLORS[dow] ?? '#0B6CE0';

export default function SchedulesTab({ schedules }) {

  if (schedules.length === 0) {
    return (
      <div style={{ padding: '20px 0' }}>
        <div style={{ textAlign: 'center', padding: '56px 20px' }}>
          <div style={{
            width: 64, height: 64, borderRadius: '50%',
            background: '#43C6AC18', margin: '0 auto 16px',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <CalendarOutlined style={{ fontSize: 28, color: '#43C6AC' }} />
          </div>
          <div style={{ fontWeight: 600, fontSize: 14, color: 'var(--color-text-primary)', marginBottom: 4 }}>
            No schedules configured
          </div>
          <div style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>
            Schedules will appear here once they are added to this class
          </div>
        </div>
      </div>
    );
  }

  // Sort by day_of_week
  const sorted = [...schedules].sort((a, b) => a.day_of_week - b.day_of_week);

  return (
    <div style={{ padding: '20px 0', display: 'flex', flexDirection: 'column', gap: 12 }}>

      {/* Section header */}
      <div style={{ ...sectionLabel, marginBottom: 4 }}>
        <div style={{ ...sectionBar }} />
        <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)' }}>
          Weekly Schedule
        </span>
        <span style={{ ...pill('#43C6AC', '#43C6AC18'), marginLeft: 2 }}>
          {schedules.length} session{schedules.length !== 1 ? 's' : ''}
        </span>
      </div>

      {/* Schedule cards */}
      {sorted.map(s => {
        const color = dayColor(s.day_of_week - 1);
        const day   = dayName(s.day_of_week - 1);

        return (
          <div key={s.id} style={{
            display: 'flex', alignItems: 'center', gap: 14,
            padding: '12px 16px',
            background: 'var(--color-background-primary)',
            border: '0.5px solid var(--color-border-tertiary)',
            borderRadius: 12,
          }}>
            {/* Day badge */}
            <div style={{
              width: 48, height: 48, borderRadius: 12, flexShrink: 0,
              background: `${color}12`,
              display: 'flex', flexDirection: 'column',
              alignItems: 'center', justifyContent: 'center',
            }}>
              <div style={{ fontSize: 13, fontWeight: 700, color, lineHeight: 1 }}>
                {day.slice(0, 3).toUpperCase()}
              </div>
            </div>

            {/* Time + room */}
            <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
                <ClockCircleOutlined style={{ fontSize: 12, color, flexShrink: 0 }} />
                <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)' }}>
                  {s.start_time ?? '—'}{s.end_time ? ` – ${s.end_time}` : ''}
                </span>
                {s.start_time && s.end_time && (
                  <span style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>
                    ({calcDuration(s.start_time, s.end_time)})
                  </span>
                )}
              </div>
              {s.room && (
                <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
                  <EnvironmentOutlined style={{ fontSize: 12, color: 'var(--color-text-secondary)', flexShrink: 0 }} />
                  <span style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>
                    Room <span style={{ fontWeight: 500, color: 'var(--color-text-primary)' }}>{s.room}</span>
                  </span>
                </div>
              )}
            </div>

            {/* Day pill */}
            <span style={{ ...pill(color, `${color}12`), fontSize: 11, flexShrink: 0 }}>
              {day}
            </span>
          </div>
        );
      })}
    </div>
  );
}

// ── Duration helper ────────────────────────────────────────────────────────
function calcDuration(start, end) {
  try {
    const [sh, sm] = start.split(':').map(Number);
    const [eh, em] = end.split(':').map(Number);
    const mins = (eh * 60 + em) - (sh * 60 + sm);
    if (mins <= 0) return null;
    const h = Math.floor(mins / 60);
    const m = mins % 60;
    return h > 0 ? `${h}h ${m > 0 ? `${m}m` : ''}`.trim() : `${m}m`;
  } catch { return null; }
}