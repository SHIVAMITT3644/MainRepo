import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  Users,
  UserRound,
  Search,
  RefreshCw,
  X,
  Building2,
  Phone,
  CalendarDays,
  BriefcaseBusiness,
  Home,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import domesticStaffApiService from '../../services/api/domestic_staff_api_service';

function SummaryCard({ title, value, icon: Icon, color }) {
  return (
    <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm">
      <div className="flex items-center justify-between gap-3">
        <div>
          <p className="text-sm font-medium text-slate-500">{title}</p>
          <p className="mt-2 text-2xl font-extrabold text-slate-900">{value}</p>
        </div>
        <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${color}`}>
          <Icon size={22} />
        </div>
      </div>
    </div>
  );
}

function getFlatName(staff) {
  const flat = staff.flatId;

  if (!flat) return 'Flat unavailable';

  const block = flat.blockNumber ? `Block ${flat.blockNumber}` : '';
  const number = flat.flatNumber ? `Flat ${flat.flatNumber}` : '';

  return [block, number].filter(Boolean).join(' · ') || '—';
}

function formatDate(value) {
  if (!value) return '—';

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) return '—';

  return date.toLocaleDateString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
  });
}

function DetailItem({ icon: Icon, label, value }) {
  return (
    <div className="flex gap-3 rounded-xl bg-slate-50 p-3">
      <div className="mt-0.5 text-slate-400">
        <Icon size={17} />
      </div>
      <div className="min-w-0">
        <p className="text-[11px] font-bold uppercase tracking-wide text-slate-400">
          {label}
        </p>
        <p className="mt-1 break-words text-sm font-semibold text-slate-700">
          {value || '—'}
        </p>
      </div>
    </div>
  );
}

function DomesticStaffDetailsModal({ staff, onClose }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto max-h-[90vh] w-full max-w-xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              Domestic Staff Details
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              {staff.name || 'Domestic Staff'}
            </p>
          </div>

          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-400 hover:bg-slate-100"
            title="Close"
          >
            <X size={20} />
          </button>
        </div>

        <div className="max-h-[65vh] space-y-5 overflow-y-auto p-6">
          <div className="flex flex-wrap gap-2">
            <span className="rounded-full bg-pink-50 px-3 py-1 text-xs font-bold text-pink-700">
              {staff.workType || 'Work type unavailable'}
            </span>
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <DetailItem
              icon={UserRound}
              label="Full Name"
              value={staff.name}
            />
            <DetailItem
              icon={Phone}
              label="Mobile Number"
              value={staff.mobileNumber}
            />
            <DetailItem
              icon={BriefcaseBusiness}
              label="Work Type"
              value={staff.workType}
            />
            <DetailItem
              icon={Building2}
              label="Flat"
              value={getFlatName(staff)}
            />
            <DetailItem
              icon={Home}
              label="BHK Type"
              value={staff.flatId?.bhkType}
            />
            <DetailItem
              icon={CalendarDays}
              label="Joined On"
              value={formatDate(staff.joinedAt)}
            />
            <DetailItem
              icon={CalendarDays}
              label="Added On"
              value={formatDate(staff.createdAt)}
            />
          </div>
        </div>

        <div className="flex justify-end border-t border-slate-100 px-6 py-5">
          <button
            type="button"
            onClick={onClose}
            className="rounded-xl border border-slate-200 px-5 py-3 text-sm font-bold text-slate-600 hover:bg-slate-50"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

function DomesticStaffPage() {
  const navigate = useNavigate();

  const [staffMembers, setStaffMembers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [selectedStaff, setSelectedStaff] = useState(null);

  const loadDomesticStaff = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await domesticStaffApiService.getDomesticStaff();
      setStaffMembers(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load domestic staff.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadDomesticStaff();
  }, [loadDomesticStaff]);

  const counts = useMemo(() => {
    const workTypes = new Set(
      staffMembers
        .map((staff) => String(staff.workType || '').trim().toLowerCase())
        .filter(Boolean),
    );

    return {
      total: staffMembers.length,
      workTypes: workTypes.size,
      assigned: staffMembers.filter((staff) => staff.flatId).length,
      unassigned: staffMembers.filter((staff) => !staff.flatId).length,
    };
  }, [staffMembers]);

  const filteredStaff = useMemo(() => {
    const query = search.trim().toLowerCase();

    return staffMembers.filter((staff) => {
      const flat = staff.flatId || {};

      const searchableValues = [
        staff.name,
        staff.mobileNumber,
        staff.workType,
        flat.blockNumber,
        flat.flatNumber,
        flat.bhkType,
      ];

      return (
        !query ||
        searchableValues.some((value) =>
          String(value || '').toLowerCase().includes(query),
        )
      );
    });
  }, [staffMembers, search]);

  const groupedStaff = useMemo(() => {
    const groups = new Map();

    filteredStaff.forEach((staff) => {
      const flat = staff.flatId || null;
      const key = flat?._id || 'unassigned';

      if (!groups.has(key)) {
        groups.set(key, {
          flat,
          staff: [],
        });
      }

      groups.get(key).staff.push(staff);
    });

    return Array.from(groups.values()).sort((a, b) => {
      if (!a.flat) return 1;
      if (!b.flat) return -1;

      const blockComparison = String(a.flat.blockNumber || '').localeCompare(
        String(b.flat.blockNumber || ''),
        undefined,
        { numeric: true },
      );

      if (blockComparison !== 0) return blockComparison;

      return String(a.flat.flatNumber || '').localeCompare(
        String(b.flat.flatNumber || ''),
        undefined,
        { numeric: true },
      );
    });
  }, [filteredStaff]);

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => navigate('/dashboard')}
              className="rounded-xl border border-slate-200 bg-white p-3 text-slate-600 shadow-sm transition hover:bg-slate-100"
              title="Back to Dashboard"
            >
              <ArrowLeft size={19} />
            </button>

            <div>
              <h1 className="text-2xl font-extrabold text-slate-900">
                Domestic Staff
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                View domestic staff records across society flats.
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={loadDomesticStaff}
            disabled={loading}
            className="flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-bold text-slate-600 shadow-sm transition hover:bg-slate-100 disabled:opacity-50"
          >
            <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
            Refresh
          </button>
        </div>

        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <SummaryCard
            title="Total Domestic Staff"
            value={counts.total}
            icon={Users}
            color="bg-pink-50 text-pink-600"
          />
          <SummaryCard
            title="Work Categories"
            value={counts.workTypes}
            icon={BriefcaseBusiness}
            color="bg-purple-50 text-purple-600"
          />
          <SummaryCard
            title="Flat Assigned"
            value={counts.assigned}
            icon={Building2}
            color="bg-blue-50 text-blue-600"
          />
          <SummaryCard
            title="Unassigned"
            value={counts.unassigned}
            icon={UserRound}
            color="bg-orange-50 text-orange-600"
          />
        </div>

        <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm">
          <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
            <div>
              <h2 className="text-base font-extrabold text-slate-900">
                Domestic Staff Directory
              </h2>
              <p className="mt-1 text-sm text-slate-500">
                Search and view domestic staff flat-wise.
              </p>
            </div>

            <div className="relative w-full md:max-w-md">
              <Search
                size={18}
                className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                type="text"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search name, work type, flat or mobile..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-3 pl-11 pr-4 text-sm text-slate-700 outline-none transition placeholder:text-slate-400 focus:border-pink-300 focus:bg-white focus:ring-4 focus:ring-pink-50"
              />
            </div>
          </div>

          <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-slate-100 pt-4">
            <p className="text-sm font-medium text-slate-500">
              Showing{' '}
              <span className="font-extrabold text-slate-800">
                {filteredStaff.length}
              </span>{' '}
              of{' '}
              <span className="font-extrabold text-slate-800">
                {staffMembers.length}
              </span>{' '}
              domestic staff
            </p>

            {search && (
              <button
                type="button"
                onClick={() => setSearch('')}
                className="rounded-lg px-3 py-2 text-xs font-bold text-pink-600 hover:bg-pink-50"
              >
                Clear Search
              </button>
            )}
          </div>
        </div>

        {loading ? (
          <div className="rounded-2xl border border-slate-100 bg-white p-16 text-center shadow-sm">
            <RefreshCw size={28} className="mx-auto animate-spin text-pink-500" />
            <p className="mt-4 text-sm font-medium text-slate-500">
              Loading domestic staff...
            </p>
          </div>
        ) : error ? (
          <div className="rounded-2xl border border-red-100 bg-white p-10 text-center shadow-sm">
            <p className="font-bold text-red-600">{error}</p>
            <button
              type="button"
              onClick={loadDomesticStaff}
              className="mt-4 rounded-xl bg-pink-600 px-5 py-2.5 text-sm font-bold text-white hover:bg-pink-700"
            >
              Try Again
            </button>
          </div>
        ) : filteredStaff.length === 0 ? (
          <div className="rounded-2xl border border-slate-100 bg-white p-16 text-center shadow-sm">
            <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-pink-50 text-pink-500">
              <Users size={26} />
            </div>
            <h3 className="mt-4 font-extrabold text-slate-800">
              {staffMembers.length === 0
                ? 'No domestic staff found'
                : 'No matching domestic staff'}
            </h3>
            <p className="mt-2 text-sm text-slate-500">
              {staffMembers.length === 0
                ? 'Domestic staff records will appear here when available.'
                : 'Try searching with a different name, work type, flat number or mobile number.'}
            </p>
          </div>
        ) : (
          <div className="space-y-5">
            {groupedStaff.map((group) => (
              <section
                key={group.flat?._id || 'unassigned'}
                className="overflow-hidden rounded-2xl border border-slate-100 bg-white shadow-sm"
              >
                <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 bg-slate-50/80 px-5 py-4">
                  <div className="flex items-center gap-3">
                    <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-pink-50 text-pink-600">
                      <Building2 size={19} />
                    </div>
                    <div>
                      <h3 className="font-extrabold text-slate-800">
                        {getFlatName({ flatId: group.flat })}
                      </h3>
                      <p className="mt-0.5 text-xs text-slate-500">
                        {group.flat?.bhkType || 'BHK not specified'}
                      </p>
                    </div>
                  </div>

                  <span className="rounded-full bg-white px-3 py-1.5 text-xs font-bold text-slate-600 ring-1 ring-slate-200">
                    {group.staff.length}{' '}
                    {group.staff.length === 1 ? 'Staff Member' : 'Staff Members'}
                  </span>
                </div>

                <div className="divide-y divide-slate-100">
                  {group.staff.map((staff) => (
                    <div
                      key={staff._id}
                      className="flex flex-col gap-4 px-5 py-4 transition hover:bg-slate-50/70 sm:flex-row sm:items-center sm:justify-between"
                    >
                      <div className="flex min-w-0 items-center gap-3">
                        <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-pink-50 text-pink-600">
                          <UserRound size={21} />
                        </div>

                        <div className="min-w-0">
                          <h4 className="truncate font-bold text-slate-800">
                            {staff.name || 'Unnamed Staff'}
                          </h4>
                          <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-slate-500">
                            <span>{staff.workType || 'Work type unavailable'}</span>
                            {staff.mobileNumber && (
                              <>
                                <span>•</span>
                                <span className="inline-flex items-center gap-1">
                                  <Phone size={12} />
                                  {staff.mobileNumber}
                                </span>
                              </>
                            )}
                          </div>
                        </div>
                      </div>

                      <button
                        type="button"
                        onClick={() => setSelectedStaff(staff)}
                        className="shrink-0 rounded-xl border border-pink-100 px-4 py-2.5 text-xs font-bold text-pink-600 transition hover:bg-pink-50"
                      >
                        View Details
                      </button>
                    </div>
                  ))}
                </div>
              </section>
            ))}
          </div>
        )}
      </div>

      {selectedStaff && (
        <DomesticStaffDetailsModal
          staff={selectedStaff}
          onClose={() => setSelectedStaff(null)}
        />
      )}
    </div>
  );
}

export default DomesticStaffPage;
