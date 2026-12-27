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
  Venus,
  Mars,
  User,
  Heart,
  Home,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import familyMemberApiService from '../../services/api/family_member_api_service';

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

function getFlatName(member) {
  const flat = member.flatId;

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

function calculateAge(value) {
  if (!value) return '—';

  const birthDate = new Date(value);

  if (Number.isNaN(birthDate.getTime())) return '—';

  const today = new Date();
  let age = today.getFullYear() - birthDate.getFullYear();

  const birthdayNotReached =
    today.getMonth() < birthDate.getMonth() ||
    (today.getMonth() === birthDate.getMonth() &&
      today.getDate() < birthDate.getDate());

  if (birthdayNotReached) age -= 1;

  return age >= 0 ? `${age} years` : '—';
}

function getGenderLabel(gender) {
  if (!gender) return 'Not specified';

  return gender.charAt(0).toUpperCase() + gender.slice(1);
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

function FamilyMemberDetailsModal({ member, onClose }) {
  const genderIcon =
    member.gender === 'female'
      ? Venus
      : member.gender === 'male'
        ? Mars
        : UserRound;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto max-h-[90vh] w-full max-w-xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              Family Member Details
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              {member.name || 'Family Member'}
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
              {member.relationWithOwner || 'Family Member'}
            </span>
            <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-bold text-slate-600">
              {getGenderLabel(member.gender)}
            </span>
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <DetailItem
              icon={UserRound}
              label="Full Name"
              value={member.name}
            />
            <DetailItem
              icon={Heart}
              label="Relation with Owner"
              value={member.relationWithOwner}
            />
            <DetailItem
              icon={genderIcon}
              label="Gender"
              value={getGenderLabel(member.gender)}
            />
            <DetailItem
              icon={CalendarDays}
              label="Date of Birth"
              value={formatDate(member.dateOfBirth)}
            />
            <DetailItem
              icon={CalendarDays}
              label="Age"
              value={calculateAge(member.dateOfBirth)}
            />
            <DetailItem
              icon={Phone}
              label="Mobile Number"
              value={member.mobileNumber}
            />
            <DetailItem
              icon={Building2}
              label="Flat"
              value={getFlatName(member)}
            />
            <DetailItem
              icon={Home}
              label="BHK Type"
              value={member.flatId?.bhkType}
            />
            <DetailItem
              icon={CalendarDays}
              label="Added On"
              value={formatDate(member.createdAt)}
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

function FamilyMembersPage() {
  const navigate = useNavigate();

  const [members, setMembers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [selectedMember, setSelectedMember] = useState(null);

  const loadFamilyMembers = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await familyMemberApiService.getFamilyMembers();
      setMembers(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load family members.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadFamilyMembers();
  }, [loadFamilyMembers]);

  const counts = useMemo(() => ({
    total: members.length,
    male: members.filter((member) => member.gender === 'male').length,
    female: members.filter((member) => member.gender === 'female').length,
    other: members.filter(
      (member) => member.gender === 'other' || !member.gender,
    ).length,
  }), [members]);

  const filteredMembers = useMemo(() => {
    const query = search.trim().toLowerCase();

    return members.filter((member) => {
      const flat = member.flatId || {};

      const searchableValues = [
        member.name,
        member.relationWithOwner,
        member.gender,
        member.mobileNumber,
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
  }, [members, search]);

  const groupedMembers = useMemo(() => {
    const groups = new Map();

    filteredMembers.forEach((member) => {
      const flat = member.flatId || null;
      const key = flat?._id || 'unassigned';

      if (!groups.has(key)) {
        groups.set(key, {
          flat,
          members: [],
        });
      }

      groups.get(key).members.push(member);
    });

    return Array.from(groups.values()).sort((a, b) => {
      const blockA = String(a.flat?.blockNumber || '');
      const blockB = String(b.flat?.blockNumber || '');

      const blockComparison = blockA.localeCompare(blockB, undefined, {
        numeric: true,
      });

      if (blockComparison !== 0) return blockComparison;

      return String(a.flat?.flatNumber || '').localeCompare(
        String(b.flat?.flatNumber || ''),
        undefined,
        { numeric: true },
      );
    });
  }, [filteredMembers]);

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
                Family Members
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                View family member records across society flats.
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={loadFamilyMembers}
            disabled={loading}
            className="flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-bold text-slate-600 shadow-sm transition hover:bg-slate-100 disabled:opacity-50"
          >
            <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
            Refresh
          </button>
        </div>

        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <SummaryCard
            title="Total Family Members"
            value={counts.total}
            icon={Users}
            color="bg-pink-50 text-pink-600"
          />
          <SummaryCard
            title="Male"
            value={counts.male}
            icon={Mars}
            color="bg-blue-50 text-blue-600"
          />
          <SummaryCard
            title="Female"
            value={counts.female}
            icon={Venus}
            color="bg-purple-50 text-purple-600"
          />
          <SummaryCard
            title="Other / Unspecified"
            value={counts.other}
            icon={User}
            color="bg-orange-50 text-orange-600"
          />
        </div>

        <div className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm">
          <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
            <div>
              <h2 className="text-base font-extrabold text-slate-900">
                Family Member Directory
              </h2>
              <p className="mt-1 text-sm text-slate-500">
                Search and view family members flat-wise.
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
                placeholder="Search name, flat, block or mobile..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-3 pl-11 pr-4 text-sm text-slate-700 outline-none transition placeholder:text-slate-400 focus:border-pink-300 focus:bg-white focus:ring-4 focus:ring-pink-50"
              />
            </div>
          </div>

          <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-slate-100 pt-4">
            <p className="text-sm font-medium text-slate-500">
              Showing{' '}
              <span className="font-extrabold text-slate-800">
                {filteredMembers.length}
              </span>{' '}
              of{' '}
              <span className="font-extrabold text-slate-800">
                {members.length}
              </span>{' '}
              family members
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
              Loading family members...
            </p>
          </div>
        ) : error ? (
          <div className="rounded-2xl border border-red-100 bg-white p-10 text-center shadow-sm">
            <p className="font-bold text-red-600">{error}</p>
            <button
              type="button"
              onClick={loadFamilyMembers}
              className="mt-4 rounded-xl bg-pink-600 px-5 py-2.5 text-sm font-bold text-white hover:bg-pink-700"
            >
              Try Again
            </button>
          </div>
        ) : filteredMembers.length === 0 ? (
          <div className="rounded-2xl border border-slate-100 bg-white p-16 text-center shadow-sm">
            <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-pink-50 text-pink-500">
              <Users size={26} />
            </div>
            <h3 className="mt-4 font-extrabold text-slate-800">
              {members.length === 0
                ? 'No family members found'
                : 'No matching family members'}
            </h3>
            <p className="mt-2 text-sm text-slate-500">
              {members.length === 0
                ? 'Family member records will appear here when available.'
                : 'Try searching with a different name, flat number or mobile number.'}
            </p>
          </div>
        ) : (
          <div className="space-y-5">
            {groupedMembers.map((group) => (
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
                    {group.members.length}{' '}
                    {group.members.length === 1 ? 'Member' : 'Members'}
                  </span>
                </div>

                <div className="divide-y divide-slate-100">
                  {group.members.map((member) => (
                    <div
                      key={member._id}
                      className="flex flex-col gap-4 px-5 py-4 transition hover:bg-slate-50/70 sm:flex-row sm:items-center sm:justify-between"
                    >
                      <div className="flex min-w-0 items-center gap-3">
                        <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-pink-50 text-pink-600">
                          <UserRound size={21} />
                        </div>

                        <div className="min-w-0">
                          <h4 className="truncate font-bold text-slate-800">
                            {member.name || 'Unnamed Member'}
                          </h4>
                          <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-slate-500">
                            <span>{member.relationWithOwner || 'Relation unavailable'}</span>
                            <span>•</span>
                            <span>{getGenderLabel(member.gender)}</span>
                            {member.mobileNumber && (
                              <>
                                <span>•</span>
                                <span className="inline-flex items-center gap-1">
                                  <Phone size={12} />
                                  {member.mobileNumber}
                                </span>
                              </>
                            )}
                          </div>
                        </div>
                      </div>

                      <button
                        type="button"
                        onClick={() => setSelectedMember(member)}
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

      {selectedMember && (
        <FamilyMemberDetailsModal
          member={selectedMember}
          onClose={() => setSelectedMember(null)}
        />
      )}
    </div>
  );
}

export default FamilyMembersPage;
