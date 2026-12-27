import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  CarFront,
  Bike,
  Search,
  RefreshCw,
  X,
  Hash,
  Building2,
  UserRound,
  Phone,
  Palette,
  CalendarDays,
  Filter,
  ChevronDown,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import vehicleApiService from '../../services/api/vehicle_api_service';

const VEHICLE_FILTERS = [
  { label: 'All Vehicles', value: 'all' },
  { label: '2 Wheelers', value: '2-wheeler' },
  { label: '4 Wheelers', value: '4-wheeler' },
];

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

function getVehicleCategory(type) {
  if (type === 'Car') return '4-wheeler';
  if (type === 'Bike' || type === 'Scooter') return '2-wheeler';
  return 'other';
}

function getFlatName(vehicle) {
  const flat = vehicle.flatId;

  if (!flat) return 'Flat unavailable';

  const block = flat.blockNumber ? `Block ${flat.blockNumber}` : '';
  const number = flat.flatNumber ? `Flat ${flat.flatNumber}` : '';

  return [block, number].filter(Boolean).join(' · ') || '—';
}

function getOwnerName(vehicle) {
  return vehicle.flatId?.ownerId?.name || 'Owner unavailable';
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

function VehicleDetailsModal({ vehicle, onClose }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto max-h-[90vh] w-full max-w-xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              Vehicle Details
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              {vehicle.vehicleNumber || 'Vehicle'}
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
              {vehicle.vehicleType || 'Vehicle'}
            </span>
            <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-bold text-slate-600">
              {vehicle.vehicleNumber || '—'}
            </span>
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <DetailItem
              icon={Hash}
              label="Vehicle Number"
              value={vehicle.vehicleNumber}
            />
            <DetailItem
              icon={CarFront}
              label="Vehicle Type"
              value={vehicle.vehicleType}
            />
            <DetailItem
              icon={CarFront}
              label="Brand"
              value={vehicle.brand}
            />
            <DetailItem
              icon={CarFront}
              label="Model"
              value={vehicle.model}
            />
            <DetailItem
              icon={Palette}
              label="Colour"
              value={vehicle.colour}
            />
            <DetailItem
              icon={Building2}
              label="Flat"
              value={getFlatName(vehicle)}
            />
            <DetailItem
              icon={UserRound}
              label="Owner"
              value={getOwnerName(vehicle)}
            />
            <DetailItem
              icon={Phone}
              label="Owner Contact"
              value={vehicle.flatId?.ownerId?.mobileNumber}
            />
            <DetailItem
              icon={CalendarDays}
              label="Registered On"
              value={formatDate(vehicle.createdAt)}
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

function VehiclesPage() {
  const navigate = useNavigate();

  const [vehicles, setVehicles] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [vehicleFilter, setVehicleFilter] = useState('all');
  const [selectedVehicle, setSelectedVehicle] = useState(null);

  const loadVehicles = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await vehicleApiService.getVehicles();
      setVehicles(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.message || 'Unable to load vehicles.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadVehicles();
  }, [loadVehicles]);

  const counts = useMemo(() => ({
    total: vehicles.length,
    twoWheeler: vehicles.filter(
      (vehicle) => getVehicleCategory(vehicle.vehicleType) === '2-wheeler',
    ).length,
    fourWheeler: vehicles.filter(
      (vehicle) => getVehicleCategory(vehicle.vehicleType) === '4-wheeler',
    ).length,
  }), [vehicles]);

  const filteredVehicles = useMemo(() => {
    const query = search.trim().toLowerCase();

    return vehicles.filter((vehicle) => {
      const flat = vehicle.flatId || {};
      const owner = flat.ownerId || {};

      const matchesSearch = !query || [
        vehicle.vehicleNumber,
        vehicle.vehicleType,
        vehicle.brand,
        vehicle.model,
        flat.blockNumber,
        flat.flatNumber,
        owner.name,
        owner.mobileNumber,
      ].some((value) =>
        String(value || '').toLowerCase().includes(query),
      );

      const matchesFilter =
        vehicleFilter === 'all' ||
        getVehicleCategory(vehicle.vehicleType) === vehicleFilter;

      return matchesSearch && matchesFilter;
    });
  }, [vehicles, search, vehicleFilter]);

  const groupedVehicles = useMemo(() => {
    const groups = new Map();

    filteredVehicles.forEach((vehicle) => {
      const flatId = vehicle.flatId?._id || 'unassigned';
      const key = String(flatId);

      if (!groups.has(key)) {
        groups.set(key, {
          flat: vehicle.flatId,
          vehicles: [],
        });
      }

      groups.get(key).vehicles.push(vehicle);
    });

    return Array.from(groups.values()).sort((a, b) => {
      const blockA = String(a.flat?.blockNumber || '');
      const blockB = String(b.flat?.blockNumber || '');

      const blockCompare = blockA.localeCompare(blockB, undefined, {
        numeric: true,
      });

      if (blockCompare !== 0) return blockCompare;

      return String(a.flat?.flatNumber || '').localeCompare(
        String(b.flat?.flatNumber || ''),
        undefined,
        { numeric: true },
      );
    });
  }, [filteredVehicles]);

  const selectClass =
    'rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm font-semibold text-slate-600 outline-none focus:border-pink-400 focus:ring-2 focus:ring-pink-100';

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl">
        <div className="mb-7 flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => navigate('/dashboard')}
              className="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-pink-50 hover:text-pink-600"
              title="Back to dashboard"
            >
              <ArrowLeft size={19} />
            </button>

            <div>
              <h1 className="text-2xl font-extrabold text-slate-900">
                Vehicle Management
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                View society vehicles and their flat-wise registration details.
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={loadVehicles}
            disabled={loading}
            className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-bold text-slate-600 hover:bg-pink-50 hover:text-pink-600 disabled:opacity-50"
          >
            <RefreshCw
              size={17}
              className={loading ? 'animate-spin' : ''}
            />
            Refresh
          </button>
        </div>

        {error && (
          <div className="mb-6 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-red-100 bg-red-50 p-4 text-sm text-red-600">
            <span>{error}</span>
            <button
              type="button"
              onClick={loadVehicles}
              className="font-bold underline"
            >
              Retry
            </button>
          </div>
        )}

        <div className="mb-7 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <SummaryCard
            title="Total Vehicles"
            value={loading ? '—' : counts.total}
            icon={CarFront}
            color="bg-pink-50 text-pink-600"
          />
          <SummaryCard
            title="2 Wheelers"
            value={loading ? '—' : counts.twoWheeler}
            icon={Bike}
            color="bg-orange-50 text-orange-600"
          />
          <SummaryCard
            title="4 Wheelers"
            value={loading ? '—' : counts.fourWheeler}
            icon={CarFront}
            color="bg-blue-50 text-blue-600"
          />
        </div>

        <div className="mb-6 rounded-2xl border border-slate-100 bg-white p-4 shadow-sm sm:p-5">
          <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
            <div className="relative w-full lg:max-w-md">
              <Search
                size={18}
                className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                type="text"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search vehicle number, flat, block or owner..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-3 pl-11 pr-4 text-sm outline-none transition focus:border-pink-400 focus:bg-white focus:ring-2 focus:ring-pink-100"
              />
            </div>

            <div className="flex flex-wrap items-center gap-2">
              <Filter size={17} className="text-slate-400" />

              {VEHICLE_FILTERS.map((filter) => (
                <button
                  key={filter.value}
                  type="button"
                  onClick={() => setVehicleFilter(filter.value)}
                  className={`rounded-xl px-4 py-3 text-xs font-bold transition ${
                    vehicleFilter === filter.value
                      ? 'bg-gradient-to-r from-pink-500 to-orange-400 text-white shadow-md shadow-pink-100'
                      : 'border border-slate-200 bg-white text-slate-600 hover:border-pink-200 hover:text-pink-600'
                  }`}
                >
                  {filter.label}
                </button>
              ))}
            </div>
          </div>

          <div className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t border-slate-100 pt-4">
            <p className="text-sm text-slate-500">
              Showing{' '}
              <span className="font-bold text-slate-800">
                {loading ? '—' : filteredVehicles.length}
              </span>{' '}
              of{' '}
              <span className="font-bold text-slate-800">
                {loading ? '—' : vehicles.length}
              </span>{' '}
              vehicles
            </p>

            <button
              type="button"
              onClick={() => {
                setSearch('');
                setVehicleFilter('all');
              }}
              className="text-xs font-bold text-pink-600 hover:text-pink-700"
            >
              Clear filters
            </button>
          </div>
        </div>

        {loading ? (
          <div className="rounded-2xl border border-slate-100 bg-white py-20 text-center shadow-sm">
            <RefreshCw
              size={30}
              className="mx-auto animate-spin text-pink-500"
            />
            <p className="mt-4 text-sm font-semibold text-slate-500">
              Loading vehicles...
            </p>
          </div>
        ) : filteredVehicles.length === 0 ? (
          <div className="rounded-2xl border border-slate-100 bg-white px-5 py-16 text-center shadow-sm">
            <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-2xl bg-pink-50 text-pink-500">
              <CarFront size={30} />
            </div>
            <h3 className="mt-4 text-lg font-extrabold text-slate-800">
              {vehicles.length === 0
                ? 'No vehicles registered'
                : 'No matching vehicles'}
            </h3>
            <p className="mt-2 text-sm text-slate-400">
              {vehicles.length === 0
                ? 'Vehicles registered by residents will appear here.'
                : 'Try another vehicle number, flat number or vehicle type.'}
            </p>
          </div>
        ) : (
          <div className="space-y-5">
            {groupedVehicles.map((group) => (
              <section
                key={group.flat?._id || 'unassigned'}
                className="overflow-hidden rounded-2xl border border-slate-100 bg-white shadow-sm"
              >
                <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 bg-slate-50 px-5 py-4">
                  <div className="flex items-center gap-3">
                    <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-pink-50 text-pink-600">
                      <Building2 size={19} />
                    </div>
                    <div>
                      <h2 className="text-sm font-extrabold text-slate-800">
                        {getFlatName({ flatId: group.flat })}
                      </h2>
                      <p className="mt-1 text-xs text-slate-400">
                        {group.flat?.ownerId?.name || 'Owner unavailable'}
                        {group.flat?.ownerId?.mobileNumber
                          ? ` · ${group.flat.ownerId.mobileNumber}`
                          : ''}
                      </p>
                    </div>
                  </div>

                  <span className="rounded-full bg-white px-3 py-1.5 text-xs font-bold text-slate-600 ring-1 ring-slate-200">
                    {group.vehicles.length}{' '}
                    {group.vehicles.length === 1 ? 'Vehicle' : 'Vehicles'}
                  </span>
                </div>

                <div className="divide-y divide-slate-100">
                  {group.vehicles.map((vehicle) => (
                    <div
                      key={vehicle._id}
                      className="flex flex-col gap-4 px-5 py-4 transition hover:bg-pink-50/30 sm:flex-row sm:items-center sm:justify-between"
                    >
                      <div className="flex min-w-0 items-center gap-4">
                        <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-slate-100 text-slate-600">
                          {getVehicleCategory(vehicle.vehicleType) === '2-wheeler'
                            ? <Bike size={23} />
                            : <CarFront size={23} />}
                        </div>

                        <div className="min-w-0">
                          <div className="flex flex-wrap items-center gap-2">
                            <p className="font-extrabold text-slate-800">
                              {vehicle.vehicleNumber || 'Number unavailable'}
                            </p>
                            <span className="rounded-full bg-slate-100 px-2.5 py-1 text-[10px] font-bold text-slate-500">
                              {vehicle.vehicleType || 'Vehicle'}
                            </span>
                          </div>

                          <p className="mt-1 text-sm text-slate-500">
                            {[vehicle.brand, vehicle.model]
                              .filter(Boolean)
                              .join(' ') || 'Model unavailable'}
                            {vehicle.colour ? ` · ${vehicle.colour}` : ''}
                          </p>
                        </div>
                      </div>

                      <button
                        type="button"
                        onClick={() => setSelectedVehicle(vehicle)}
                        className="rounded-xl border border-pink-100 px-4 py-2.5 text-xs font-bold text-pink-600 transition hover:bg-pink-50"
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

      {selectedVehicle && (
        <VehicleDetailsModal
          vehicle={selectedVehicle}
          onClose={() => setSelectedVehicle(null)}
        />
      )}
    </div>
  );
}

export default VehiclesPage;
