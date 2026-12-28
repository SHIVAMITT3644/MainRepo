import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  Users,
  UserRound,
  ShieldCheck,
  Plus,
  Search,
  RefreshCw,
  Pencil,
  Trash2,
  Mail,
  Phone,
  BriefcaseBusiness,
  X,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import userApiService from '../../services/api/user_api_service';
import flatApiService from '../../services/api/flat_api_service';

const TABS = {
  owners: 'flatOwner',
  guards: 'guard',
};

function SummaryCard({ title, value, icon: Icon, iconClass }) {
  return (
    <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm">
      <div className="flex items-center justify-between gap-3">
        <div>
          <p className="text-sm font-medium text-slate-500">{title}</p>
          <p className="mt-2 text-2xl font-extrabold text-slate-900">{value}</p>
        </div>
        <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${iconClass}`}>
          <Icon size={22} />
        </div>
      </div>
    </div>
  );
}

function UsersPage() {
  const navigate = useNavigate();

  const [users, setUsers] = useState([]);
  const [flats, setFlats] = useState([]);
  const [activeTab, setActiveTab] = useState('owners');
  const [search, setSearch] = useState('');
  const [filterStatus, setFilterStatus] = useState('all');
  const [filterBlock, setFilterBlock] = useState('all');
  const [filterFlat, setFilterFlat] = useState('all');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [showModal, setShowModal] = useState(false);
  const [editingUser, setEditingUser] = useState(null);
  const [actionLoading, setActionLoading] = useState('');

  const loadUsers = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [userData, flatData] = await Promise.all([
        userApiService.getUsers(),
        flatApiService.getFlats(),
      ]);

      setUsers(Array.isArray(userData) ? userData : []);
      setFlats(Array.isArray(flatData) ? flatData : []);
    } catch (err) {
      setError(err.message || 'Unable to load users.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadUsers();
  }, [loadUsers]);

  const owners = users.filter((user) => user.role === 'flatOwner');
  const guards = users.filter((user) => user.role === 'guard');

  const getAssignedFlats = (userId) => {
    return flats.filter((flat) => {
      const owner = flat.ownerId;
      const ownerId = typeof owner === 'object' ? owner?._id : owner;
      return ownerId && String(ownerId) === String(userId);
    });
  };

  const isUserActive = (user) => {
    if (user.role === 'flatOwner') {
      return getAssignedFlats(user._id).length > 0;
    }
    return user.isActive === true;
  };

  const blockOptions = [...new Set(
    flats.map((flat) => flat.blockNumber).filter(Boolean)
  )].sort((a, b) => String(a).localeCompare(String(b), undefined, { numeric: true }));

  const flatOptions = [...new Set(
    flats
      .filter((flat) => filterBlock === 'all' || String(flat.blockNumber) === filterBlock)
      .map((flat) => flat.flatNumber)
      .filter(Boolean)
  )].sort((a, b) => String(a).localeCompare(String(b), undefined, { numeric: true }));

  const filteredUsers = useMemo(() => {
    const role = TABS[activeTab];
    const query = search.trim().toLowerCase();

    return users.filter((user) => {
      if (user.role !== role) return false;

      const assignedFlats = user.role === 'flatOwner'
        ? getAssignedFlats(user._id)
        : [];

      const active = user.role === 'flatOwner'
        ? assignedFlats.length > 0
        : user.isActive === true;

      if (filterStatus !== 'all' &&
          (active ? 'active' : 'inactive') !== filterStatus) {
        return false;
      }

      if (activeTab === 'owners') {
        if (filterBlock !== 'all' &&
            !assignedFlats.some((flat) => String(flat.blockNumber) === filterBlock)) {
          return false;
        }

        if (filterFlat !== 'all' &&
            !assignedFlats.some((flat) => String(flat.flatNumber) === filterFlat)) {
          return false;
        }
      }

      if (!query) return true;

      return [
        user.name,
        user.email,
        user.mobileNumber,
        user.employeeId,
      ].some((value) => String(value || '').toLowerCase().includes(query));
    });
  }, [users, flats, activeTab, search, filterStatus, filterBlock, filterFlat]);

  const handleDelete = async (user) => {
    setError('');
    setSuccess('');

    setActionLoading(user._id);

    try {
      if (user.role === 'flatOwner') {
        const assignedFlats = getAssignedFlats(user._id);

        if (assignedFlats.length > 0) {
          const details = assignedFlats
            .map((flat) => `Flat ${flat.flatNumber}, Block ${flat.blockNumber}`)
            .join('; ');

          window.alert(
            `This Flat Owner cannot be deleted. Please make the assigned flat(s) vacant first: ${details}.`
          );
          return;
        }
      }

      const confirmed = window.confirm(
        `Permanently delete ${user.name}'s account? This action cannot be undone.`
      );

      if (!confirmed) return;

      await userApiService.deleteUser(user._id);
      setSuccess(`${user.name} has been deleted successfully.`);
      await loadUsers();
    } catch (err) {
      setError(err.message || 'Unable to delete user.');
    } finally {
      setActionLoading('');
    }
  };

  const handleEdit = (user) => {
    setEditingUser(user);
    setShowModal(true);
  };

  const handleCreate = () => {
    setEditingUser(null);
    setShowModal(true);
  };

  const handleModalSuccess = async (message) => {
    setShowModal(false);
    setEditingUser(null);
    setSuccess(message);
    await loadUsers();
  };

  const activeUsers = users.filter((user) => user.isActive === true).length;

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl">
        <div className="mb-7 flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => navigate('/dashboard')}
              className="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 transition hover:bg-pink-50 hover:text-pink-600"
              title="Back to dashboard"
            >
              <ArrowLeft size={19} />
            </button>

            <div>
              <h1 className="text-2xl font-extrabold text-slate-900">
                User Management
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                Manage flat owners and security guards.
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={handleCreate}
            className="inline-flex items-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-3 text-sm font-bold text-white shadow-lg shadow-pink-200 transition hover:shadow-xl"
          >
            <Plus size={18} />
            Add {activeTab === 'owners' ? 'Flat Owner' : 'Guard'}
          </button>
        </div>

        {error && (
          <div className="mb-5 flex items-center justify-between rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
            <span>{error}</span>
            <button type="button" onClick={() => setError('')}>
              <X size={17} />
            </button>
          </div>
        )}

        {success && (
          <div className="mb-5 flex items-center justify-between rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            <span>{success}</span>
            <button type="button" onClick={() => setSuccess('')}>
              <X size={17} />
            </button>
          </div>
        )}

        <div className="mb-7 grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          <SummaryCard
            title="Total Users"
            value={owners.length + guards.length}
            icon={Users}
            iconClass="bg-blue-50 text-blue-600"
          />
          <SummaryCard
            title="Flat Owners"
            value={owners.length}
            icon={UserRound}
            iconClass="bg-pink-50 text-pink-600"
          />
          <SummaryCard
            title="Security Guards"
            value={guards.length}
            icon={ShieldCheck}
            iconClass="bg-orange-50 text-orange-600"
          />
        </div>

        <div className="overflow-hidden rounded-2xl border border-slate-100 bg-white shadow-sm">
          <div className="flex flex-wrap items-center justify-between gap-4 border-b border-slate-100 p-5">
            <div className="flex gap-2 rounded-xl bg-slate-100 p-1">
              <button
                type="button"
                onClick={() => {
                  setActiveTab('owners');
                  setSearch('');
                }}
                className={`rounded-lg px-4 py-2 text-sm font-bold transition ${
                  activeTab === 'owners'
                    ? 'bg-white text-pink-600 shadow-sm'
                    : 'text-slate-500 hover:text-slate-800'
                }`}
              >
                Flat Owners ({owners.length})
              </button>

              <button
                type="button"
                onClick={() => {
                  setActiveTab('guards');
                  setSearch('');
                }}
                className={`rounded-lg px-4 py-2 text-sm font-bold transition ${
                  activeTab === 'guards'
                    ? 'bg-white text-pink-600 shadow-sm'
                    : 'text-slate-500 hover:text-slate-800'
                }`}
              >
                Guards ({guards.length})
              </button>
            </div>

            <button
              type="button"
              onClick={loadUsers}
              disabled={loading}
              className="flex items-center gap-2 rounded-xl border border-slate-200 px-4 py-2.5 text-sm font-semibold text-slate-600 transition hover:bg-slate-50 disabled:opacity-50"
            >
              <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
              Refresh
            </button>
          </div>

          <div className="border-b border-slate-100 p-5">
            <div className="flex flex-wrap gap-3">
              <div className="relative min-w-[240px] max-w-md flex-1">
              <Search
                size={18}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                type="search"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search name, email, mobile or employee ID..."
                className="w-full rounded-xl border border-slate-200 py-3 pl-10 pr-4 text-sm outline-none transition focus:border-pink-400 focus:ring-2 focus:ring-pink-100"
              />
              </div>

              <select
                value={filterStatus}
                onChange={(event) => setFilterStatus(event.target.value)}
                className="rounded-xl border border-slate-200 px-3 py-3 text-sm text-slate-600 outline-none focus:border-pink-400"
              >
                <option value="all">All Statuses</option>
                <option value="active">Active</option>
                <option value="inactive">Inactive</option>
              </select>

              {activeTab === 'owners' && (
                <>
                  <select
                    value={filterBlock}
                    onChange={(event) => {
                      setFilterBlock(event.target.value);
                      setFilterFlat('all');
                    }}
                    className="rounded-xl border border-slate-200 px-3 py-3 text-sm text-slate-600 outline-none focus:border-pink-400"
                  >
                    <option value="all">All Blocks</option>
                    {blockOptions.map((block) => (
                      <option key={block} value={String(block)}>Block {block}</option>
                    ))}
                  </select>

                  <select
                    value={filterFlat}
                    onChange={(event) => setFilterFlat(event.target.value)}
                    className="rounded-xl border border-slate-200 px-3 py-3 text-sm text-slate-600 outline-none focus:border-pink-400"
                  >
                    <option value="all">All Flats</option>
                    {flatOptions.map((flat) => (
                      <option key={flat} value={String(flat)}>Flat {flat}</option>
                    ))}
                  </select>
                </>
              )}
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full min-w-[850px] text-left">
              <thead className="bg-slate-50">
                <tr className="text-xs font-bold uppercase tracking-wide text-slate-400">
                  <th className="px-6 py-4">User</th>
                  <th className="px-6 py-4">Contact</th>
                  {activeTab === 'guards' && (
                    <>
                      <th className="px-6 py-4">Employee ID</th>
                      <th className="px-6 py-4">Shift</th>
                    </>
                  )}
                  <th className="px-6 py-4">Status</th>
                  <th className="px-6 py-4 text-right">Actions</th>
                </tr>
              </thead>

              <tbody className="divide-y divide-slate-100">
                {loading ? (
                  <tr>
                    <td colSpan={activeTab === 'guards' ? 6 : 4} className="px-6 py-16 text-center">
                      <RefreshCw size={24} className="mx-auto animate-spin text-pink-500" />
                      <p className="mt-3 text-sm text-slate-500">Loading users...</p>
                    </td>
                  </tr>
                ) : filteredUsers.length === 0 ? (
                  <tr>
                    <td colSpan={activeTab === 'guards' ? 6 : 4} className="px-6 py-16 text-center">
                      <Users size={34} className="mx-auto text-slate-300" />
                      <p className="mt-3 font-semibold text-slate-700">
                        No {activeTab === 'owners' ? 'flat owners' : 'guards'} found
                      </p>
                      <p className="mt-1 text-sm text-slate-400">
                        Add a user to get started or change your search.
                      </p>
                    </td>
                  </tr>
                ) : (
                  filteredUsers.map((user) => (
                    <tr key={user._id} className="transition hover:bg-slate-50/70">
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-3">
                          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-pink-50 font-bold text-pink-600">
                            {(user.name || 'U').charAt(0).toUpperCase()}
                          </div>
                          <div>
                            <p className="text-sm font-bold text-slate-800">{user.name}</p>
                            <p className="mt-1 text-xs text-slate-400">
                              Joined {user.joinedAt ? new Date(user.joinedAt).toLocaleDateString() : '—'}
                            </p>
                          </div>
                        </div>
                      </td>

                      <td className="px-6 py-4">
                        <p className="flex items-center gap-2 text-sm text-slate-600">
                          <Mail size={14} className="text-slate-400" />
                          {user.email}
                        </p>
                        <p className="mt-2 flex items-center gap-2 text-xs text-slate-500">
                          <Phone size={13} className="text-slate-400" />
                          {user.mobileNumber}
                        </p>
                      </td>

                      {activeTab === 'guards' && (
                        <>
                          <td className="px-6 py-4 text-sm font-semibold text-slate-700">
                            {user.employeeId || '—'}
                          </td>
                          <td className="px-6 py-4 text-sm text-slate-600">
                            {user.shiftTime || '—'}
                          </td>
                        </>
                      )}

                      <td className="px-6 py-4">
                        <span className={`rounded-full px-3 py-1 text-xs font-bold ${
                          isUserActive(user)
                            ? 'bg-emerald-50 text-emerald-700'
                            : 'bg-red-50 text-red-600'
                        }`}>
                          {isUserActive(user) ? 'Active' : 'Inactive'}
                        </span>
                      </td>

                      <td className="px-6 py-4">
                        <div className="flex justify-end gap-2">
                          <button
                            type="button"
                            onClick={() => handleEdit(user)}
                            className="flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 text-slate-500 transition hover:border-pink-200 hover:bg-pink-50 hover:text-pink-600"
                            title="Edit user"
                          >
                            <Pencil size={16} />
                          </button>

                          <button
                            type="button"
                            onClick={() => handleDelete(user)}
                            disabled={actionLoading === user._id || actionLoading === `${user._id}:status`}
                            className="flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 text-slate-500 transition hover:border-red-200 hover:bg-red-50 hover:text-red-600 disabled:opacity-50"
                            title="Permanently delete user"
                          >
                            {actionLoading === user._id ? (
                              <RefreshCw size={16} className="animate-spin" />
                            ) : (
                              <Trash2 size={16} />
                            )}
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          <div className="border-t border-slate-100 px-6 py-4 text-xs text-slate-400">
            Showing {filteredUsers.length} of {activeTab === 'owners' ? owners.length : guards.length} users
          </div>
        </div>
      </div>

      {showModal && (
        <UserFormModal
          user={editingUser}
          role={TABS[activeTab]}
          onClose={() => {
            setShowModal(false);
            setEditingUser(null);
          }}
          onSuccess={handleModalSuccess}
        />
      )}
    </div>
  );
}

function UserFormModal({ user, role, onClose, onSuccess }) {
  const isEditing = Boolean(user);

  const [form, setForm] = useState({
    name: user?.name || '',
    email: user?.email || '',
    mobileNumber: user?.mobileNumber || '',
    password: '',
    employeeId: user?.employeeId || '',
    shiftTime: user?.shiftTime || '',
    experienceYears: user?.experienceYears ?? '',
    address: user?.address || '',
    joinedAt: user?.joinedAt ? new Date(user.joinedAt).toISOString().slice(0, 10) : new Date().toISOString().slice(0, 10),
  });

  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const isGuard = role === 'guard';

  const handleChange = (event) => {
    const { name, value } = event.target;

    const updatedValue =
      name === 'mobileNumber'
        ? value.replace(/\D/g, '').slice(0, 10)
        : value;

    setForm((previous) => ({ ...previous, [name]: updatedValue }));
    setError('');
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    setError('');

    const trimmedName = form.name.trim();
    const namePattern = /^[\p{L}][\p{L}\p{N}\s.'’&()-]*$/u;

    if (
      trimmedName.length < 3 ||
      trimmedName.length > 100 ||
      !namePattern.test(trimmedName) ||
      (trimmedName.match(/\p{L}/gu) || []).length < 2
    ) {
      setError(
        'Full name must be 3 to 100 characters, start with a letter, and contain at least 2 letters.'
      );
      return;
    }

    const mobileNumber = form.mobileNumber.trim();

    if (!/^[0-9]{10}$/.test(mobileNumber)) {
      setError('Mobile number must be exactly 10 digits.');
      return;
    }

    if (!/^[6-9]/.test(mobileNumber)) {
      setError('Mobile number must start with 6, 7, 8, or 9.');
      return;
    }

    const payload = {
      name: trimmedName,
      email: form.email.trim().toLowerCase(),
      mobileNumber,
    };

    if (!isEditing) {
      payload.password = form.password;
      payload.role = role;

      if (isGuard) {
        payload.employeeId = form.employeeId.trim().toUpperCase();
        payload.shiftTime = form.shiftTime.trim();
        payload.experienceYears = Number(form.experienceYears);
        payload.address = form.address.trim();
        payload.joinedAt = form.joinedAt;
      }
    }

    setSaving(true);

    try {
      if (isEditing) {
        await userApiService.updateUser(user._id, payload);
        await onSuccess('User details updated successfully.');
      } else {
        await userApiService.createUser(payload);
        await onSuccess(`${isGuard ? 'Guard' : 'Flat Owner'} created successfully.`);
      }
    } catch (err) {
      setError(err.message || 'Unable to save user details.');
    } finally {
      setSaving(false);
    }
  };

  const inputClass = 'w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none transition focus:border-pink-400 focus:ring-2 focus:ring-pink-100';

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto w-full max-w-2xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              {isEditing ? 'Edit User' : `Add ${isGuard ? 'Security Guard' : 'Flat Owner'}`}
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              {isEditing ? 'Update the user\'s contact information.' : 'Enter the new user account details.'}
            </p>
          </div>

          <button type="button" onClick={onClose} className="rounded-lg p-2 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700">
            <X size={20} />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="max-h-[75vh] space-y-5 overflow-y-auto p-6">
          {error && (
            <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
              {error}
            </div>
          )}

          <div className="grid gap-4 sm:grid-cols-2">
            <label className="space-y-2 text-sm font-semibold text-slate-600">
              Full Name *
              <input name="name" value={form.name} onChange={handleChange} maxLength={100} className={inputClass} placeholder="Enter full name" />
            </label>

            <label className="space-y-2 text-sm font-semibold text-slate-600">
              Email Address *
              <input type="email" name="email" value={form.email} onChange={handleChange} required className={inputClass} placeholder="name@example.com" />
            </label>

            <label className="space-y-2 text-sm font-semibold text-slate-600">
              Mobile Number *
              <input type="tel" name="mobileNumber" value={form.mobileNumber} onChange={handleChange} maxLength={10} className={inputClass} placeholder="10-digit mobile number" />
            </label>

            {!isEditing && (
              <label className="space-y-2 text-sm font-semibold text-slate-600">
                Password *
                <input type="password" name="password" value={form.password} onChange={handleChange} required minLength={8} autoComplete="new-password" className={inputClass} placeholder="Minimum 8 characters" />
              </label>
            )}
          </div>

          {isGuard && !isEditing && (
            <div className="border-t border-slate-100 pt-5">
              <h3 className="mb-4 flex items-center gap-2 font-bold text-slate-800">
                <ShieldCheck size={18} className="text-orange-500" />
                Guard Employment Details
              </h3>

              <div className="grid gap-4 sm:grid-cols-2">
                <label className="space-y-2 text-sm font-semibold text-slate-600">
                  Employee ID *
                  <input name="employeeId" value={form.employeeId} onChange={handleChange} required className={inputClass} placeholder="e.g. RH-G001" />
                </label>

                <label className="space-y-2 text-sm font-semibold text-slate-600">
                  Shift Time *
                  <input name="shiftTime" value={form.shiftTime} onChange={handleChange} required className={inputClass} placeholder="e.g. Morning (6 AM - 2 PM)" />
                </label>

                <label className="space-y-2 text-sm font-semibold text-slate-600">
                  Experience (Years) *
                  <input type="number" name="experienceYears" value={form.experienceYears} onChange={handleChange} required min="0" step="0.5" className={inputClass} placeholder="Enter experience" />
                </label>

                <label className="space-y-2 text-sm font-semibold text-slate-600">
                  Joining Date *
                  <input type="date" name="joinedAt" value={form.joinedAt} onChange={handleChange} required className={inputClass} />
                </label>

                <label className="space-y-2 text-sm font-semibold text-slate-600 sm:col-span-2">
                  Address *
                  <textarea name="address" value={form.address} onChange={handleChange} required maxLength={300} rows={3} className={inputClass} placeholder="Enter residential address" />
                </label>
              </div>
            </div>
          )}

          {isEditing && (
            <p className="rounded-xl bg-amber-50 px-4 py-3 text-xs text-amber-700">
              Password and guard employment details cannot be changed through the current backend update API.
            </p>
          )}

          <div className="flex flex-wrap justify-end gap-3 border-t border-slate-100 pt-5">
            <button type="button" onClick={onClose} disabled={saving} className="rounded-xl border border-slate-200 px-5 py-3 text-sm font-bold text-slate-600 transition hover:bg-slate-50">
              Cancel
            </button>

            <button type="submit" disabled={saving} className="rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-6 py-3 text-sm font-bold text-white shadow-md shadow-pink-200 transition disabled:opacity-60">
              {saving ? 'Saving...' : isEditing ? 'Save Changes' : 'Create User'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default UsersPage;
