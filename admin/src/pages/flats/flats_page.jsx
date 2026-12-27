import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  Building2,
  Filter,
  Home,
  Plus,
  Layers3,
  RefreshCw,
  Search,
  Users,
  UserPlus,
  Pencil,
  Trash2,
  UserX,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import flatApiService from '../../services/api/flat_api_service';
import FlatCreateModal from '../../components/flats/flat_create_modal';
import FlatOwnerModal from '../../components/flats/flat_owner_modal';
import FlatEditModal from '../../components/flats/flat_edit_modal';

const initialFilters = {
  search: '',
  block: 'all',
  bhk: 'all',
  status: 'all',
};

function SummaryCard({ title, value, subtitle, icon: Icon, iconClass }) {
  return (
    <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm">
      <div className="flex items-center justify-between gap-3">
        <div>
          <p className="text-sm font-medium text-slate-500">{title}</p>
          <p className="mt-2 text-2xl font-extrabold text-slate-900">
            {value}
          </p>
          <p className="mt-1 text-xs text-slate-400">{subtitle}</p>
        </div>
        <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${iconClass}`}>
          <Icon size={22} />
        </div>
      </div>
    </div>
  );
}

function StatusBadge({ status }) {
  const occupied = status === 'occupied';

  return (
    <span
      className={`inline-flex items-center rounded-full px-3 py-1 text-xs font-bold ${
        occupied
          ? 'bg-emerald-50 text-emerald-700'
          : 'bg-amber-50 text-amber-700'
      }`}
    >
      {occupied ? 'Occupied' : 'Vacant'}
    </span>
  );
}

function FlatsPage() {
  const navigate = useNavigate();

  const [flats, setFlats] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [filters, setFilters] = useState(initialFilters);
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [assignFlat, setAssignFlat] = useState(null);
  const [editFlat, setEditFlat] = useState(null);
  const [actionLoading, setActionLoading] = useState('');
  const [success, setSuccess] = useState('');

  const loadFlats = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await flatApiService.getFlats();
      setFlats(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load flats. Please try again.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadFlats();
  }, [loadFlats]);

  const blocks = useMemo(
    () => [...new Set(flats.map((flat) => flat.blockNumber).filter(Boolean))].sort(),
    [flats],
  );

  const filteredFlats = useMemo(() => {
    const search = filters.search.trim().toLowerCase();

    return flats.filter((flat) => {
      const owner = flat.ownerId;
      const ownerName = typeof owner === 'object' ? owner?.name || '' : '';
      const flatNumber = String(flat.flatNumber || '').toLowerCase();
      const blockNumber = String(flat.blockNumber || '').toLowerCase();

      const matchesSearch =
        !search ||
        flatNumber.includes(search) ||
        blockNumber.includes(search) ||
        `${blockNumber}-${flatNumber}`.includes(search) ||
        ownerName.toLowerCase().includes(search);

      const matchesBlock =
        filters.block === 'all' || flat.blockNumber === filters.block;

      const matchesBhk =
        filters.bhk === 'all' || flat.bhkType === filters.bhk;

      const matchesStatus =
        filters.status === 'all' || flat.status === filters.status;

      return matchesSearch && matchesBlock && matchesBhk && matchesStatus;
    });
  }, [flats, filters]);

  const totalFlats = flats.length;
  const occupiedFlats = flats.filter((flat) => flat.status === 'occupied').length;
  const vacantFlats = flats.filter((flat) => flat.status === 'vacant').length;

  const updateFilter = (name, value) => {
    setFilters((previous) => ({ ...previous, [name]: value }));
  };

  const clearFilters = () => {
    setFilters(initialFilters);
  };

  const handleMakeVacant = async (flat) => {
    const confirmed = window.confirm(
      `Make Flat ${flat.flatNumber}, Block ${flat.blockNumber} vacant? The current owner will be unassigned.`
    );

    if (!confirmed) return;

    setActionLoading(flat._id);
    setError('');

    try {
      await flatApiService.makeVacant(flat._id);
      setSuccess('Flat is now vacant. Owner assignment has been removed.');
      await loadFlats();
    } catch (err) {
      setError(err.message || 'Unable to make this flat vacant.');
    } finally {
      setActionLoading('');
    }
  };

  const handleDeleteFlat = async (flat) => {
    if (flat.status !== 'vacant' || flat.ownerId) {
      setError('Make the flat vacant before deleting it.');
      return;
    }

    const confirmed = window.confirm(
      `Permanently delete Flat ${flat.flatNumber}, Block ${flat.blockNumber}? This action cannot be undone.`
    );

    if (!confirmed) return;

    setActionLoading(flat._id);
    setError('');

    try {
      await flatApiService.deleteFlat(flat._id);
      setSuccess('Flat deleted successfully.');
      await loadFlats();
    } catch (err) {
      setError(err.message || 'Unable to delete this flat.');
    } finally {
      setActionLoading('');
    }
  };

  return (
    <div className="min-h-screen bg-[#f7f8fc]">
      {createModalOpen && (
        <FlatCreateModal
          onClose={() => setCreateModalOpen(false)}
          onCreated={(message) => {
            setSuccess(message);
            loadFlats();
          }}
        />
      )}

      {editFlat && (
        <FlatEditModal
          flat={editFlat}
          onClose={() => setEditFlat(null)}
          onUpdated={(message) => {
            setEditFlat(null);
            setSuccess(message);
            loadFlats();
          }}
        />
      )}

      {assignFlat && (
        <FlatOwnerModal
          flat={assignFlat}
          onClose={() => setAssignFlat(null)}
          onAssigned={(message) => {
            setAssignFlat(null);
            setSuccess(message);
            loadFlats();
          }}
        />
      )}
      <header className="sticky top-0 z-20 flex h-[76px] items-center justify-between border-b border-slate-200 bg-white/95 px-4 backdrop-blur sm:px-7">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={() => navigate('/dashboard')}
            className="rounded-xl p-2 text-slate-500 transition hover:bg-slate-100"
            title="Back to dashboard"
          >
            <ArrowLeft size={20} />
          </button>
          <div>
            <h1 className="text-lg font-bold text-slate-900">Flat Management</h1>
            <p className="text-xs text-slate-400">
              View and manage society flats
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={loadFlats}
          disabled={loading}
          className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm font-semibold text-slate-600 transition hover:border-pink-200 hover:text-pink-600 disabled:opacity-50"
        >
          <RefreshCw size={15} className={loading ? 'animate-spin' : ''} />
          <span className="hidden sm:inline">Refresh</span>
        </button>
      </header>

      <main className="mx-auto max-w-7xl space-y-6 p-4 sm:p-7">
        <section className="overflow-hidden rounded-2xl bg-gradient-to-r from-pink-500 to-orange-400 p-6 text-white shadow-lg shadow-pink-100 sm:p-8">
          <div className="flex flex-wrap items-center justify-between gap-5">
            <div>
              <p className="text-sm font-medium text-white/80">
                Property Management
              </p>
              <h2 className="mt-2 text-2xl font-extrabold sm:text-3xl">
                Society Flats
              </h2>
              <p className="mt-2 text-sm text-white/85">
                Manage flat details, occupancy, and ownership from one place.
              </p>
            </div>
            <div className="flex h-16 w-16 items-center justify-center rounded-2xl bg-white/20">
              <Building2 size={34} />
            </div>
          </div>
        </section>

        {success && (
          <div className="flex items-center justify-between gap-3 rounded-xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-700">
            <p>{success}</p>
            <button type="button" onClick={() => setSuccess('')} className="font-bold">
              Dismiss
            </button>
          </div>
        )}

        {error && (
          <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-rose-200 bg-rose-50 p-4 text-sm text-rose-700">
            <p>{error}</p>
            <button
              type="button"
              onClick={loadFlats}
              className="font-bold underline"
            >
              Try again
            </button>
          </div>
        )}

        <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
          <SummaryCard
            title="Total Flats"
            value={loading ? '—' : totalFlats}
            subtitle="All registered flats"
            icon={Home}
            iconClass="bg-pink-50 text-pink-500"
          />
          <SummaryCard
            title="Occupied Flats"
            value={loading ? '—' : occupiedFlats}
            subtitle="Currently assigned to owners"
            icon={Users}
            iconClass="bg-emerald-50 text-emerald-600"
          />
          <SummaryCard
            title="Vacant Flats"
            value={loading ? '—' : vacantFlats}
            subtitle="Available for owner assignment"
            icon={Building2}
            iconClass="bg-amber-50 text-amber-600"
          />
        </section>

        <section className="overflow-hidden rounded-2xl border border-slate-100 bg-white shadow-sm">
          <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 p-5">
            <div>
              <h3 className="text-base font-bold text-slate-900">
                All Flats
              </h3>
              <p className="mt-1 text-xs text-slate-400">
                {filteredFlats.length} of {totalFlats} flats displayed
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={() => setCreateModalOpen(true)}
                className="inline-flex items-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-4 py-2.5 text-sm font-bold text-white shadow-md shadow-pink-100 transition hover:shadow-lg"
              >
                <Plus size={16} />
                Create Flat
              </button>
              <span className="hidden items-center gap-2 text-xs font-semibold text-slate-400 sm:inline-flex">
                <Filter size={15} />
                Filters
              </span>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-3 border-b border-slate-100 bg-slate-50/60 p-5 sm:grid-cols-2 xl:grid-cols-4">
            <div className="relative sm:col-span-2 xl:col-span-1">
              <Search
                size={17}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                type="search"
                value={filters.search}
                onChange={(event) => updateFilter('search', event.target.value)}
                placeholder="Search flat or owner..."
                className="w-full rounded-xl border border-slate-200 bg-white py-2.5 pl-10 pr-3 text-sm outline-none transition focus:border-pink-300 focus:ring-2 focus:ring-pink-100"
              />
            </div>

            <select
              value={filters.block}
              onChange={(event) => updateFilter('block', event.target.value)}
              className="rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-600 outline-none focus:border-pink-300"
            >
              <option value="all">All Blocks</option>
              {blocks.map((block) => (
                <option key={block} value={block}>
                  Block {block}
                </option>
              ))}
            </select>

            <select
              value={filters.bhk}
              onChange={(event) => updateFilter('bhk', event.target.value)}
              className="rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-600 outline-none focus:border-pink-300"
            >
              <option value="all">All BHK Types</option>
              {['1BHK', '2BHK', '3BHK', '4BHK'].map((bhk) => (
                <option key={bhk} value={bhk}>
                  {bhk}
                </option>
              ))}
            </select>

            <div className="flex gap-2">
              <select
                value={filters.status}
                onChange={(event) => updateFilter('status', event.target.value)}
                className="min-w-0 flex-1 rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-600 outline-none focus:border-pink-300"
              >
                <option value="all">All Status</option>
                <option value="occupied">Occupied</option>
                <option value="vacant">Vacant</option>
              </select>
              <button
                type="button"
                onClick={clearFilters}
                className="rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-500 transition hover:border-pink-200 hover:text-pink-600"
              >
                Clear
              </button>
            </div>
          </div>

          {loading ? (
            <div className="flex min-h-64 flex-col items-center justify-center gap-3 text-slate-400">
              <RefreshCw size={25} className="animate-spin text-pink-500" />
              <p className="text-sm">Loading society flats...</p>
            </div>
          ) : filteredFlats.length === 0 ? (
            <div className="flex min-h-64 flex-col items-center justify-center px-5 text-center">
              <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-pink-50 text-pink-500">
                <Home size={25} />
              </div>
              <h4 className="mt-4 text-sm font-bold text-slate-800">
                {flats.length === 0 ? 'No flats added yet' : 'No matching flats'}
              </h4>
              <p className="mt-1 max-w-sm text-xs text-slate-400">
                {flats.length === 0
                  ? 'Flats registered in your society will appear here.'
                  : 'Try changing or clearing your search filters.'}
              </p>
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full min-w-[760px] text-left">
                <thead className="bg-slate-50 text-[11px] uppercase tracking-wider text-slate-400">
                  <tr>
                    <th className="px-5 py-4 font-bold">Flat</th>
                    <th className="px-5 py-4 font-bold">Block</th>
                    <th className="px-5 py-4 font-bold">Configuration</th>
                    <th className="px-5 py-4 font-bold">Owner</th>
                    <th className="px-5 py-4 font-bold">Status</th>
                    <th className="px-5 py-4 font-bold">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {filteredFlats.map((flat) => {
                    const owner =
                      flat.ownerId && typeof flat.ownerId === 'object'
                        ? flat.ownerId
                        : null;

                    return (
                      <tr
                        key={flat._id}
                        className="transition hover:bg-pink-50/30"
                      >
                        <td className="px-5 py-4">
                          <span className="font-bold text-slate-800">
                            {flat.flatNumber || '—'}
                          </span>
                        </td>
                        <td className="px-5 py-4 text-sm text-slate-600">
                          Block {flat.blockNumber || '—'}
                        </td>
                        <td className="px-5 py-4">
                          <span className="rounded-lg bg-slate-100 px-2.5 py-1 text-xs font-semibold text-slate-600">
                            {flat.bhkType || '—'}
                          </span>
                        </td>
                        <td className="px-5 py-4">
                          {owner ? (
                            <div>
                              <p className="text-sm font-semibold text-slate-700">
                                {owner.name || 'Unnamed owner'}
                              </p>
                              <p className="mt-0.5 text-xs text-slate-400">
                                {owner.email || owner.mobileNumber || ''}
                              </p>
                            </div>
                          ) : (
                            <span className="text-sm text-slate-400">
                              Not assigned
                            </span>
                          )}
                        </td>
                        <td className="px-5 py-4">
                          <StatusBadge status={flat.status} />
                        </td>
                        <td className="px-5 py-4">
                          <div className="flex flex-wrap items-center gap-2">
                            <button
                              type="button"
                              onClick={() => setEditFlat(flat)}
                              disabled={Boolean(actionLoading)}
                              className="inline-flex items-center gap-1.5 rounded-lg bg-blue-50 px-3 py-2 text-xs font-bold text-blue-600 transition hover:bg-blue-100 disabled:opacity-50"
                            >
                              <Pencil size={14} />
                              Edit
                            </button>

                            {flat.status === 'vacant' && !owner ? (
                              <button
                                type="button"
                                onClick={() => setAssignFlat(flat)}
                                disabled={Boolean(actionLoading)}
                                className="inline-flex items-center gap-1.5 rounded-lg bg-pink-50 px-3 py-2 text-xs font-bold text-pink-600 transition hover:bg-pink-100 disabled:opacity-50"
                              >
                                <UserPlus size={14} />
                                Assign Owner
                              </button>
                            ) : (
                              <button
                                type="button"
                                onClick={() => handleMakeVacant(flat)}
                                disabled={Boolean(actionLoading)}
                                className="inline-flex items-center gap-1.5 rounded-lg bg-amber-50 px-3 py-2 text-xs font-bold text-amber-700 transition hover:bg-amber-100 disabled:opacity-50"
                              >
                                {actionLoading === flat._id ? (
                                  <RefreshCw size={14} className="animate-spin" />
                                ) : (
                                  <UserX size={14} />
                                )}
                                Make Vacant
                              </button>
                            )}

                            <button
                              type="button"
                              onClick={() => handleDeleteFlat(flat)}
                              disabled={Boolean(actionLoading) || flat.status !== 'vacant' || Boolean(owner)}
                              title={
                                flat.status !== 'vacant' || owner
                                  ? 'Make the flat vacant before deleting'
                                  : 'Delete flat'
                              }
                              className="inline-flex items-center gap-1.5 rounded-lg bg-red-50 px-3 py-2 text-xs font-bold text-red-600 transition hover:bg-red-100 disabled:cursor-not-allowed disabled:opacity-40"
                            >
                              <Trash2 size={14} />
                              Delete
                            </button>
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </main>
    </div>
  );
}

export default FlatsPage;
