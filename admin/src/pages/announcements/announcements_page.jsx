import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  Bell,
  CalendarDays,
  CheckCircle2,
  Clock,
  Edit3,
  Megaphone,
  Plus,
  RefreshCw,
  Search,
  Trash2,
  X,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';

import { useAuth } from '../../context/auth_context';
import announcementApiService from '../../services/api/announcement_api_service';

const initialForm = {
  title: '',
  content: '',
  status: 'active',
  priority: 'medium',
};

function SummaryCard({ title, value, icon: Icon, color }) {
  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm font-medium text-slate-500">{title}</p>
          <p className="mt-2 text-2xl font-bold text-slate-800">{value}</p>
        </div>
        <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${color}`}>
          <Icon size={22} />
        </div>
      </div>
    </div>
  );
}

function AnnouncementModal({ announcement, onClose, onSave, saving }) {
  const [form, setForm] = useState(() => ({
    ...initialForm,
    ...(announcement
      ? {
          title: announcement.title ?? '',
          content: announcement.content ?? '',
          status: announcement.status ?? 'active',
          priority: announcement.priority ?? 'medium',
        }
      : {}),
  }));
  const [validationError, setValidationError] = useState('');

  const updateField = (field, value) => {
    setForm((current) => ({ ...current, [field]: value }));
  };

  const handleSubmit = async (event) => {
    event.preventDefault();

    if (form.title.trim().length < 3) {
      setValidationError('Title must contain at least 3 characters.');
      return;
    }

    if (!form.content.trim() || form.content.trim().length < 5) {
      setValidationError('Content must contain at least 5 characters.');
      return;
    }

    setValidationError('');
    await onSave({
      title: form.title.trim(),
      content: form.content.trim(),
      status: form.status,
      priority: form.priority,
    });
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto w-full max-w-2xl rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-bold text-slate-800">
              {announcement ? 'Edit Announcement' : 'Create Announcement'}
            </h2>
            <p className="mt-1 text-sm text-slate-500">
              Share an update with your society residents.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-400 hover:bg-slate-100 hover:text-slate-700"
          >
            <X size={20} />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-5 p-6">
          {validationError && (
            <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
              {validationError}
            </div>
          )}

          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Announcement Title *
            </label>
            <input
              value={form.title}
              onChange={(event) => updateField('title', event.target.value)}
              maxLength={150}
              placeholder="Enter announcement title"
              className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none transition focus:border-pink-400 focus:ring-2 focus:ring-pink-100"
            />
            <p className="mt-1 text-right text-xs text-slate-400">
              {form.title.length}/150
            </p>
          </div>

          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Announcement Content *
            </label>
            <textarea
              value={form.content}
              onChange={(event) => updateField('content', event.target.value)}
              rows={5}
              placeholder="Write your announcement here..."
              className="w-full resize-y rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none transition focus:border-pink-400 focus:ring-2 focus:ring-pink-100"
            />
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-2 block text-sm font-semibold text-slate-700">
                Priority
              </label>
              <select
                value={form.priority}
                onChange={(event) => updateField('priority', event.target.value)}
                className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm outline-none focus:border-pink-400"
              >
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
              </select>
            </div>

            <div>
              <label className="mb-2 block text-sm font-semibold text-slate-700">
                Status
              </label>
              <select
                value={form.status}
                onChange={(event) => updateField('status', event.target.value)}
                className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm outline-none focus:border-pink-400"
              >
                <option value="active">Active</option>
                <option value="closed">Closed</option>
              </select>
            </div>
          </div>

          <div className="flex flex-col-reverse gap-3 border-t border-slate-100 pt-5 sm:flex-row sm:justify-end">
            <button
              type="button"
              onClick={onClose}
              className="rounded-xl border border-slate-200 px-5 py-3 text-sm font-semibold text-slate-600 hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="flex items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-6 py-3 text-sm font-semibold text-white shadow-md shadow-pink-100 disabled:cursor-not-allowed disabled:opacity-60"
            >
              {saving && <RefreshCw size={16} className="animate-spin" />}
              {saving ? 'Saving...' : announcement ? 'Save Changes' : 'Publish Announcement'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

function AnnouncementRow({ announcement, onEdit, onDelete }) {
  const priorityStyles = {
    low: 'bg-slate-100 text-slate-600',
    medium: 'bg-amber-50 text-amber-700',
    high: 'bg-red-50 text-red-600',
  };

  const statusStyles = {
    active: 'bg-emerald-50 text-emerald-700',
    closed: 'bg-slate-100 text-slate-600',
  };

  const createdAt = announcement.createdAt
    ? new Date(announcement.createdAt).toLocaleDateString('en-IN', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
      })
    : '—';

  return (
    <div className="flex flex-col gap-4 border-b border-slate-100 p-5 last:border-0 hover:bg-slate-50/70 sm:flex-row sm:items-start">
      <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-pink-50 text-pink-600">
        <Megaphone size={20} />
      </div>

      <div className="min-w-0 flex-1">
        <div className="flex flex-wrap items-center gap-2">
          <h3 className="font-bold text-slate-800">{announcement.title}</h3>
          <span className={`rounded-full px-2.5 py-1 text-[11px] font-bold uppercase ${priorityStyles[announcement.priority] ?? priorityStyles.medium}`}>
            {announcement.priority ?? 'medium'}
          </span>
          <span className={`rounded-full px-2.5 py-1 text-[11px] font-bold capitalize ${statusStyles[announcement.status] ?? statusStyles.closed}`}>
            {announcement.status ?? 'closed'}
          </span>
        </div>

        <p className="mt-2 whitespace-pre-wrap break-words text-sm leading-6 text-slate-600">
          {announcement.content}
        </p>

        <div className="mt-3 flex flex-wrap items-center gap-4 text-xs text-slate-400">
          <span className="flex items-center gap-1.5">
            <CalendarDays size={14} />
            Created {createdAt}
          </span>
          {announcement.updatedAt && announcement.updatedAt !== announcement.createdAt && (
            <span className="flex items-center gap-1.5">
              <Clock size={14} />
              Updated {new Date(announcement.updatedAt).toLocaleDateString('en-IN')}
            </span>
          )}
        </div>
      </div>

      <div className="flex shrink-0 items-center gap-2 sm:pt-1">
        <button
          type="button"
          onClick={() => onEdit(announcement)}
          title="Edit announcement"
          className="rounded-lg border border-slate-200 p-2.5 text-slate-500 transition hover:border-pink-200 hover:bg-pink-50 hover:text-pink-600"
        >
          <Edit3 size={16} />
        </button>
        <button
          type="button"
          onClick={() => onDelete(announcement)}
          title="Delete announcement"
          className="rounded-lg border border-slate-200 p-2.5 text-slate-500 transition hover:border-red-200 hover:bg-red-50 hover:text-red-600"
        >
          <Trash2 size={16} />
        </button>
      </div>
    </div>
  );
}

function AnnouncementsPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const societyId = user?.societyId;

  const [announcements, setAnnouncements] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [modalOpen, setModalOpen] = useState(false);
  const [selectedAnnouncement, setSelectedAnnouncement] = useState(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');
  const [priorityFilter, setPriorityFilter] = useState('all');
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const loadAnnouncements = useCallback(async () => {
    if (!societyId) {
      setError('Society information is missing from the admin session.');
      setLoading(false);
      return;
    }

    setLoading(true);
    setError('');

    try {
      const data = await announcementApiService.getAnnouncements(societyId);
      setAnnouncements(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load announcements.');
    } finally {
      setLoading(false);
    }
  }, [societyId]);

  useEffect(() => {
    loadAnnouncements();
  }, [loadAnnouncements]);

  const filteredAnnouncements = useMemo(() => {
    const term = search.trim().toLowerCase();

    return announcements.filter((item) => {
      const matchesSearch =
        !term ||
        item.title?.toLowerCase().includes(term) ||
        item.content?.toLowerCase().includes(term);

      const matchesStatus =
        statusFilter === 'all' || item.status === statusFilter;

      const matchesPriority =
        priorityFilter === 'all' || item.priority === priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    });
  }, [announcements, search, statusFilter, priorityFilter]);

  const summary = useMemo(() => ({
    total: announcements.length,
    active: announcements.filter((item) => item.status === 'active').length,
    closed: announcements.filter((item) => item.status === 'closed').length,
    high: announcements.filter((item) => item.priority === 'high').length,
  }), [announcements]);

  const openCreateModal = () => {
    setSelectedAnnouncement(null);
    setModalOpen(true);
    setError('');
    setSuccess('');
  };

  const openEditModal = (announcement) => {
    setSelectedAnnouncement(announcement);
    setModalOpen(true);
    setError('');
    setSuccess('');
  };

  const handleSave = async (formData) => {
    if (!societyId) return;

    setSaving(true);
    setError('');

    try {
      if (selectedAnnouncement) {
        await announcementApiService.updateAnnouncement(
          selectedAnnouncement._id,
          societyId,
          formData,
        );
        setSuccess('Announcement updated successfully.');
      } else {
        await announcementApiService.createAnnouncement({
          ...formData,
          societyId,
        });
        setSuccess('Announcement created successfully.');
      }

      setModalOpen(false);
      setSelectedAnnouncement(null);
      await loadAnnouncements();
    } catch (err) {
      setError(err.message || 'Unable to save announcement.');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (announcement) => {
    if (!window.confirm(`Delete "${announcement.title}" permanently?`)) {
      return;
    }

    setError('');
    setSuccess('');

    try {
      await announcementApiService.deleteAnnouncement(
        announcement._id,
        societyId,
      );
      setSuccess('Announcement deleted successfully.');
      await loadAnnouncements();
    } catch (err) {
      setError(err.message || 'Unable to delete announcement.');
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl">
        <button
          type="button"
          onClick={() => navigate('/dashboard')}
          className="mb-5 flex items-center gap-2 text-sm font-semibold text-slate-500 transition hover:text-pink-600"
        >
          <ArrowLeft size={17} />
          Back to Dashboard
        </button>

        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <div className="flex items-center gap-3">
              <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-pink-500 to-orange-400 text-white shadow-lg shadow-pink-100">
                <Megaphone size={23} />
              </div>
              <div>
                <h1 className="text-2xl font-bold text-slate-800 sm:text-3xl">
                  Announcement Management
                </h1>
                <p className="mt-1 text-sm text-slate-500">
                  Create and manage announcements for your society.
                </p>
              </div>
            </div>
          </div>

          <button
            type="button"
            onClick={openCreateModal}
            className="flex items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-3 text-sm font-semibold text-white shadow-lg shadow-pink-100 transition hover:-translate-y-0.5"
          >
            <Plus size={18} />
            Create Announcement
          </button>
        </div>

        {error && (
          <div className="mb-5 flex items-start gap-3 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
            <Bell size={18} className="mt-0.5 shrink-0" />
            <span className="flex-1">{error}</span>
            <button type="button" onClick={() => setError('')}>
              <X size={17} />
            </button>
          </div>
        )}

        {success && (
          <div className="mb-5 flex items-center gap-3 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            <CheckCircle2 size={18} />
            <span className="flex-1">{success}</span>
            <button type="button" onClick={() => setSuccess('')}>
              <X size={17} />
            </button>
          </div>
        )}

        <div className="mb-7 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <SummaryCard title="Total Announcements" value={summary.total} icon={Megaphone} color="bg-pink-50 text-pink-600" />
          <SummaryCard title="Active" value={summary.active} icon={CheckCircle2} color="bg-emerald-50 text-emerald-600" />
          <SummaryCard title="Closed" value={summary.closed} icon={Clock} color="bg-slate-100 text-slate-600" />
          <SummaryCard title="High Priority" value={summary.high} icon={Bell} color="bg-red-50 text-red-600" />
        </div>

        <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
          <div className="border-b border-slate-100 p-5">
            <div className="mb-4 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <h2 className="font-bold text-slate-800">All Announcements</h2>
                <p className="mt-1 text-xs text-slate-400">
                  {filteredAnnouncements.length} of {announcements.length} announcements
                </p>
              </div>
              <button
                type="button"
                onClick={loadAnnouncements}
                disabled={loading}
                className="flex items-center justify-center gap-2 self-start rounded-lg border border-slate-200 px-3 py-2 text-xs font-semibold text-slate-600 hover:bg-slate-50 disabled:opacity-50 sm:self-auto"
              >
                <RefreshCw size={14} className={loading ? 'animate-spin' : ''} />
                Refresh
              </button>
            </div>

            <div className="grid gap-3 md:grid-cols-3">
              <div className="relative md:col-span-1">
                <Search size={17} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  value={search}
                  onChange={(event) => setSearch(event.target.value)}
                  placeholder="Search announcements..."
                  className="w-full rounded-xl border border-slate-200 py-2.5 pl-10 pr-4 text-sm outline-none focus:border-pink-400"
                />
              </div>

              <select
                value={statusFilter}
                onChange={(event) => setStatusFilter(event.target.value)}
                className="rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-600 outline-none focus:border-pink-400"
              >
                <option value="all">All Statuses</option>
                <option value="active">Active</option>
                <option value="closed">Closed</option>
              </select>

              <select
                value={priorityFilter}
                onChange={(event) => setPriorityFilter(event.target.value)}
                className="rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-600 outline-none focus:border-pink-400"
              >
                <option value="all">All Priorities</option>
                <option value="low">Low Priority</option>
                <option value="medium">Medium Priority</option>
                <option value="high">High Priority</option>
              </select>
            </div>
          </div>

          {loading ? (
            <div className="flex flex-col items-center justify-center px-5 py-16">
              <RefreshCw size={28} className="animate-spin text-pink-500" />
              <p className="mt-3 text-sm text-slate-500">Loading announcements...</p>
            </div>
          ) : filteredAnnouncements.length === 0 ? (
            <div className="flex flex-col items-center justify-center px-5 py-16 text-center">
              <div className="flex h-16 w-16 items-center justify-center rounded-2xl bg-pink-50 text-pink-500">
                <Megaphone size={28} />
              </div>
              <h3 className="mt-4 font-bold text-slate-700">
                {announcements.length === 0
                  ? 'No announcements yet'
                  : 'No matching announcements'}
              </h3>
              <p className="mt-1 max-w-sm text-sm text-slate-400">
                {announcements.length === 0
                  ? 'Create your first announcement to share important updates with residents.'
                  : 'Try changing your search or filters.'}
              </p>
              {announcements.length === 0 && (
                <button
                  type="button"
                  onClick={openCreateModal}
                  className="mt-5 flex items-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-2.5 text-sm font-semibold text-white"
                >
                  <Plus size={17} />
                  Create Announcement
                </button>
              )}
            </div>
          ) : (
            <div>
              {filteredAnnouncements.map((announcement) => (
                <AnnouncementRow
                  key={announcement._id}
                  announcement={announcement}
                  onEdit={openEditModal}
                  onDelete={handleDelete}
                />
              ))}
            </div>
          )}
        </div>
      </div>

      {modalOpen && (
        <AnnouncementModal
          announcement={selectedAnnouncement}
          onClose={() => {
            if (!saving) {
              setModalOpen(false);
              setSelectedAnnouncement(null);
            }
          }}
          onSave={handleSave}
          saving={saving}
        />
      )}
    </div>
  );
}

export default AnnouncementsPage;
