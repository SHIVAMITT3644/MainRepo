import { useState } from 'react';
import { LoaderCircle, Pencil, X } from 'lucide-react';
import flatApiService from '../../services/api/flat_api_service';

function FlatEditModal({ flat, onClose, onUpdated }) {
  const [form, setForm] = useState({
    blockNumber: flat.blockNumber || '',
    flatNumber: flat.flatNumber || '',
    bhkType: flat.bhkType || '1BHK',
  });
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const updateField = (event) => {
    const { name, value } = event.target;
    setForm((previous) => ({ ...previous, [name]: value }));
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    setError('');

    if (!/^\d{2}$/.test(form.blockNumber)) {
      setError('Block number must contain exactly 2 digits.');
      return;
    }

    if (!/^\d{3}$/.test(form.flatNumber)) {
      setError('Flat number must contain exactly 3 digits.');
      return;
    }

    setSaving(true);

    try {
      await flatApiService.updateFlat(flat._id, form);
      onUpdated('Flat details updated successfully.');
    } catch (err) {
      setError(err.message || 'Unable to update flat details.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-sm">
      <div className="w-full max-w-lg overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-extrabold text-slate-900">Edit Flat</h2>
            <p className="mt-1 text-xs text-slate-400">
              Update flat details and configuration.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            disabled={saving}
            className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 disabled:opacity-50"
            aria-label="Close"
          >
            <X size={20} />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-5 p-6">
          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Block Number
            </label>
            <input
              name="blockNumber"
              value={form.blockNumber}
              onChange={updateField}
              maxLength={2}
              inputMode="numeric"
              required
              className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400"
              placeholder="e.g. 01"
            />
          </div>

          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Flat Number
            </label>
            <input
              name="flatNumber"
              value={form.flatNumber}
              onChange={updateField}
              maxLength={3}
              inputMode="numeric"
              required
              className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400"
              placeholder="e.g. 101"
            />
          </div>

          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              BHK Configuration
            </label>
            <select
              name="bhkType"
              value={form.bhkType}
              onChange={updateField}
              required
              className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm outline-none focus:border-pink-400"
            >
              {['1BHK', '2BHK', '3BHK', '4BHK'].map((type) => (
                <option key={type} value={type}>{type}</option>
              ))}
            </select>
          </div>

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
              className="rounded-xl border border-slate-200 px-5 py-2.5 text-sm font-semibold text-slate-600 hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="inline-flex items-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-2.5 text-sm font-bold text-white disabled:opacity-50"
            >
              {saving ? (
                <LoaderCircle size={16} className="animate-spin" />
              ) : (
                <Pencil size={15} />
              )}
              {saving ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default FlatEditModal;
