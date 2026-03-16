import {
  CalendarOutlined,
  CheckCircleOutlined,
} from '@ant-design/icons';
import { useState, useEffect, useCallback } from 'react';
import {
  Button, 
  DatePicker, 
  message,
  Tooltip,
} from 'antd';
import { EmptyState } from '../components/ui';
import dayjs from 'dayjs';
import { avatarColor, card, isAdminOrOwner, memberInitials, memberName, pill, sectionLabel, sectionBar, STATUS_OPTIONS, optionFor } from './ClassDetailPage';
import { attendanceApi } from '../api';

export default function AttendanceTab({ classId, members, schedules = [], currentUserId }) {
  const canManage      = isAdminOrOwner(members, currentUserId);
  const regularMembers = members.filter(m => m.role === 'MEMBER');

  const [mode,       setMode]       = useState(canManage ? 'take' : 'history');
  const [date,       setDate]       = useState(dayjs());
  const [statuses,   setStatuses]   = useState({});
  const [submitting, setSubmitting] = useState(false);

  const [myRecords,  setMyRecords]  = useState([]);
  const [loadingMy,  setLoadingMy]  = useState(false);
  const [allRecords, setAllRecords] = useState([]);
  const [loadingAll, setLoadingAll] = useState(false);

  const matchedSchedule = schedules.find(s => {
    const dowFromDate = date.day() === 0 ? 7 : date.day();
    if (s.day_of_week !== dowFromDate) return false;

    const now     = dayjs();
    const isToday = date.isSame(now, 'day');
    if (!isToday) return true;

    const [sh, sm] = (s.start_time ?? '00:00').split(':').map(Number);
    const [eh, em] = (s.end_time   ?? '23:59').split(':').map(Number);
    const start    = now.hour(sh).minute(sm).second(0);
    const end      = now.hour(eh).minute(em).second(0);

    return now.isAfter(start) && now.isBefore(end);
  }) ?? null;

  const canTakeAttendance = canManage && matchedSchedule !== null;

  useEffect(() => {
    const init = {};
    regularMembers.forEach(m => {
      const uid = m.user_id || m.member_user?.id;
      init[uid] = statuses[uid] ?? 'PRESENT';
    });
    setStatuses(init);
  }, [members]);

  const loadMyHistory = useCallback(async () => {
    setLoadingMy(true);
    try {
      const res = await attendanceApi.list({ class_id: classId, user_id: currentUserId, limit: 300 });
      setMyRecords(Array.isArray(res) ? res : (res?.data ?? []));
    } catch (e) { message.error(e.message); }
    finally { setLoadingMy(false); }
  }, [classId, currentUserId]);

  const loadAllHistory = useCallback(async () => {
    setLoadingAll(true);
    try {
      const res = await attendanceApi.list({ class_id: classId, limit: 500 });
      setAllRecords(Array.isArray(res) ? res : (res?.data ?? []));
    } catch (e) { message.error(e.message); }
    finally { setLoadingAll(false); }
  }, [classId]);

  useEffect(() => {
    if (mode === 'history') {
      canManage ? loadAllHistory() : loadMyHistory();
    }
  }, [mode]);

  const handleSubmit = async () => {
    if (!matchedSchedule) return;

    const unmarked = regularMembers.filter(m => !statuses[m.user_id || m.member_user?.id]);
    if (unmarked.length) {
      message.warning(`${unmarked.length} student(s) not marked yet`);
      return;
    }

    setSubmitting(true);
    try {
      const payload = regularMembers.map(m => {
        const uid = m.user_id || m.member_user?.id;
        return {
          class_id:    classId,
          user_id:     uid,
          schedule_id: matchedSchedule.id,
          status:      statuses[uid] ?? 'PRESENT',
          date:        date.toISOString(),
          remark:      null,
        };
      });

      await attendanceApi.bulkCreate(payload, date.format('YYYY-MM-DD'));
      message.success(`Attendance saved for ${regularMembers.length} students`);
    } catch (e) {
      const detail = e?.response?.data?.message ?? e?.message ?? 'Failed to submit attendance';
      message.error(detail);
    } finally {
      setSubmitting(false);
    }
  };

  const counts = STATUS_OPTIONS.reduce((acc, o) => {
    acc[o.value] = regularMembers.filter(m => statuses[m.user_id || m.member_user?.id] === o.value).length;
    return acc;
  }, {});

  const tabs = [
    ...(canManage ? [{ key: 'take',    label: 'Take Attendance' }] : []),
    ...(canManage ? [{ key: 'history', label: 'History'         }] : [{ key: 'history', label: 'My Attendance' }]),
  ];

  return (
    <div style={{ padding: '20px 0' }}>

      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 20 }}>
        <div style={{ display: 'flex', background: 'var(--color-background-secondary)', borderRadius: 8, padding: 3, gap: 2 }}>
          {tabs.map(tab => (
            <button key={tab.key} onClick={() => setMode(tab.key)} style={{
              padding: '6px 14px', borderRadius: 6, border: 'none', cursor: 'pointer',
              fontSize: 13, fontWeight: 500, transition: 'all .15s',
              background: mode === tab.key ? 'var(--color-background-primary)' : 'transparent',
              color:      mode === tab.key ? 'var(--color-text-primary)'       : 'var(--color-text-secondary)',
              boxShadow:  mode === tab.key ? '0 1px 3px rgba(0,0,0,.08)'       : 'none',
            }}>
              {tab.label}
            </button>
          ))}
        </div>
        {mode === 'take' && (
          <DatePicker value={date} onChange={d => d && setDate(d)} size="middle" allowClear={false} style={{ width: 150 }} />
        )}
      </div>

      {/* ── TAKE ATTENDANCE ──────────────────────────────────────────────── */}
      {mode === 'take' && canManage && (
        <>
          {/* No schedule match — blocked state */}
          {!matchedSchedule ? (
            <div style={{
              textAlign: 'center', padding: '40px 20px',
              background: '#FFA94D08',
              border: '0.5px solid #FFA94D30',
              borderRadius: 14,
            }}>
              <div style={{
                width: 56, height: 56, borderRadius: '50%',
                background: '#FFA94D15', margin: '0 auto 14px',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                <CalendarOutlined style={{ fontSize: 26, color: '#FFA94D' }} />
              </div>
              <div style={{ fontWeight: 600, fontSize: 14, color: 'var(--color-text-primary)', marginBottom: 6 }}>
                No class scheduled on {date.format('dddd, DD MMM YYYY')}
              </div>
              <div style={{ fontSize: 13, color: 'var(--color-text-secondary)', marginBottom: 16 }}>
                This class only runs on:&nbsp;
                <span style={{ fontWeight: 600, color: 'var(--color-text-primary)' }}>
                  {schedules.length === 0
                    ? 'no days configured'
                    : schedules.map(s => {
                        const dayjsDay = s.day_of_week === 7 ? 0 : s.day_of_week;
                        return dayjs().day(dayjsDay).format('dddd');
                      }).join(', ')
                  }
                </span>
              </div>
              <div style={{ display: 'flex', gap: 8, justifyContent: 'center', flexWrap: 'wrap' }}>
                {schedules.map(s => {
                  const dayjsDay = s.day_of_week === 7 ? 0 : s.day_of_week;
                  const diff     = (dayjsDay - date.day() + 7) % 7 || 7;
                  const nextDate = date.add(diff, 'day');
                  return (
                    <button
                      key={s.id}
                      onClick={() => setDate(nextDate)}
                      style={{
                        ...pill('#0B6CE0', '#0B6CE018'),
                        cursor: 'pointer',
                        border: '0.5px solid #0B6CE040',
                        fontSize: 12,
                      }}
                    >
                      Jump to next {nextDate.format('ddd DD MMM')} →
                    </button>
                  );
                })}
              </div>
            </div>
          ) : (
            <>
              {/* Matched schedule info strip */}
              <div style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '10px 14px', marginBottom: 16,
                background: '#0B6CE008',
                border: '0.5px solid #0B6CE025',
                borderRadius: 10,
              }}>
                <div style={{ width: 32, height: 32, borderRadius: 9, background: '#0B6CE018', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                  <CalendarOutlined style={{ fontSize: 15, color: '#0B6CE0' }} />
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-text-primary)' }}>
                    {date.format('dddd, DD MMM YYYY')}
                  </div>
                  <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 1 }}>
                    Schedule matched · {matchedSchedule.start_time ?? ''}{matchedSchedule.end_time ? ` – ${matchedSchedule.end_time}` : ''}{matchedSchedule.room ? ` · Room ${matchedSchedule.room}` : ''}
                  </div>
                </div>
                <span style={{ ...pill('#0B6CE0', '#0B6CE018'), fontSize: 11 }}>
                  ID {matchedSchedule.id}
                </span>
              </div>

              {regularMembers.length === 0 ? (
                <EmptyState text="No members to take attendance for" />
              ) : (
                <>
                  {/* Summary bar */}
                  <div style={{ ...card, display: 'flex', padding: '12px 16px', marginBottom: 16 }}>
                    {STATUS_OPTIONS.map(o => (
                      <div key={o.value} style={{ flex: 1, textAlign: 'center' }}>
                        <div style={{ fontSize: 20, fontWeight: 700, color: o.color, lineHeight: 1.2 }}>{counts[o.value]}</div>
                        <div style={{ fontSize: 10, fontWeight: 500, color: o.color, marginTop: 2 }}>{o.label}</div>
                      </div>
                    ))}
                  </div>

                  {/* Mark all + student count */}
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
                    <div style={{ ...sectionLabel, marginBottom: 0 }}>
                      <div style={sectionBar} />
                      <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>
                        {regularMembers.length} Students
                      </span>
                    </div>
                    <button
                      onClick={() => {
                        const s = {};
                        regularMembers.forEach(m => { s[m.user_id || m.member_user?.id] = 'PRESENT'; });
                        setStatuses(s);
                      }}
                      style={{ ...pill('#43C6AC', '#43C6AC18'), cursor: 'pointer', border: '0.5px solid #43C6AC40', fontSize: 12 }}
                    >
                      <CheckCircleOutlined style={{ fontSize: 12 }} /> Mark all present
                    </button>
                  </div>

                  {/* Roster */}
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginBottom: 20 }}>
                    {regularMembers.map(m => {
                      const uid = m.user_id || m.member_user?.id;
                      const u   = m.member_user ?? {};
                      const sel = statuses[uid] ?? 'PRESENT';
                      const opt = optionFor(sel);

                      return (
                        <div key={uid} style={{
                          display: 'flex', alignItems: 'center', gap: 0,
                          borderRadius: 12, overflow: 'hidden',
                          background: `${opt.color}08`,
                          border: `0.5px solid ${opt.color}40`,
                          transition: 'background .15s, border-color .15s',
                        }}>
                          <div style={{ width: 4, alignSelf: 'stretch', background: opt.color, flexShrink: 0 }} />
                          <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '10px 12px', flex: 1 }}>
                            <div style={{ width: 38, height: 38, borderRadius: 10, flexShrink: 0, background: `${opt.color}20`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 13, color: opt.color, overflow: 'hidden' }}>
                              {u.image_link ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" /> : memberInitials(u)}
                            </div>
                            <div style={{ flex: 1, minWidth: 0 }}>
                              <div style={{ fontWeight: 500, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                                {memberName(u)}
                              </div>
                              <div style={{ fontSize: 11, color: opt.color, display: 'flex', alignItems: 'center', gap: 3, marginTop: 2 }}>
                                {opt.icon} <span style={{ fontWeight: 500 }}>{opt.label}</span>
                              </div>
                            </div>
                            <div style={{ display: 'flex', gap: 4, flexShrink: 0 }}>
                              {STATUS_OPTIONS.map(o => (
                                <Tooltip key={o.value} title={o.label}>
                                  <button onClick={() => setStatuses(prev => ({ ...prev, [uid]: o.value }))} style={{
                                    width: 30, height: 30, borderRadius: 8, border: '1.5px solid',
                                    cursor: 'pointer', fontSize: 13,
                                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                                    transition: 'all .12s',
                                    borderColor: sel === o.value ? o.color : 'var(--color-border-tertiary)',
                                    background:  sel === o.value ? o.color : 'var(--color-background-primary)',
                                    color:       sel === o.value ? '#fff'  : 'var(--color-text-secondary)',
                                  }}>
                                    {o.icon}
                                  </button>
                                </Tooltip>
                              ))}
                            </div>
                          </div>
                        </div>
                      );
                    })}
                  </div>

                  <Button type="primary" size="large" block loading={submitting} onClick={handleSubmit}
                    style={{ height: 44, fontWeight: 600, borderRadius: 10 }}>
                    Submit Attendance — {date.format('DD MMM YYYY')}
                  </Button>
                </>
              )}
            </>
          )}
        </>
      )}

      {/* ══════════════════════════════════════════════════════════════════
          HISTORY — Admin view: per-member summary cards
      ══════════════════════════════════════════════════════════════════ */}
      {mode === 'history' && canManage && (
        loadingAll
          ? <div style={{ textAlign: 'center', padding: 32, color: 'var(--color-text-secondary)' }}>Loading…</div>
          : regularMembers.length === 0
            ? <EmptyState text="No members yet" />
            : <>
                <div style={{ ...sectionLabel, marginBottom: 16 }}>
                  <div style={sectionBar} />
                  <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>Attendance by Member</span>
                  <span style={{ ...pill('#0B6CE0', '#0B6CE018'), marginLeft: 2 }}>{regularMembers.length}</span>
                </div>

                <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                  {regularMembers.map(m => {
                    const uid  = m.user_id || m.member_user?.id;
                    const u    = m.member_user ?? {};
                    const recs = allRecords.filter(r => r.user_id === uid);
                    const total      = recs.length;
                    const present    = recs.filter(r => r.status === 'PRESENT').length;
                    const absent     = recs.filter(r => r.status === 'ABSENT').length;
                    const late       = recs.filter(r => r.status === 'LATE').length;
                    const permission = recs.filter(r => r.status === 'PERMISSION').length;
                    const rate       = total > 0 ? Math.round(present / total * 100) : null;
                    const color      = avatarColor(uid);

                    return (
                      <div key={uid} style={{
                        background: 'var(--color-background-primary)',
                        border: '0.5px solid var(--color-border-tertiary)',
                        borderRadius: 14, overflow: 'hidden',
                      }}>
                        {/* Header row */}
                        <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '12px 14px' }}>
                          {/* Avatar */}
                          <div style={{
                            width: 42, height: 42, borderRadius: 11, flexShrink: 0,
                            background: `${color}18`,
                            display: 'flex', alignItems: 'center', justifyContent: 'center',
                            fontWeight: 700, fontSize: 14, color, overflow: 'hidden',
                          }}>
                            {u.image_link
                              ? <img src={u.image_link} style={{ width: '100%', height: '100%', objectFit: 'cover' }} alt="" />
                              : memberInitials(u)}
                          </div>

                          {/* Name + sessions */}
                          <div style={{ flex: 1, minWidth: 0 }}>
                            <div style={{ fontWeight: 600, fontSize: 13.5, color: 'var(--color-text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                              {memberName(u)}
                            </div>
                            <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 2 }}>
                              {total} session{total !== 1 ? 's' : ''}
                            </div>
                          </div>

                          {/* Rate badge */}
                          <span style={rate === null
                            ? pill('var(--color-text-secondary)', 'var(--color-background-secondary)')
                            : pill('#43C6AC', '#43C6AC18')
                          }>
                            {rate === null ? 'No data' : `${rate}%`}
                          </span>
                        </div>

                        {/* Stat chips */}
                        {total > 0 && (
                          <>
                            <div style={{ height: '0.5px', background: 'var(--color-border-tertiary)' }} />
                            <div style={{ display: 'flex', gap: 8, padding: '10px 14px' }}>
                              {[
                                { label: 'Present',    count: present,    color: '#43C6AC' },
                                { label: 'Absent',     count: absent,     color: '#FF6B6B' },
                                { label: 'Late',       count: late,       color: '#FFA94D' },
                                { label: 'Permission', count: permission, color: '#0B9FD8' },
                              ].map(s => (
                                <div key={s.label} style={{
                                  flex: 1, padding: '6px 0', textAlign: 'center',
                                  background: `${s.color}08`,
                                  borderRadius: 8,
                                }}>
                                  <div style={{ fontSize: 16, fontWeight: 700, color: s.color, lineHeight: 1.2 }}>{s.count}</div>
                                  <div style={{ fontSize: 10, fontWeight: 500, color: s.color, marginTop: 2 }}>{s.label}</div>
                                </div>
                              ))}
                            </div>
                          </>
                        )}
                      </div>
                    );
                  })}
                </div>
              </>
      )}

      {/* ══════════════════════════════════════════════════════════════════
          HISTORY — Member view: own rate card + record list
      ══════════════════════════════════════════════════════════════════ */}
      {mode === 'history' && !canManage && (
  loadingMy
    ? <div style={{ textAlign: 'center', padding: 32, color: 'var(--color-text-secondary)' }}>Loading…</div>
    : myRecords.length === 0
      ? (
          <div style={{ textAlign: 'center', padding: '48px 0' }}>
            <div style={{ width: 64, height: 64, borderRadius: '50%', background: '#0B6CE018', margin: '0 auto 16px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <CalendarOutlined style={{ fontSize: 28, color: '#0B6CE0' }} />
            </div>
            <div style={{ fontWeight: 500, fontSize: 14, color: 'var(--color-text-primary)', marginBottom: 4 }}>No attendance records yet</div>
            <div style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>Your records will appear here after class sessions</div>
          </div>
        )
      : (() => {
          const present    = myRecords.filter(r => r.status === 'PRESENT').length;
          const absent     = myRecords.filter(r => r.status === 'ABSENT').length;
          const late       = myRecords.filter(r => r.status === 'LATE').length;
          const permission = myRecords.filter(r => r.status === 'PERMISSION').length;
          const total      = myRecords.length;

          return (
            <>
              {/* Summary chips */}
              <div style={{ display: 'flex', gap: 8, marginBottom: 20 }}>
                {[
                  { label: 'Present',    count: present,    color: '#43C6AC' },
                  { label: 'Absent',     count: absent,     color: '#FF6B6B' },
                  { label: 'Late',       count: late,       color: '#FFA94D' },
                  { label: 'Permission', count: permission, color: '#0B9FD8' },
                ].map(s => (
                  <div key={s.label} style={{
                    flex: 1, padding: '10px 0', textAlign: 'center',
                    background: 'var(--color-background-primary)',
                    border: `0.5px solid ${s.color}40`,
                    borderRadius: 12,
                  }}>
                    <div style={{ fontSize: 20, fontWeight: 700, color: s.color, lineHeight: 1.2 }}>{s.count}</div>
                    <div style={{ fontSize: 10, fontWeight: 500, color: s.color, marginTop: 3 }}>{s.label}</div>
                  </div>
                ))}
              </div>

              {/* History label */}
              <div style={{ ...sectionLabel, marginBottom: 12 }}>
                <div style={sectionBar} />
                <span style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>History</span>
                <span style={{ ...pill('#0B6CE0', '#0B6CE018'), marginLeft: 2 }}>{total}</span>
              </div>

              {/* Record tiles */}
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                {myRecords.map(r => {
                  const o = optionFor(r.status);
                  const d = r.date ? dayjs(r.date) : null;
                  return (
                    <div key={r.id} style={{
                      display: 'flex', alignItems: 'center', gap: 12,
                      padding: '12px 14px',
                      background: 'var(--color-background-primary)',
                      border: `0.5px solid ${o.color}30`,
                      borderRadius: 12,
                    }}>
                      {/* Date badge */}
                      <div style={{
                        padding: '6px 10px', background: `${o.color}12`,
                        borderRadius: 10, textAlign: 'center', flexShrink: 0,
                      }}>
                        <div style={{ fontSize: 18, fontWeight: 700, color: o.color, lineHeight: 1 }}>
                          {d?.format('DD') ?? '—'}
                        </div>
                        <div style={{ fontSize: 10, fontWeight: 600, color: o.color }}>
                          {d?.format('MMM').toUpperCase() ?? ''}
                        </div>
                      </div>

                      {/* Day + remark */}
                      <div style={{ flex: 1, minWidth: 0 }}>
                        <div style={{ fontSize: 13, fontWeight: 500, color: 'var(--color-text-primary)' }}>
                          {d?.format('dddd') ?? '—'}
                        </div>
                        {r.remark && (
                          <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 2, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                            {r.remark}
                          </div>
                        )}
                      </div>

                      {/* Status pill */}
                      <span style={pill(o.color, o.bg)}>
                        <span style={{ fontSize: 12 }}>{o.icon}</span> {o.label}
                      </span>
                    </div>
                  );
                })}
              </div>
            </>
          );
        })()
)}
    </div>
  );
}