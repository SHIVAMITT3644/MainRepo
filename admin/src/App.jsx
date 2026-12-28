import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';

import { AuthProvider } from './context/auth_context';
import ProtectedRoute from './routes/protected_route';
import LoginPage from './pages/auth/login_page';
import DashboardPage from './pages/dashboard/dashboard_page';
import SocietyPage from './pages/society/society_page';
import FlatsPage from './pages/flats/flats_page';
import UsersPage from './pages/users/users_page';
import GatePassesPage from './pages/gate-passes/gate_passes_page';
import AnnouncementsPage from './pages/announcements/announcements_page';
import ServicesPage from './pages/services/services_page';
import VehiclesPage from './pages/vehicles/vehicles_page';
import FamilyMembersPage from './pages/family-members/family_members_page';
import DomesticStaffPage from './pages/domestic-staff/domestic_staff_page';
import SupportTicketsPage from './pages/support-tickets/support_tickets_page';

function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />

          <Route element={<ProtectedRoute />}>
            <Route path="/dashboard" element={<DashboardPage />} />
            <Route path="/society" element={<SocietyPage />} />
            <Route path="/flats" element={<FlatsPage />} />
            <Route path="/users" element={<UsersPage />} />
            <Route path="/gate-passes" element={<GatePassesPage />} />
            <Route path="/announcements" element={<AnnouncementsPage />} />
            <Route path="/services" element={<ServicesPage />} />
            <Route path="/vehicles" element={<VehiclesPage />} />
            <Route path="/family-members" element={<FamilyMembersPage />} />
            <Route path="/domestic-staff" element={<DomesticStaffPage />} />
            <Route path="/support-tickets" element={<SupportTicketsPage />} />
          </Route>

          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}

export default App;
