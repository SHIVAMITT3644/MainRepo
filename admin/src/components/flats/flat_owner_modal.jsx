import { useEffect, useState } from 'react';
import { LoaderCircle, UserRound, X } from 'lucide-react';
import flatApiService from '../../services/api/flat_api_service';

function FlatOwnerModal({ flat, onClose, onAssigned }) {
  const [owners, setOwners] = useState([]);
  const [selectedOwner, setSelectedOwner] = useState('');
  const [loadingOwners, setLoadingOwners] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    let active = true;

    const loadOwners = async () => {
      setLoadingOwners(true);
      setError('');

      try {
        const [ownerData, flatData] = await Promise.all([
          flatApiService.getFlatOwners(),
          flatApiService.getFlats(),
        ]);

        const assignedOwnerIds = new Set(
          (Array.isArray(flatData) ? flatData : [])
            .map((item) => {
              const owner = item.ownerId;
              return typeof owner === 'object'
                ? owner?._id
                : owner;
            })
            .filter(Boolean)
            .map(String),
        );

        const availableOwners = (
          Array.isArray(ownerData) ? ownerData : []
        ).filter((owner) => !assignedOwnerIds.has(String(owner._id)));

        if (active) {
          setOwners(availableOwners);
        }
      } catch (err) {
        if (active) {
          setError(err.message || 'Unable to load flat owners.');
        }
      } finally {
        if (active) {
          setLoadingOwners(false);
        }
      }
    };

    loadOwners();

    return () => {
      active = false;
    };
  }, []);

  const handleAssign = async (event) => {
    event.preventDefault();

    if (!selectedOwner) {
      setError('Please select a flat owner.');
      return;
    }

    setSaving(true);
    setError('');

    try {
      await flatApiService.assignOwner(flat._id, selectedOwner);
      onAssigned('Flat owner assigned successfully.');
    } catch (err) {
      setError(err.message || 'Unable to assign this flat owner.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-sm">
      <div className="w-full max-w-lg overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              Assign Flat Owner
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              Flat {flat.flatNumber} · Block {flat.blockNumber}
            </p>
          </div>

          <button
            type="button"
            onClick={onClose}
            disabled={saving}
            className="rounded-xl p-2 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700 disabled:opacity-50"
            aria-label="Close"
          >
            <X size={20} />
          </button>
        </div>

        <form onSubmit={handleAssign} className="space-y-5 p-6">
          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Select Flat Owner
            </label>

            {loadingOwners ? (
              <div className="flex items-center gap-2 rounded-xl border border-slate-200 px-4 py-3 text-sm text-slate-400">
                <LoaderCircle size={17} className="animate-spin" />
                Loading active flat owners...
              </div>
            ) : owners.length === 0 ? (
              <div className="rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-700">
                No active Flat Owners are available in this society. Create or
                activate a Flat Owner first.
              </div>
            ) : (
              <select
                value={selectedOwner}
                onChange={(event) => setSelectedOwner(event.target.value)}
                required
                className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-pink-400 focus:ring-2 focus:ring-pink-100"
              >
                <option value="">Choose an owner</option>
                {owners.map((owner) => (
                  <option key={owner._id} value={owner._id}>
                    {owner.name} · {owner.email}
                    {owner.mobileNumber ? ` · ${owner.mobileNumber}` : ''}
                  </option>
                ))}
              </select>
            )}
          </div>

          {selectedOwner && (
            <div className="flex items-center gap-3 rounded-xl bg-pink-50 p-4">
              <div className="flex h-10 w-10 items-center justify-center rounded-full bg-white text-pink-500">
                <UserRound size={20} />
              </div>
              <div>
                <p className="text-xs font-semibold text-pink-500">
                  Selected owner
                </p>
                <p className="mt-0.5 text-sm font-bold text-slate-800">
                  {owners.find((owner) => owner._id === selectedOwner)?.name}
                </p>
              </div>
            </div>
          )}

          {error && (
            <p className="rounded-xl border border-red-200 bg-red-50 p-3 text-sm text-red-600">
              {error}
            </p>
          )}

          <div className="flex justify-end gap-3 border-t border-slate-100 pt-5">
            <button
              type="button"
              onClick={onClose}
              disabled={saving}
              className="rounded-xl border border-slate-200 px-5 py-2.5 text-sm font-semibold text-slate-600 transition hover:bg-slate-50 disabled:opacity-50"
            >
              Cancel
            </button>

            <button
              type="submit"
              disabled={saving || loadingOwners || owners.length === 0}
              className="inline-flex items-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-2.5 text-sm font-bold text-white shadow-md shadow-pink-100 transition hover:shadow-lg disabled:cursor-not-allowed disabled:opacity-50"
            >
              {saving && <LoaderCircle size={16} className="animate-spin" />}
              {saving ? 'Assigning...' : 'Assign Owner'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default FlatOwnerModal;
