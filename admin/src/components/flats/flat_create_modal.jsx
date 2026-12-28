import { useState } from 'react';
import { Layers3, Plus, X } from 'lucide-react';
import flatApiService from '../../services/api/flat_api_service';

const initialSingle = {
  blockNumber: '',
  flatNumber: '',
  bhkType: '2BHK',
};

const initialBulk = {
  blockNumber: '',
  startNumber: '',
  endNumber: '',
  bhkType: '2BHK',
};

function FlatCreateModal({ onClose, onCreated }) {
  const [mode, setMode] = useState('single');
  const [single, setSingle] = useState(initialSingle);
  const [bulk, setBulk] = useState(initialBulk);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [results, setResults] = useState([]);

  const updateSingle = (name, value) => {
    setSingle((previous) => ({ ...previous, [name]: value }));
    setError('');
  };

  const updateBulk = (name, value) => {
    setBulk((previous) => ({ ...previous, [name]: value }));
    setError('');
  };

  const validateBlock = (value) => /^[0-9]{2}$/.test(value);
  const validateFlat = (value) => /^[0-9]{3}$/.test(value);

  const handleSingleSubmit = async (event) => {
    event.preventDefault();
    setError('');

    const payload = {
      blockNumber: single.blockNumber.trim(),
      flatNumber: single.flatNumber.trim(),
      bhkType: single.bhkType,
    };

    if (!validateBlock(payload.blockNumber)) {
      setError('Block number must contain exactly 2 digits.');
      return;
    }

    if (!validateFlat(payload.flatNumber)) {
      setError('Flat number must contain exactly 3 digits.');
      return;
    }

    setSaving(true);

    try {
      await flatApiService.createFlat(payload);
      onCreated('Flat created successfully.');
      onClose();
    } catch (err) {
      setError(
        err.message ||
          'Unable to create flat. Please check the details and try again.',
      );
    } finally {
      setSaving(false);
    }
  };

  const handleBulkSubmit = async (event) => {
    event.preventDefault();
    setError('');
    setResults([]);

    const blockNumber = bulk.blockNumber.trim();
    const start = bulk.startNumber.trim();
    const end = bulk.endNumber.trim();

    if (!validateBlock(blockNumber)) {
      setError('Block number must contain exactly 2 digits.');
      return;
    }

    if (!validateFlat(start) || !validateFlat(end)) {
      setError('Starting and ending flat numbers must contain 3 digits.');
      return;
    }

    const first = Number(start);
    const last = Number(end);

    if (first > last) {
      setError('Starting flat number cannot be greater than ending number.');
      return;
    }

    const total = last - first + 1;

    if (total > 100) {
      setError('You can create a maximum of 100 flats in one batch.');
      return;
    }

    setSaving(true);

    const batchResults = [];

    for (let number = first; number <= last; number += 1) {
      const flatNumber = String(number).padStart(3, '0');

      try {
        await flatApiService.createFlat({
          blockNumber,
          flatNumber,
          bhkType: bulk.bhkType,
        });

        batchResults.push({
          flatNumber,
          status: 'created',
          message: 'Created successfully',
        });
      } catch (err) {
        const duplicate = err.status === 409;

        batchResults.push({
          flatNumber,
          status: duplicate ? 'duplicate' : 'failed',
          message: duplicate
            ? 'Already exists'
            : err.message || 'Creation failed',
        });
      }

      setResults([...batchResults]);
    }

    setSaving(false);

    const createdCount = batchResults.filter(
      (item) => item.status === 'created',
    ).length;

    if (createdCount > 0) {
      onCreated(
        `${createdCount} flat${createdCount === 1 ? '' : 's'} created successfully.`,
      );
    }
  };

  const createdCount = results.filter(
    (item) => item.status === 'created',
  ).length;

  const duplicateCount = results.filter(
    (item) => item.status === 'duplicate',
  ).length;

  const failedCount = results.filter(
    (item) => item.status === 'failed',
  ).length;

  const inputClass =
    'mt-2 w-full rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm text-slate-700 outline-none transition focus:border-pink-300 focus:ring-2 focus:ring-pink-100 disabled:bg-slate-50';

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className="my-auto w-full max-w-xl overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 p-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">
              Create Flats
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              Add one flat or create multiple flats together.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            disabled={saving}
            className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 disabled:opacity-40"
          >
            <X size={20} />
          </button>
        </div>

        <div className="grid grid-cols-2 gap-2 bg-slate-50 p-4">
          <button
            type="button"
            disabled={saving}
            onClick={() => {
              setMode('single');
              setError('');
            }}
            className={`flex items-center justify-center gap-2 rounded-xl px-3 py-3 text-sm font-bold transition ${
              mode === 'single'
                ? 'bg-white text-pink-600 shadow-sm'
                : 'text-slate-500 hover:bg-white/70'
            }`}
          >
            <Plus size={17} />
            Single Flat
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={() => {
              setMode('bulk');
              setError('');
            }}
            className={`flex items-center justify-center gap-2 rounded-xl px-3 py-3 text-sm font-bold transition ${
              mode === 'bulk'
                ? 'bg-white text-pink-600 shadow-sm'
                : 'text-slate-500 hover:bg-white/70'
            }`}
          >
            <Layers3 size={17} />
            Bulk Creation
          </button>
        </div>

        {mode === 'single' ? (
          <form onSubmit={handleSingleSubmit} className="space-y-5 p-5">
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
              <label className="text-sm font-semibold text-slate-600">
                Block Number
                <input
                  value={single.blockNumber}
                  onChange={(event) =>
                    updateSingle('blockNumber', event.target.value.replace(/\D/g, '').slice(0, 2))
                  }
                  placeholder="e.g. 01"
                  inputMode="numeric"
                  maxLength={2}
                  className={inputClass}
                  disabled={saving}
                />
                <span className="mt-1 block text-xs font-normal text-slate-400">
                  Exactly 2 digits
                </span>
              </label>

              <label className="text-sm font-semibold text-slate-600">
                Flat Number
                <input
                  value={single.flatNumber}
                  onChange={(event) =>
                    updateSingle('flatNumber', event.target.value.replace(/\D/g, '').slice(0, 3))
                  }
                  placeholder="e.g. 101"
                  inputMode="numeric"
                  maxLength={3}
                  className={inputClass}
                  disabled={saving}
                />
                <span className="mt-1 block text-xs font-normal text-slate-400">
                  Exactly 3 digits
                </span>
              </label>
            </div>

            <label className="block text-sm font-semibold text-slate-600">
              BHK Configuration
              <select
                value={single.bhkType}
                onChange={(event) =>
                  updateSingle('bhkType', event.target.value)
                }
                className={inputClass}
                disabled={saving}
              >
                {['1BHK', '2BHK', '3BHK', '4BHK'].map((item) => (
                  <option key={item} value={item}>{item}</option>
                ))}
              </select>
            </label>

            {error && (
              <p className="rounded-xl bg-rose-50 p-3 text-sm text-rose-600">
                {error}
              </p>
            )}

            <div className="flex justify-end gap-3 border-t border-slate-100 pt-4">
              <button
                type="button"
                onClick={onClose}
                disabled={saving}
                className="rounded-xl border border-slate-200 px-5 py-2.5 text-sm font-semibold text-slate-600 hover:bg-slate-50"
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={saving}
                className="rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-2.5 text-sm font-bold text-white shadow-md shadow-pink-100 disabled:opacity-60"
              >
                {saving ? 'Creating...' : 'Create Flat'}
              </button>
            </div>
          </form>
        ) : (
          <form onSubmit={handleBulkSubmit} className="space-y-5 p-5">
            <label className="block text-sm font-semibold text-slate-600">
              Block Number
              <input
                value={bulk.blockNumber}
                onChange={(event) =>
                  updateBulk('blockNumber', event.target.value.replace(/\D/g, '').slice(0, 2))
                }
                placeholder="e.g. 01"
                inputMode="numeric"
                maxLength={2}
                className={inputClass}
                disabled={saving}
              />
            </label>

            <div className="grid grid-cols-2 gap-4">
              <label className="text-sm font-semibold text-slate-600">
                Starting Flat
                <input
                  value={bulk.startNumber}
                  onChange={(event) =>
                    updateBulk('startNumber', event.target.value.replace(/\D/g, '').slice(0, 3))
                  }
                  placeholder="101"
                  inputMode="numeric"
                  maxLength={3}
                  className={inputClass}
                  disabled={saving}
                />
              </label>
              <label className="text-sm font-semibold text-slate-600">
                Ending Flat
                <input
                  value={bulk.endNumber}
                  onChange={(event) =>
                    updateBulk('endNumber', event.target.value.replace(/\D/g, '').slice(0, 3))
                  }
                  placeholder="110"
                  inputMode="numeric"
                  maxLength={3}
                  className={inputClass}
                  disabled={saving}
                />
              </label>
            </div>

            <label className="block text-sm font-semibold text-slate-600">
              BHK Configuration
              <select
                value={bulk.bhkType}
                onChange={(event) =>
                  updateBulk('bhkType', event.target.value)
                }
                className={inputClass}
                disabled={saving}
              >
                {['1BHK', '2BHK', '3BHK', '4BHK'].map((item) => (
                  <option key={item} value={item}>{item}</option>
                ))}
              </select>
            </label>

            {error && (
              <p className="rounded-xl bg-rose-50 p-3 text-sm text-rose-600">
                {error}
              </p>
            )}

            {results.length > 0 && (
              <div className="space-y-3 rounded-xl border border-slate-100 p-4">
                <div className="grid grid-cols-3 gap-2 text-center">
                  <div className="rounded-lg bg-emerald-50 p-2">
                    <p className="text-lg font-extrabold text-emerald-700">{createdCount}</p>
                    <p className="text-xs text-emerald-700">Created</p>
                  </div>
                  <div className="rounded-lg bg-amber-50 p-2">
                    <p className="text-lg font-extrabold text-amber-700">{duplicateCount}</p>
                    <p className="text-xs text-amber-700">Duplicates</p>
                  </div>
                  <div className="rounded-lg bg-rose-50 p-2">
                    <p className="text-lg font-extrabold text-rose-700">{failedCount}</p>
                    <p className="text-xs text-rose-700">Failed</p>
                  </div>
                </div>

                <div className="max-h-40 space-y-2 overflow-y-auto">
                  {results.map((item) => (
                    <div
                      key={item.flatNumber}
                      className="flex items-center justify-between gap-3 text-xs"
                    >
                      <span className="font-semibold text-slate-700">
                        Block {bulk.blockNumber} / {item.flatNumber}
                      </span>
                      <span className={
                        item.status === 'created'
                          ? 'text-emerald-600'
                          : item.status === 'duplicate'
                            ? 'text-amber-600'
                            : 'text-rose-600'
                      }>
                        {item.message}
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div className="flex justify-end gap-3 border-t border-slate-100 pt-4">
              <button
                type="button"
                onClick={onClose}
                disabled={saving}
                className="rounded-xl border border-slate-200 px-5 py-2.5 text-sm font-semibold text-slate-600 hover:bg-slate-50"
              >
                {results.length > 0 ? 'Close' : 'Cancel'}
              </button>
              <button
                type="submit"
                disabled={saving}
                className="rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-2.5 text-sm font-bold text-white shadow-md shadow-pink-100 disabled:opacity-60"
              >
                {saving
                  ? 'Creating Flats...'
                  : results.length > 0
                    ? 'Run Again'
                    : 'Create Flats'}
              </button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}

export default FlatCreateModal;
