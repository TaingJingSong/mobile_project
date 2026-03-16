// App.jsx
import React from 'react';
import { ConfigProvider, Spin, message } from 'antd';
import { useAuthStore } from './stores/authStore';
import { injectGlobalStyles } from './theme/globalStyles';
import { antdTheme } from './theme/tokens';
import { AppLayout } from './components/layout/AppLayout';
import { LoginPage } from './pages/LoginPage';
import { DashboardPage } from './pages/DashboardPage';
import { UsersPage } from './pages/UsersPage';
import { ClassesPage } from './pages/ClassesPage';
import { ClassDetailPage } from './pages/ClassDetailPage';
import { AttendancePage } from './pages/AttendancePage';
import { AssignmentsPage } from './pages/AssignmentsPage';
import { ProfilePage } from './pages/ProfilePage';
import {
  BrowserRouter as Router, Routes, Route,
  useNavigate, Navigate,
} from 'react-router-dom';
import { ROUTES } from './constant/appPath';

message.config({ top: 10, duration: 2, maxCount: 3 });

// ── Role-gated route ───────────────────────────────────────────────────────
function SuperuserRoute({ children }) {
  const { is_superuser } = useAuthStore();
  return is_superuser ? children : <Navigate to={ROUTES.CLASSES} replace />;
}

// ── Main app content ───────────────────────────────────────────────────────
function AppContent() {
  const { token, init, user, is_superuser, loading } = useAuthStore();
  const location  = useNavigate();
  const navigate  = useNavigate();

  React.useEffect(() => { injectGlobalStyles(); }, []);
  React.useEffect(() => { init(); }, []);

  if (!token) return <LoginPage onLogin={() => navigate(is_superuser ? ROUTES.DASHBOARD : ROUTES.CLASSES)} />;
  if (loading) return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100vh' }}>
      <Spin size="large" />
    </div>
  );

  return (
    <AppLayout>
      <Routes>
        {/* Superuser-only */}
        <Route path={ROUTES.DASHBOARD}   element={<SuperuserRoute><DashboardPage /></SuperuserRoute>} />
        <Route path={ROUTES.USERS}       element={<SuperuserRoute><UsersPage /></SuperuserRoute>} />
        <Route path={ROUTES.ATTENDANCE}  element={<SuperuserRoute><AttendancePage /></SuperuserRoute>} />

        {/* All authenticated users */}
        <Route path={ROUTES.CLASSES}      element={<ClassesPage currentUserId={user?.id} />} />
        <Route
          path={ROUTES.CLASS_DETAIL}
          element={<ClassDetailWrapper currentUserId={user?.id} />}
        />
        <Route path={ROUTES.PROFILE} element={<ProfilePage />} />
        <Route path={ROUTES.ASSIGNMENTS}  element={<AssignmentsPage currentUserId={user?.id} isSuperuser={is_superuser} />} />

        {/* Default redirect by role */}
        <Route path="*" element={<Navigate to={is_superuser ? ROUTES.DASHBOARD : ROUTES.CLASSES} replace />} />
      </Routes>
    </AppLayout>
  );
}

function ClassDetailWrapper({ currentUserId }) {
  const navigate  = useNavigate();
  const { classId } = useParams();

  return (
    <ClassDetailPage
      classId={classId}
      currentUserId={currentUserId}
      onBack={() => navigate(ROUTES.CLASSES)}
    />
  );
}

export default function App() {
  return (
    <ConfigProvider theme={antdTheme}>
      <Router>
        <AppContent />
      </Router>
    </ConfigProvider>
  );
}