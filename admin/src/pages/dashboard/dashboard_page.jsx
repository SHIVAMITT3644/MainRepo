import { useCallback, useEffect, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import {
  Activity,
  Building2,
  CarFront,
  ChevronRight,
  DoorOpen,
  LayoutDashboard,
  LogOut,
  Megaphone,
  Menu,
  ShieldCheck,
  Users,
  UserRound,
  Wrench,
  X,
  RefreshCw,
  Home,
  MapPin,
  CalendarDays,
  ArrowUpRight,
  MessageSquare,
} from 'lucide-react';
import { useAuth } from '../../context/auth_context';
import dashboardApiService from '../../services/api/dashboard_api_service';

const navigationItems = [
  { label: 'Dashboard', icon: LayoutDashboard, path: '/dashboard' },
  { label: 'Society Management', icon: Building2, path: '/society' },
  { label: 'Flat Management', icon: Home, path: '/flats' },
  { label: 'User Management', icon: Users, path: '/users' },
  { label: 'Gate Pass Management', icon: DoorOpen, path: '/gate-passes' },
  { label: 'Announcements', icon: Megaphone, path: '/announcements' },
  { label: 'Services', icon: Wrench, path: '/services' },
  { label: 'Vehicles', icon: CarFront, path: '/vehicles' },
  { label: 'Family Members', icon: UserRound, path: '/family-members' },
  { label: 'Domestic Staff', icon: ShieldCheck, path: '/domestic-staff' },
  { label: 'Support Tickets', icon: MessageSquare, path: '/support-tickets' },
];

function Sidebar({ open, onClose, onLogout }) {
  const navigate = useNavigate();
  const location = useLocation();
  return (
    <>
      {open && (
        <button
          type="button"
          aria-label="Close navigation"
          onClick={onClose}
          className="fixed inset-0 z-30 bg-slate-950/40 lg:hidden"
        />
      )}

      <aside
        className={`fixed inset-y-0 left-0 z-40 flex w-[270px] flex-col border-r border-slate-200 bg-white transition-transform duration-300 lg:translate-x-0 ${
          open ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="flex h-[82px] items-center gap-3 border-b border-slate-100 px-6">
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-pink-500 to-orange-400 text-white shadow-lg shadow-pink-200">
            <Building2 size={23} />
          </div>
          <div>
            <h1 className="text-xl font-extrabold tracking-tight text-slate-900">
              Mera Ghar
            </h1>
            <p className="text-[10px] font-semibold uppercase tracking-[2px] text-slate-400">
              Admin Panel
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="ml-auto rounded-lg p-2 text-slate-400 hover:bg-slate-100 lg:hidden"
          >
            <X size={19} />
          </button>
        </div>

        <div className="px-5 pb-2 pt-7">
          <p className="px-3 text-[10px] font-bold uppercase tracking-[1.8px] text-slate-400">
            Main Menu
          </p>
        </div>

        <nav className="flex-1 space-y-1 overflow-y-auto px-4 pb-5">
          {navigationItems.map((item) => {
            const Icon = item.icon;

            const active = item.path === location.pathname;

            return (
              <button
                key={item.label}
                type="button"
                disabled={!item.path}
                onClick={() => {
                  if (item.path) {
                    navigate(item.path);
                    onClose();
                  }
                }}
                title={item.path ? item.label : 'Module will be implemented next'}
                className={`flex w-full items-center gap-3 rounded-xl px-4 py-3 text-left text-[13px] font-semibold transition ${
                  active
                    ? 'bg-gradient-to-r from-pink-500 to-orange-400 text-white shadow-md shadow-pink-200'
                    : item.path
                      ? 'text-slate-600 hover:bg-pink-50 hover:text-pink-600'
                      : 'cursor-not-allowed text-slate-500 opacity-75'
                }`}
              >
                <Icon size={18} />
                <span className="flex-1">{item.label}</span>
                {active && <ChevronRight size={16} />}
              </button>
            );
          })}
        </nav>

        <div className="border-t border-slate-100 p-4">
          <button
            type="button"
            onClick={onLogout}
            className="flex w-full items-center gap-3 rounded-xl px-4 py-3 text-sm font-semibold text-rose-500 transition hover:bg-rose-50"
          >
            <LogOut size={18} />
            Sign Out
          </button>
          <p className="px-4 pt-2 text-[10px] text-slate-400">
            Mera Ghar Admin Portal
          </p>
        </div>
      </aside>
    </>
  );
}

function SummaryCard({ title, value, subtitle, icon: Icon, iconClass }) {
  return (
    <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm transition hover:-translate-y-1 hover:shadow-md">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-sm font-medium text-slate-500">{title}</p>
          <h3 className="mt-3 text-3xl font-bold tracking-tight text-slate-900">
            {value}
          </h3>
          <p className="mt-2 text-xs text-slate-400">{subtitle}</p>
        </div>
        <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${iconClass}`}>
          <Icon size={22} />
        </div>
      </div>
    </div>
  );
}

function DashboardPage() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const [dashboard, setDashboard] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [sidebarOpen, setSidebarOpen] = useState(false);

  const loadDashboard = useCallback(async () => {
    if (!user?.societyId) {
      setError('Society information is missing from the admin account.');
      setLoading(false);
      return;
    }

    setLoading(true);
    setError('');

    try {
      const data = await dashboardApiService.getDashboardData(user.societyId);
      setDashboard(data);
    } catch (err) {
      setError(err.message || 'Unable to load dashboard information.');
    } finally {
      setLoading(false);
    }
  }, [user?.societyId]);

  useEffect(() => {
    loadDashboard();
  }, [loadDashboard]);

  const handleLogout = () => {
    logout();
  };

  const occupancy = dashboard?.totalFlats
    ? Math.round((dashboard.occupiedFlats / dashboard.totalFlats) * 100)
    : 0;

  const latestAnnouncement = dashboard?.activeAnnouncements?.[0];

  return (
    <div className="min-h-screen bg-[#f7f8fc]">
      <Sidebar
        open={sidebarOpen}
        onClose={() => setSidebarOpen(false)}
        onLogout={handleLogout}
      />

      <main className="min-h-screen lg:pl-[270px]">
        <header className="sticky top-0 z-20 flex h-[76px] items-center justify-between border-b border-slate-200 bg-white/95 px-4 backdrop-blur sm:px-7">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => setSidebarOpen(true)}
              className="rounded-xl p-2 text-slate-600 hover:bg-slate-100 lg:hidden"
            >
              <Menu size={22} />
            </button>
            <div>
              <h2 className="text-lg font-bold text-slate-900">Dashboard</h2>
              <p className="hidden text-xs text-slate-400 sm:block">
                Society overview and management
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <div className="hidden text-right sm:block">
              <p className="text-sm font-bold text-slate-800">
                {user?.name || 'Administrator'}
              </p>
              <p className="text-[11px] capitalize text-slate-400">
                {user?.role || 'Admin'}
              </p>
            </div>
            <div className="flex h-10 w-10 items-center justify-center rounded-full bg-pink-100 text-sm font-bold text-pink-600">
              {user?.name?.charAt(0)?.toUpperCase() || 'A'}
            </div>
            <button
              type="button"
              onClick={handleLogout}
              title="Sign out"
              className="rounded-xl p-2 text-slate-500 transition hover:bg-rose-50 hover:text-rose-500"
            >
              <LogOut size={19} />
            </button>
          </div>
        </header>

        <div className="mx-auto max-w-[1500px] space-y-7 p-4 sm:p-7">
          <section className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <p className="text-sm font-medium text-slate-400">
                Welcome back,
              </p>
              <h1 className="mt-1 text-2xl font-extrabold tracking-tight text-slate-900 sm:text-3xl">
                {user?.name || 'Administrator'}!
              </h1>
              <p className="mt-2 text-sm text-slate-500">
                Here is what is happening in your society today.
              </p>
            </div>

            <button
              type="button"
              onClick={loadDashboard}
              disabled={loading}
              className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-600 shadow-sm transition hover:border-pink-200 hover:text-pink-600 disabled:opacity-50"
            >
              <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
              Refresh
            </button>
          </section>

          {error && (
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-rose-200 bg-rose-50 p-4">
              <p className="text-sm font-medium text-rose-600">{error}</p>
              <button
                type="button"
                onClick={loadDashboard}
                className="text-sm font-bold text-rose-700 underline"
              >
                Try again
              </button>
            </div>
          )}

          {loading && !dashboard ? (
            <div className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
              {[1, 2, 3, 4, 5, 6].map((item) => (
                <div
                  key={item}
                  className="h-36 animate-pulse rounded-2xl bg-white shadow-sm"
                />
              ))}
            </div>
          ) : dashboard ? (
            <>
              <section className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
                <SummaryCard
                  title="Total Flats"
                  value={dashboard.totalFlats}
                  subtitle="Registered flats in society"
                  icon={Building2}
                  iconClass="bg-blue-50 text-blue-600"
                />
                <SummaryCard
                  title="Occupied Flats"
                  value={dashboard.occupiedFlats}
                  subtitle="Currently occupied"
                  icon={Home}
                  iconClass="bg-emerald-50 text-emerald-600"
                />
                <SummaryCard
                  title="Vacant Flats"
                  value={dashboard.vacantFlats}
                  subtitle="Available for assignment"
                  icon={Activity}
                  iconClass="bg-orange-50 text-orange-600"
                />
                <SummaryCard
                  title="Flat Owners"
                  value={dashboard.totalFlatOwners}
                  subtitle="Registered flat owners"
                  icon={Users}
                  iconClass="bg-pink-50 text-pink-600"
                />
                <SummaryCard
                  title="Security Guards"
                  value={dashboard.totalGuards}
                  subtitle="Registered security staff"
                  icon={ShieldCheck}
                  iconClass="bg-violet-50 text-violet-600"
                />
                <SummaryCard
                  title="Active Announcements"
                  value={dashboard.activeAnnouncements.length}
                  subtitle="Currently published notices"
                  icon={Megaphone}
                  iconClass="bg-amber-50 text-amber-600"
                />
              </section>

              <section className="grid gap-6 xl:grid-cols-3">
                <div className="rounded-2xl border border-slate-100 bg-white p-6 shadow-sm xl:col-span-2">
                  <div className="flex items-center justify-between gap-3">
                    <div>
                      <h3 className="font-bold text-slate-900">
                        Society Overview
                      </h3>
                      <p className="mt-1 text-xs text-slate-400">
                        Society details associated with your admin account
                      </p>
                    </div>
                    <div className="rounded-xl bg-pink-50 p-3 text-pink-500">
                      <Building2 size={21} />
                    </div>
                  </div>

                  <div className="mt-6">
                    <h2 className="text-xl font-extrabold text-slate-900">
                      {dashboard.society?.name || 'Society name unavailable'}
                    </h2>
                    <div className="mt-4 grid gap-4 sm:grid-cols-2">
                      <div className="flex items-start gap-3">
                        <MapPin size={18} className="mt-0.5 shrink-0 text-pink-500" />
                        <div>
                          <p className="text-xs text-slate-400">Address</p>
                          <p className="mt-1 text-sm font-semibold text-slate-700">
                            {dashboard.society?.address || 'Not available'}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-start gap-3">
                        <Building2 size={18} className="mt-0.5 shrink-0 text-pink-500" />
                        <div>
                          <p className="text-xs text-slate-400">City</p>
                          <p className="mt-1 text-sm font-semibold text-slate-700">
                            {dashboard.society?.city || 'Not available'}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-start gap-3">
                        <MapPin size={18} className="mt-0.5 shrink-0 text-pink-500" />
                        <div>
                          <p className="text-xs text-slate-400">Pincode</p>
                          <p className="mt-1 text-sm font-semibold text-slate-700">
                            {dashboard.society?.pincode || 'Not available'}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-start gap-3">
                        <CalendarDays size={18} className="mt-0.5 shrink-0 text-pink-500" />
                        <div>
                          <p className="text-xs text-slate-400">Registration Number</p>
                          <p className="mt-1 text-sm font-semibold text-slate-700">
                            {dashboard.society?.registrationNumber || 'Not available'}
                          </p>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                <div className="rounded-2xl border border-slate-100 bg-white p-6 shadow-sm">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="font-bold text-slate-900">
                        Flat Occupancy
                      </h3>
                      <p className="mt-1 text-xs text-slate-400">
                        Current occupancy rate
                      </p>
                    </div>
                    <Home size={21} className="text-pink-500" />
                  </div>

                  <div className="mt-8 flex flex-col items-center">
                    <div
                      className="relative flex h-36 w-36 items-center justify-center rounded-full"
                      style={{
                        background: `conic-gradient(#ec4899 ${occupancy}%, #f1f5f9 ${occupancy}% 100%)`,
                      }}
                    >
                      <div className="flex h-28 w-28 flex-col items-center justify-center rounded-full bg-white">
                        <span className="text-3xl font-extrabold text-slate-900">
                          {occupancy}%
                        </span>
                        <span className="text-[10px] font-medium text-slate-400">
                          Occupied
                        </span>
                      </div>
                    </div>

                    <div className="mt-7 grid w-full grid-cols-2 gap-3">
                      <div className="rounded-xl bg-emerald-50 p-3 text-center">
                        <p className="text-xl font-bold text-emerald-600">
                          {dashboard.occupiedFlats}
                        </p>
                        <p className="mt-1 text-[11px] text-emerald-700">
                          Occupied
                        </p>
                      </div>
                      <div className="rounded-xl bg-orange-50 p-3 text-center">
                        <p className="text-xl font-bold text-orange-600">
                          {dashboard.vacantFlats}
                        </p>
                        <p className="mt-1 text-[11px] text-orange-700">
                          Vacant
                        </p>
                      </div>
                    </div>
                  </div>
                </div>
              </section>

              <section className="rounded-2xl border border-slate-100 bg-white p-6 shadow-sm">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <h3 className="font-bold text-slate-900">
                      Recent Announcement
                    </h3>
                    <p className="mt-1 text-xs text-slate-400">
                      Latest active announcement from your society
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={() => navigate('/announcements')}
                    className="inline-flex items-center gap-1 text-xs font-bold text-pink-500 transition hover:text-pink-700"
                    title="View all announcements"
                  >
                    View All <ArrowUpRight size={14} />
                  </button>
                </div>

                {latestAnnouncement ? (
                  <div className="mt-5 rounded-xl border border-slate-100 bg-slate-50/70 p-5">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className={`rounded-full px-3 py-1 text-[10px] font-bold uppercase ${
                        latestAnnouncement.priority === 'high'
                          ? 'bg-rose-100 text-rose-600'
                          : latestAnnouncement.priority === 'medium'
                            ? 'bg-amber-100 text-amber-700'
                            : 'bg-blue-100 text-blue-600'
                      }`}>
                        {latestAnnouncement.priority || 'medium'} Priority
                      </span>
                      <span className="rounded-full bg-emerald-100 px-3 py-1 text-[10px] font-bold uppercase text-emerald-600">
                        Active
                      </span>
                    </div>
                    <h4 className="mt-4 text-base font-bold text-slate-800">
                      {latestAnnouncement.title}
                    </h4>
                    <p className="mt-2 whitespace-pre-line text-sm leading-6 text-slate-500">
                      {latestAnnouncement.content}
                    </p>
                    <p className="mt-4 text-xs text-slate-400">
                      {latestAnnouncement.createdAt
                        ? new Date(latestAnnouncement.createdAt).toLocaleString()
                        : ''}
                    </p>
                  </div>
                ) : (
                  <div className="mt-5 flex flex-col items-center justify-center rounded-xl border border-dashed border-slate-200 bg-slate-50/50 px-5 py-10 text-center">
                    <div className="flex h-12 w-12 items-center justify-center rounded-full bg-pink-50 text-pink-500">
                      <Megaphone size={22} />
                    </div>
                    <p className="mt-3 text-sm font-bold text-slate-700">
                      No active announcements
                    </p>
                    <p className="mt-1 text-xs text-slate-400">
                      New society announcements will appear here.
                    </p>
                  </div>
                )}
              </section>
            </>
          ) : !error ? (
            <div className="rounded-2xl bg-white p-10 text-center text-sm text-slate-500">
              Dashboard information is not available.
            </div>
          ) : null}

          <footer className="pb-3 text-center text-xs text-slate-400">
            © {new Date().getFullYear()} Mera Ghar. All rights reserved.
          </footer>
        </div>
      </main>
    </div>
  );
}

export default DashboardPage;
