import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  Building2,
  CalendarDays,
  CheckCircle2,
  Clock3,
  Eye,
  LoaderCircle,
  MessageSquare,
  Phone,
  RefreshCw,
  Search,
  UserRound,
  X,
  XCircle,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';

import supportTicketApiService from '../../services/api/support_ticket_api_service';

const FILTERS = [
  { label: 'All Tickets', value: 'all' },
  { label: 'Pending', value: 'pending' },
  { label: 'Resolved', value: 'resolved' },
  { label: 'Rejected', value: 'rejected' },
];

function getStatus(ticket) {
  return String(ticket?.status || 'pending').toLowerCase();
}

function getFlatName(flat) {
  if (!flat) return 'Unassigned / Legacy Tickets';

  const block = flat.blockNumber ? `Block ${flat.blockNumber}` : '';
  const number = flat.flatNumber ? `Flat ${flat.flatNumber}` : '';

  return [block, number].filter(Boolean).join(' · ') || 'Flat unavailable';
}

function getOwnerName(owner) {
  if (!owner || typeof owner !== 'object') return 'Owner unavailable';

  return (
    owner.name ||
    [owner.firstName, owner.lastName].filter(Boolean).join(' ') ||
    owner.fullName ||
    'Owner unavailable'
  );
}

function formatDate(date) {
  if (!date) return 'Date unavailable';

  const parsed = new Date(date);

  if (Number.isNaN(parsed.getTime())) return 'Date unavailable';

  return parsed.toLocaleString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
}

function getTicketId(ticket) {
  return ticket.ticketId || ticket._id || 'Ticket';
}

function StatusBadge({ status }) {
  const styles = {
    pending: 'bg-amber-50 text-amber-700 ring-amber-200',
    resolved: 'bg-emerald-50 text-emerald-700 ring-emerald-200',
    rejected: 'bg-rose-50 text-rose-700 ring-rose-200',
  };

  const labels = {
    pending: 'Pending',
    resolved: 'Resolved',
    rejected: 'Rejected',
  };

  return (
    <span
      className={`inline-flex items-center rounded-full px-3 py-1 text-xs font-semibold capitalize ring-1 ring-inset ${
        styles[status] || 'bg-slate-100 text-slate-600 ring-slate-200'
      }`}
    >
      {labels[status] || status}
    </span>
  );
}

function StatusActionMenu({ ticket, onStatusUpdate, updatingId }) {
  const [isOpen, setIsOpen] = useState(false);

  if (getStatus(ticket) !== 'pending') return null;

  const isUpdating = updatingId === ticket._id;

  return (
    <div className="relative">
      <button
        type="button"
        disabled={isUpdating}
        onClick={() => setIsOpen((current) => !current)}
        className="inline-flex items-center gap-2 rounded-xl bg-pink-600 px-3 py-2.5 text-sm font-semibold text-white transition hover:bg-pink-700 disabled:cursor-not-allowed disabled:opacity-60"
      >
        {isUpdating && <LoaderCircle size={15} className="animate-spin" />}
        Change Status
      </button>

      {isOpen && !isUpdating && (
        <div className="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-slate-200 bg-white py-1 shadow-xl">
          <button
            type="button"
            onClick={() => {
              setIsOpen(false);
              onStatusUpdate(ticket, 'resolved');
            }}
            className="flex w-full items-center gap-2 px-4 py-3 text-left text-sm font-medium text-emerald-700 transition hover:bg-emerald-50"
          >
            <CheckCircle2 size={16} />
            Resolve
          </button>

          <button
            type="button"
            onClick={() => {
              setIsOpen(false);
              onStatusUpdate(ticket, 'rejected');
            }}
            className="flex w-full items-center gap-2 px-4 py-3 text-left text-sm font-medium text-rose-700 transition hover:bg-rose-50"
          >
            <XCircle size={16} />
            Reject
          </button>
        </div>
      )}
    </div>
  );
}

