import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft, DoorOpen, Search, RefreshCw, Clock, CheckCircle2,
  XCircle, ShieldCheck, CalendarDays, Eye, Trash2, X,
  UserRound, Phone, Hash, MapPin, User,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import gatePassApiService from '../../services/api/gate_pass_api_service';

const APPROVAL_FILTERS = ['all', 'pending', 'approved', 'rejected'];
const STATUS_FILTERS = ['all', 'active', 'expired'];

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

function StatusBadge({ status }) {
  const styles = {
    pending: 'bg-amber-50 text-amber-700',
    approved: 'bg-emerald-50 text-emerald-700',
    rejected: 'bg-red-50 text-red-700',
    active: 'bg-blue-50 text-blue-700',
    expired: 'bg-slate-100 text-slate-600',
  };

  return (
    <span className={`inline-flex rounded-full px-3 py-1 text-xs font-bold capitalize ${styles[status] || 'bg-slate-100 text-slate-600'}`}>
      {status || 'Unknown'}
    </span>
  );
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

function getFlatName(pass) {
  const flat = pass.flatId;
  if (!flat) return 'Flat unavailable';

  return `${flat.blockNumber || ''}-${flat.flatNumber || ''}`.replace(/^-|-$/g, '') || '—';
}

function DetailItem({ icon: Icon, label, value }) {
  return (
    <div className="flex gap-3 rounded-xl bg-slate-50 p-3">
      <div className="mt-0.5 text-slate-400"><Icon size={17} /></div>
      <div className="min-w-0">
        <p className="text-[11px] font-bold uppercase tracking-wide text-slate-400">{label}</p>
        <p className="mt-1 break-words text-sm font-semibold text-slate-700">{value || '—'}</p>
      </div>
    </div>
  );
}

function GatePassDetailsModal({ pass, onClose, onDelete, deleting }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto max-h-[90vh] w-full max-w-2xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">Gate Pass Details</h2>
            <p className="mt-1 text-xs text-slate-400">{pass.gatePassId || 'Gate Pass'}</p>
          </div>
          <button type="button" onClick={onClose} className="rounded-lg p-2 text-slate-400 hover:bg-slate-100">
            <X size={20} />
          </button>
        </div>

        <div className="max-h-[65vh] space-y-5 overflow-y-auto p-6">
          <div className="flex flex-wrap gap-2">
            <StatusBadge status={pass.approvalStatus} />
            <StatusBadge status={pass.gatePassStatus} />
            <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-bold capitalize text-slate-600">
              {pass.visitorType || 'Visitor'}
            </span>
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <DetailItem icon={UserRound} label="Visitor Name" value={pass.visitorName} />
            <DetailItem icon={Phone} label="Contact Number" value={pass.contactNumber} />
            <DetailItem icon={Hash} label="Pass ID" value={pass.gatePassId} />
            <DetailItem icon={Hash} label="Pass Code" value={pass.passcode} />
            <DetailItem icon={MapPin} label="Destination Flat" value={getFlatName(pass)} />
            <DetailItem icon={CalendarDays} label="Visit Date" value={formatDate(pass.visitDate)} />
            <DetailItem icon={Clock} label="Start Time" value={pass.startTime} />
            <DetailItem icon={Clock} label="Valid For" value={pass.validFor ? `${pass.validFor} hours` : '—'} />
            <DetailItem icon={MapPin} label="Access Location" value={pass.accessLocation} />
            <DetailItem icon={User} label="Created By" value={pass.createdBy?.name} />
            <DetailItem icon={CalendarDays} label="Created At" value={formatDate(pass.createdAt)} />
            <DetailItem icon={CalendarDays} label="Approved At" value={formatDate(pass.approvedAt)} />
            <DetailItem icon={ShieldCheck} label="Checked In" value={pass.checkedIn ? 'Yes' : 'No'} />
            <DetailItem icon={CalendarDays} label="Checked In At" value={formatDate(pass.checkedInAt)} />
            <DetailItem icon={CalendarDays} label="Expires At" value={formatDate(pass.expiresAt)} />
          </div>

          <div className="rounded-xl border border-slate-100 p-4">
            <p className="text-[11px] font-bold uppercase tracking-wide text-slate-400">Visit Purpose</p>
            <p className="mt-2 text-sm text-slate-700">{pass.visitPurpose || '—'}</p>
          </div>
        </div>

        <div className="flex flex-wrap justify-end gap-3 border-t border-slate-100 px-6 py-5">
          <button type="button" onClick={onClose} className="rounded-xl border border-slate-200 px-5 py-3 text-sm font-bold text-slate-600 hover:bg-slate-50">
            Close
          </button>
          <button type="button" onClick={onDelete} disabled={deleting} className="inline-flex items-center gap-2 rounded-xl bg-red-500 px-5 py-3 text-sm font-bold text-white hover:bg-red-600 disabled:opacity-50">
            {deleting ? <RefreshCw size={16} className="animate-spin" /> : <Trash2 size={16} />}
            Delete Gate Pass
          </button>
        </div>
      </div>
    </div>
  );
}