function TicketDetailsModal({ ticket, onClose, onStatusUpdate, updatingId }) {
  if (!ticket) return null;

  const owner = ticket.userId;
  const flat = ticket.flatId;
  const status = getStatus(ticket);

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4">
      <div className="max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-2xl bg-white shadow-2xl">
        <div className="flex items-start justify-between border-b border-slate-100 p-5 sm:p-6">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-pink-600">
              Support Ticket Details
            </p>
            <h2 className="mt-1 text-xl font-bold text-slate-900">
              {getTicketId(ticket)}
            </h2>
          </div>

          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-500 transition hover:bg-slate-100"
            aria-label="Close details"
          >
            <X size={20} />
          </button>
        </div>

        <div className="space-y-5 p-5 sm:p-6">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h3 className="text-lg font-semibold text-slate-900">
              {ticket.title || 'Untitled ticket'}
            </h3>
            <div className="flex flex-wrap items-center gap-2">
              <StatusBadge status={status} />
              <StatusActionMenu
                ticket={ticket}
                onStatusUpdate={onStatusUpdate}
                updatingId={updatingId}
              />
            </div>
          </div>

          <div className="rounded-xl bg-slate-50 p-4">
            <p className="mb-2 text-xs font-semibold uppercase tracking-wide text-slate-500">
              Description
            </p>
            <p className="whitespace-pre-wrap text-sm leading-6 text-slate-700">
              {ticket.description || 'No description provided.'}
            </p>
          </div>

          <div className="grid gap-4">
            <div className="rounded-xl border border-slate-100 p-4">
              <div className="mb-3 flex items-center gap-2 text-slate-500">
                <CalendarDays size={17} />
                <span className="text-xs font-semibold uppercase tracking-wide">
                  Created
                </span>
              </div>
              <p className="text-sm font-semibold text-slate-900">
                {formatDate(ticket.createdAt)}
              </p>
            </div>
          </div>

          <div className="rounded-xl border border-slate-100 p-4">
            <div className="mb-3 flex items-center gap-2 text-slate-500">
              <UserRound size={17} />
              <span className="text-xs font-semibold uppercase tracking-wide">
                Raised By
              </span>
            </div>

            <p className="font-semibold text-slate-900">{getOwnerName(owner)}</p>

            {owner?.email && (
              <p className="mt-1 break-all text-sm text-slate-600">
                {owner.email}
              </p>
            )}

            {owner?.mobileNumber && (
              <p className="mt-2 flex items-center gap-2 text-sm text-slate-600">
                <Phone size={14} />
                {owner.mobileNumber}
              </p>
            )}

            {owner?.phone && !owner?.mobileNumber && (
              <p className="mt-2 flex items-center gap-2 text-sm text-slate-600">
                <Phone size={14} />
                {owner.phone}
              </p>
            )}
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 border-t border-slate-100 p-5">

          <button
            type="button"
            onClick={onClose}
            className="rounded-xl bg-slate-900 px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-slate-700"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

export default function SupportTicketsPage() {
  const navigate = useNavigate();

  const [tickets, setTickets] = useState([]);
  const [activeFilter, setActiveFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [updatingId, setUpdatingId] = useState(null);
  const [error, setError] = useState('');
  const [selectedTicket, setSelectedTicket] = useState(null);

  const loadTickets = useCallback(async (isRefresh = false) => {
    if (isRefresh) {
      setRefreshing(true);
    } else {
      setLoading(true);
    }

    setError('');

    try {
      const response = await supportTicketApiService.getSupportTickets();
      setTickets(Array.isArray(response) ? response : []);
    } catch (err) {
      setError(
        err?.response?.data?.message ||
          err?.message ||
          'Unable to load support tickets.',
      );
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    loadTickets();
  }, [loadTickets]);

  const counts = useMemo(() => {
    return tickets.reduce(
      (result, ticket) => {
        const status = getStatus(ticket);

        result.total += 1;

        if (status === 'pending') result.pending += 1;
        if (status === 'resolved') result.resolved += 1;
        if (status === 'rejected') result.rejected += 1;

        return result;
      },
      { total: 0, pending: 0, resolved: 0, rejected: 0 },
    );
  }, [tickets]);

  const filteredTickets = useMemo(() => {
    const term = search.trim().toLowerCase();

    return tickets.filter((ticket) => {
      const status = getStatus(ticket);

      if (activeFilter !== 'all' && status !== activeFilter) {
        return false;
      }

      if (!term) return true;

      const owner = ticket.userId || {};
      const flat = ticket.flatId || {};

      const searchable = [
        ticket.ticketId,
        ticket.title,
        ticket.description,
        getOwnerName(owner),
        owner.email,
        owner.mobileNumber,
        owner.phone,
        flat.blockNumber,
        flat.flatNumber,
        getFlatName(flat),
      ]
        .filter(Boolean)
        .join(' ')
        .toLowerCase();

      return searchable.includes(term);
    });
  }, [tickets, activeFilter, search]);

  const groupedTickets = useMemo(() => {
    return filteredTickets.length
      ? [{ key: 'all-tickets', flat: null, tickets: filteredTickets }]
      : [];
  }, [filteredTickets]);

  const handleStatusUpdate = async (ticket, status) => {
    const ticketId = ticket._id;

    if (!ticketId || getStatus(ticket) !== 'pending') return;

    const actionLabel = status === 'resolved' ? 'resolve' : 'reject';
    const confirmed = window.confirm(
      `Are you sure you want to ${actionLabel} this support ticket?`,
    );

    if (!confirmed) return;

    setUpdatingId(ticketId);
    setError('');

    try {
      await supportTicketApiService.updateTicketStatus(ticketId, status);

      setTickets((current) =>
        current.map((item) =>
          item._id === ticketId ? { ...item, status } : item,
        ),
      );

      setSelectedTicket((current) =>
        current?._id === ticketId ? { ...current, status } : current,
      );
    } catch (err) {
      setError(
        err?.response?.data?.message ||
          err?.message ||
          'Unable to update ticket status.',
      );
    } finally {
      setUpdatingId(null);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl space-y-6">
        <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
          <div className="flex items-start gap-3">
            <button
              type="button"
              onClick={() => navigate('/dashboard')}
              className="mt-1 rounded-xl border border-slate-200 bg-white p-2.5 text-slate-600 shadow-sm transition hover:bg-slate-100"
              aria-label="Back to dashboard"
            >
              <ArrowLeft size={19} />
            </button>

            <div>
              <div className="flex items-center gap-2">
                <MessageSquare className="text-pink-600" size={22} />
                <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">
                  Support Tickets
                </h1>
              </div>
              <p className="mt-1 text-sm text-slate-500">
                View and manage support requests raised by flat owners.
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={() => loadTickets(true)}
            disabled={loading || refreshing}
            className="inline-flex items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 shadow-sm transition hover:bg-slate-100 disabled:cursor-not-allowed disabled:opacity-60"
          >
            <RefreshCw
              size={16}
              className={refreshing ? 'animate-spin' : ''}
            />
            Refresh
          </button>
        </div>

        {error && (
          <div className="flex items-start gap-3 rounded-xl border border-rose-200 bg-rose-50 p-4 text-sm text-rose-700">
            <XCircle size={18} className="mt-0.5 shrink-0" />
            <p>{error}</p>
          </div>
        )}

        <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
          <div className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm">
            <p className="text-sm font-medium text-slate-500">Total Tickets</p>
            <p className="mt-2 text-2xl font-bold text-slate-900">
              {counts.total}
            </p>
          </div>

          <div className="rounded-2xl border border-amber-100 bg-white p-4 shadow-sm">
            <div className="flex items-center gap-2 text-amber-600">
              <Clock3 size={17} />
              <p className="text-sm font-medium">Pending</p>
            </div>
            <p className="mt-2 text-2xl font-bold text-slate-900">
              {counts.pending}
            </p>
          </div>

          <div className="rounded-2xl border border-emerald-100 bg-white p-4 shadow-sm">
            <div className="flex items-center gap-2 text-emerald-600">
              <CheckCircle2 size={17} />
              <p className="text-sm font-medium">Resolved</p>
            </div>
            <p className="mt-2 text-2xl font-bold text-slate-900">
              {counts.resolved}
            </p>
          </div>

          <div className="rounded-2xl border border-rose-100 bg-white p-4 shadow-sm">
            <div className="flex items-center gap-2 text-rose-600">
              <XCircle size={17} />
              <p className="text-sm font-medium">Rejected</p>
            </div>
            <p className="mt-2 text-2xl font-bold text-slate-900">
              {counts.rejected}
            </p>
          </div>
        </div>

        <div className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm sm:p-5">
          <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
            <div className="relative w-full lg:max-w-md">
              <Search
                size={18}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                type="text"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search flat, owner, ticket or description..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-3 pl-10 pr-4 text-sm text-slate-700 outline-none transition placeholder:text-slate-400 focus:border-pink-400 focus:bg-white focus:ring-2 focus:ring-pink-100"
              />
            </div>

            <div className="flex flex-wrap gap-2">
              {FILTERS.map((filter) => (
                <button
                  key={filter.value}
                  type="button"
                  onClick={() => setActiveFilter(filter.value)}
                  className={`rounded-xl px-4 py-2.5 text-sm font-semibold transition ${
                    activeFilter === filter.value
                      ? 'bg-pink-600 text-white shadow-sm'
                      : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                  }`}
                >
                  {filter.label}
                </button>
              ))}
            </div>
          </div>
        </div>

        {loading ? (
          <div className="flex min-h-64 items-center justify-center rounded-2xl border border-slate-100 bg-white">
            <div className="flex items-center gap-3 text-sm font-medium text-slate-500">
              <LoaderCircle className="animate-spin text-pink-600" size={22} />
              Loading support tickets...
            </div>
          </div>
        ) : groupedTickets.length === 0 ? (
          <div className="flex min-h-72 flex-col items-center justify-center rounded-2xl border border-slate-100 bg-white px-5 text-center shadow-sm">
            <div className="mb-4 rounded-2xl bg-pink-50 p-4 text-pink-600">
              <MessageSquare size={30} />
            </div>
            <h3 className="text-lg font-bold text-slate-900">
              No support tickets found
            </h3>
            <p className="mt-1 max-w-md text-sm text-slate-500">
              {search || activeFilter !== 'all'
                ? 'Try changing your search or status filter.'
                : 'Support tickets raised by flat owners will appear here.'}
            </p>
          </div>
        ) : (
          <div className="space-y-5">
            {groupedTickets.map((group) => (
              <section
                key={group.key}
                className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm"
              >
                {group.flat && (
                <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 bg-slate-50 px-4 py-4 sm:px-5">
                  <div className="flex items-center gap-3">
                    <div className="rounded-xl bg-pink-50 p-2.5 text-pink-600">
                      <Building2 size={19} />
                    </div>
                    <div>
                      <h2 className="font-bold text-slate-900">
                        {getFlatName(group.flat)}
                      </h2>
                      {group.flat?.bhkType && (
                        <p className="text-xs text-slate-500">
                          {group.flat.bhkType} BHK
                        </p>
                      )}
                    </div>
                  </div>

                  <span className="rounded-full bg-white px-3 py-1 text-xs font-semibold text-slate-600 ring-1 ring-slate-200">
                    {group.tickets.length}{' '}
                    {group.tickets.length === 1 ? 'Ticket' : 'Tickets'}
                  </span>
                </div>

                )}

                <div className="divide-y divide-slate-100">
                  {group.tickets.map((ticket) => {
                    const status = getStatus(ticket);
                    const owner = ticket.userId;
                    const isUpdating = updatingId === ticket._id;

                    return (
                      <article
                        key={ticket._id || ticket.ticketId}
                        className="p-4 sm:p-5"
                      >
                        <div className="flex flex-col justify-between gap-4 xl:flex-row xl:items-start">
                          <div className="min-w-0 flex-1">
                            <div className="flex flex-wrap items-center gap-2">
                              <span className="text-xs font-bold text-pink-600">
                                {getTicketId(ticket)}
                              </span>
                              <StatusBadge status={status} />
                            </div>

                            <h3 className="mt-2 text-base font-bold text-slate-900">
                              {ticket.title || 'Untitled ticket'}
                            </h3>

                            <p className="mt-1 line-clamp-2 text-sm leading-6 text-slate-600">
                              {ticket.description || 'No description provided.'}
                            </p>

                            <div className="mt-3 flex flex-wrap gap-x-5 gap-y-2 text-xs text-slate-500">
                              <span className="inline-flex items-center gap-1.5">
                                <UserRound size={14} />
                                {getOwnerName(owner)}
                              </span>

                              {owner?.email && (
                                <span className="break-all">{owner.email}</span>
                              )}

                              <span className="inline-flex items-center gap-1.5">
                                <CalendarDays size={14} />
                                {formatDate(ticket.createdAt)}
                              </span>
                            </div>
                          </div>

                          <div className="flex flex-wrap items-center gap-2 xl:justify-end">
                            <button
                              type="button"
                              onClick={() => setSelectedTicket(ticket)}
                              className="inline-flex items-center gap-2 rounded-xl border border-slate-200 px-3 py-2.5 text-sm font-semibold text-slate-700 transition hover:bg-slate-50"
                            >
                              <Eye size={16} />
                              View
                            </button>

                            <StatusActionMenu
                              ticket={ticket}
                              onStatusUpdate={handleStatusUpdate}
                              updatingId={updatingId}
                            />
                          </div>
                        </div>
                      </article>
                    );
                  })}
                </div>
              </section>
            ))}
          </div>
        )}
      </div>

      <TicketDetailsModal
        ticket={selectedTicket}
        onClose={() => setSelectedTicket(null)}
        onStatusUpdate={handleStatusUpdate}
        updatingId={updatingId}
      />
    </div>
  );
}