function GatePassesPage() {
  const navigate = useNavigate();
  const [passes, setPasses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [actionLoading, setActionLoading] = useState('');
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [search, setSearch] = useState('');
  const [approvalFilter, setApprovalFilter] = useState('all');
  const [statusFilter, setStatusFilter] = useState('all');
  const [visitorTypeFilter, setVisitorTypeFilter] = useState('all');
  const [selectedPass, setSelectedPass] = useState(null);

  const loadPasses = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await gatePassApiService.getGatePasses();
      setPasses(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load gate passes.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadPasses();
  }, [loadPasses]);

  const filteredPasses = useMemo(() => {
    const query = search.trim().toLowerCase();

    return passes.filter((pass) => {
      const matchesSearch = !query || [
        pass.visitorName,
        pass.gatePassId,
        pass.passcode,
        pass.contactNumber,
        getFlatName(pass),
        pass.visitPurpose,
      ].some((value) => String(value || '').toLowerCase().includes(query));

      return matchesSearch
        && (approvalFilter === 'all' || pass.approvalStatus === approvalFilter)
        && (statusFilter === 'all' || pass.gatePassStatus === statusFilter)
        && (visitorTypeFilter === 'all' || pass.visitorType === visitorTypeFilter);
    });
  }, [passes, search, approvalFilter, statusFilter, visitorTypeFilter]);

  const counts = useMemo(() => ({
    total: passes.length,
    pending: passes.filter((p) => p.approvalStatus === 'pending').length,
    approved: passes.filter((p) => p.approvalStatus === 'approved').length,
    rejected: passes.filter((p) => p.approvalStatus === 'rejected').length,
    active: passes.filter((p) => p.gatePassStatus === 'active').length,
    expired: passes.filter((p) => p.gatePassStatus === 'expired').length,
  }), [passes]);

  const handleDelete = async (pass) => {
    const confirmed = window.confirm(
      `Permanently delete gate pass ${pass.gatePassId || pass.passcode} for ${pass.visitorName}? This action cannot be undone.`
    );

    if (!confirmed) return;

    setActionLoading(pass._id);
    setError('');
    setSuccess('');

    try {
      await gatePassApiService.deleteGatePass(pass._id);
      setSelectedPass(null);
      setSuccess(`Gate pass for ${pass.visitorName || 'visitor'} deleted successfully.`);
      await loadPasses();
    } catch (err) {
      setError(err.message || 'Unable to delete gate pass.');
    } finally {
      setActionLoading('');
    }
  };

  const selectClass = 'rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm text-slate-600 outline-none focus:border-pink-400 focus:ring-2 focus:ring-pink-100';

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl">
        <div className="mb-7 flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <button type="button" onClick={() => navigate('/dashboard')} className="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-pink-50 hover:text-pink-600" title="Back to dashboard">
              <ArrowLeft size={19} />
            </button>
            <div>
              <h1 className="text-2xl font-extrabold text-slate-900">Gate Pass Management</h1>
              <p className="mt-1 text-sm text-slate-500">Monitor visitor passes and manage society entry records.</p>
            </div>
          </div>

          <button type="button" onClick={loadPasses} disabled={loading} className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-bold text-slate-600 hover:bg-pink-50 hover:text-pink-600 disabled:opacity-50">
            <RefreshCw size={17} className={loading ? 'animate-spin' : ''} />
            Refresh
          </button>
        </div>

        {error && (
          <div className="mb-5 flex items-center justify-between rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
            <span>{error}</span>
            <button type="button" onClick={() => setError('')}><X size={17} /></button>
          </div>
        )}

        {success && (
          <div className="mb-5 flex items-center justify-between rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            <span>{success}</span>
            <button type="button" onClick={() => setSuccess('')}><X size={17} /></button>
          </div>
        )}

        <div className="mb-7 grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          <SummaryCard title="Total Gate Passes" value={counts.total} icon={DoorOpen} color="bg-pink-50 text-pink-600" />
          <SummaryCard title="Pending Approval" value={counts.pending} icon={Clock} color="bg-amber-50 text-amber-600" />
          <SummaryCard title="Approved" value={counts.approved} icon={CheckCircle2} color="bg-emerald-50 text-emerald-600" />
          <SummaryCard title="Rejected" value={counts.rejected} icon={XCircle} color="bg-red-50 text-red-600" />
          <SummaryCard title="Active Passes" value={counts.active} icon={ShieldCheck} color="bg-blue-50 text-blue-600" />
          <SummaryCard title="Expired Passes" value={counts.expired} icon={CalendarDays} color="bg-slate-100 text-slate-600" />
        </div>

        <div className="overflow-hidden rounded-2xl border border-slate-100 bg-white shadow-sm">
          <div className="space-y-4 border-b border-slate-100 p-5">
            <div>
              <h2 className="text-lg font-extrabold text-slate-900">Visitor Passes</h2>
              <p className="mt-1 text-xs text-slate-400">Showing {filteredPasses.length} of {passes.length} records</p>
            </div>

            <div className="grid gap-3 lg:grid-cols-[minmax(220px,1fr)_repeat(3,minmax(140px,180px))]">
              <div className="relative">
                <Search size={18} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search visitor, pass ID, code, flat..." className="w-full rounded-xl border border-slate-200 py-3 pl-10 pr-4 text-sm outline-none focus:border-pink-400 focus:ring-2 focus:ring-pink-100" />
              </div>

              <select value={approvalFilter} onChange={(e) => setApprovalFilter(e.target.value)} className={selectClass}>
                {APPROVAL_FILTERS.map((value) => <option key={value} value={value}>{value === 'all' ? 'All Approval Status' : value.charAt(0).toUpperCase() + value.slice(1)}</option>)}
              </select>

              <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className={selectClass}>
                {STATUS_FILTERS.map((value) => <option key={value} value={value}>{value === 'all' ? 'All Pass Status' : value.charAt(0).toUpperCase() + value.slice(1)}</option>)}
              </select>

              <select value={visitorTypeFilter} onChange={(e) => setVisitorTypeFilter(e.target.value)} className={selectClass}>
                <option value="all">All Visitor Types</option>
                {['guest', 'driver', 'technician', 'worker'].map((value) => (
                  <option key={value} value={value}>{value.charAt(0).toUpperCase() + value.slice(1)}</option>
                ))}
              </select>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full min-w-[1050px] text-left">
              <thead className="bg-slate-50 text-xs uppercase tracking-wider text-slate-500">
                <tr>
                  <th className="px-5 py-4 font-bold">Visitor</th>
                  <th className="px-5 py-4 font-bold">Pass Details</th>
                  <th className="px-5 py-4 font-bold">Flat</th>
                  <th className="px-5 py-4 font-bold">Visit Date</th>
                  <th className="px-5 py-4 font-bold">Approval</th>
                  <th className="px-5 py-4 font-bold">Pass Status</th>
                  <th className="px-5 py-4 text-right font-bold">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {loading ? (
                  <tr><td colSpan="7" className="px-5 py-16 text-center text-sm text-slate-500">
                    <RefreshCw size={22} className="mx-auto mb-3 animate-spin text-pink-500" />
                    Loading gate passes...
                  </td></tr>
                ) : filteredPasses.length === 0 ? (
                  <tr><td colSpan="7" className="px-5 py-16 text-center">
                    <DoorOpen size={34} className="mx-auto mb-3 text-slate-300" />
                    <p className="font-bold text-slate-700">No gate passes found</p>
                    <p className="mt-1 text-sm text-slate-400">Try changing your search or filters.</p>
                  </td></tr>
                ) : filteredPasses.map((pass) => (
                  <tr key={pass._id} className="transition hover:bg-slate-50/70">
                    <td className="px-5 py-4">
                      <p className="font-bold text-slate-800">{pass.visitorName || 'Unknown visitor'}</p>
                      <p className="mt-1 text-xs capitalize text-slate-400">{pass.visitorType || '—'}</p>
                    </td>
                    <td className="px-5 py-4">
                      <p className="font-semibold text-slate-700">{pass.gatePassId || '—'}</p>
                      <p className="mt-1 text-xs text-slate-400">Code: {pass.passcode || '—'}</p>
                    </td>
                    <td className="px-5 py-4 text-sm font-semibold text-slate-600">{getFlatName(pass)}</td>
                    <td className="px-5 py-4 text-sm text-slate-600">{formatDate(pass.visitDate)}</td>
                    <td className="px-5 py-4"><StatusBadge status={pass.approvalStatus} /></td>
                    <td className="px-5 py-4"><StatusBadge status={pass.gatePassStatus} /></td>
                    <td className="px-5 py-4">
                      <div className="flex justify-end gap-2">
                        <button type="button" onClick={() => setSelectedPass(pass)} title="View details" className="rounded-lg border border-slate-200 p-2 text-slate-500 hover:border-pink-200 hover:bg-pink-50 hover:text-pink-600">
                          <Eye size={17} />
                        </button>
                        <button type="button" onClick={() => handleDelete(pass)} disabled={actionLoading === pass._id} title="Permanently delete" className="rounded-lg border border-red-100 p-2 text-red-500 hover:bg-red-50 disabled:opacity-50">
                          {actionLoading === pass._id ? <RefreshCw size={17} className="animate-spin" /> : <Trash2 size={17} />}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {selectedPass && (
        <GatePassDetailsModal
          pass={selectedPass}
          onClose={() => setSelectedPass(null)}
          onDelete={() => handleDelete(selectedPass)}
          deleting={actionLoading === selectedPass._id}
        />
      )}
    </div>
  );
}

export default GatePassesPage;
