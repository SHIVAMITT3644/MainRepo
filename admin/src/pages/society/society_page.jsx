import { useCallback, useEffect, useState } from 'react';
import {
  ArrowLeft,
  Building2,
  CalendarDays,
  CheckCircle2,
  Edit3,
  FileText,
  LoaderCircle,
  MapPin,
  RefreshCw,
  Save,
  X,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/auth_context';
import apiClient from '../../services/api/api_client';

const initialForm = {
  name: '',
  address: '',
  city: '',
  pincode: '',
  registrationNumber: '',
};

function DetailCard({ icon: Icon, label, value }) {
  return (
    <div className="rounded-xl border border-slate-100 bg-slate-50/70 p-5">
      <div className="flex items-center gap-3">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-pink-50 text-pink-500">
          <Icon size={19} />
        </div>
        <p className="text-xs font-semibold uppercase tracking-wide text-slate-400">
          {label}
        </p>
      </div>
      <p className="mt-4 break-words text-sm font-bold text-slate-800">
        {value || 'Not available'}
      </p>
    </div>
  );
}

function SocietyPage() {
  const { user } = useAuth();
  const navigate = useNavigate();

  const [society, setSociety] = useState(null);
  const [form, setForm] = useState(initialForm);
  const [editing, setEditing] = useState(false);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const loadSociety = useCallback(async () => {
    if (!user?.societyId) {
      setError('Society information is missing from your admin account.');
      setLoading(false);
      return;
    }

    setLoading(true);
    setError('');

    try {
      const response = await apiClient.get(`/societies/${user.societyId}`);
      const data = response.data?.data;

      if (!data) {
        throw new Error('Society information was not returned by the server.');
      }

      setSociety(data);
      setForm({
        name: data.name || '',
        address: data.address || '',
        city: data.city || '',
        pincode: data.pincode || '',
        registrationNumber: data.registrationNumber || '',
      });
    } catch (err) {
      setError(err.message || 'Unable to load society information.');
    } finally {
      setLoading(false);
    }
  }, [user?.societyId]);

  useEffect(() => {
    loadSociety();
  }, [loadSociety]);

  const handleChange = (event) => {
    const { name, value } = event.target;
    setForm((previous) => ({ ...previous, [name]: value }));
    setError('');
    setSuccess('');
  };

  const handleCancel = () => {
    setForm({
      name: society?.name || '',
      address: society?.address || '',
      city: society?.city || '',
      pincode: society?.pincode || '',
      registrationNumber: society?.registrationNumber || '',
    });
    setEditing(false);
    setError('');
  };

  const handleSave = async (event) => {
    event.preventDefault();
    setError('');
    setSuccess('');

    const payload = {
      name: form.name.trim(),
      address: form.address.trim(),
      city: form.city.trim(),
      pincode: form.pincode.trim(),
      registrationNumber: form.registrationNumber.trim(),
    };

    const namePattern = /^[\p{L}][\p{L}\p{N}\s.'’&()-]*$/u;
    const cityPattern = /^[\p{L}][\p{L}\p{N}\s.'’&()-]*$/u;

    if (
      payload.name.length < 3 ||
      payload.name.length > 100 ||
      !namePattern.test(payload.name) ||
      (payload.name.match(/\p{L}/gu) || []).length < 2
    ) {
      setError(
        'Society name must be 3 to 100 characters, start with a letter, and contain at least 2 letters.'
      );
      return;
    }

    if (payload.address.length < 5 || payload.address.length > 250) {
      setError('Address must contain 5 to 250 characters.');
      return;
    }

    if (
      payload.city.length < 2 ||
      payload.city.length > 100 ||
      !cityPattern.test(payload.city) ||
      (payload.city.match(/\p{L}/gu) || []).length < 2
    ) {
      setError(
        'City must be 2 to 100 characters, start with a letter, and contain at least 2 letters.'
      );
      return;
    }

    if (!/^[0-9]{6}$/.test(payload.pincode)) {
      setError('Pincode must contain exactly 6 digits.');
      return;
    }

    if (
      payload.registrationNumber.length < 3 ||
      payload.registrationNumber.length > 50
    ) {
      setError('Registration number must contain 3 to 50 characters.');
      return;
    }

    setSaving(true);

    try {
      const response = await apiClient.patch(
        `/societies/${user.societyId}`,
        payload,
      );

      const updatedSociety = response.data?.data;

      if (!updatedSociety) {
        throw new Error('Updated society information was not returned.');
      }

      setSociety(updatedSociety);
      setForm({
        name: updatedSociety.name || '',
        address: updatedSociety.address || '',
        city: updatedSociety.city || '',
        pincode: updatedSociety.pincode || '',
        registrationNumber: updatedSociety.registrationNumber || '',
      });
      setEditing(false);
      setSuccess(response.data?.message || 'Society updated successfully.');
    } catch (err) {
      setError(err.message || 'Unable to update society information.');
    } finally {
      setSaving(false);
    }
  };

  const fields = [
    { name: 'name', label: 'Society Name', placeholder: 'Enter society name', maxLength: 100 },
    { name: 'address', label: 'Full Address', placeholder: 'Enter complete society address', maxLength: 250 },
    { name: 'city', label: 'City', placeholder: 'Enter city', maxLength: 100 },
    { name: 'pincode', label: 'Pincode', placeholder: '6-digit pincode', maxLength: 6 },
    { name: 'registrationNumber', label: 'Registration Number', placeholder: 'Enter registration number', maxLength: 50 },
  ];

  return (
    <div className="min-h-screen bg-[#f7f8fc]">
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
            <h1 className="text-lg font-bold text-slate-900">Society Management</h1>
            <p className="text-xs text-slate-400">View and manage your society details</p>
          </div>
        </div>

        <button
          type="button"
          onClick={loadSociety}
          disabled={loading}
          className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm font-semibold text-slate-600 hover:border-pink-200 hover:text-pink-600 disabled:opacity-50"
        >
          <RefreshCw size={15} className={loading ? 'animate-spin' : ''} />
          <span className="hidden sm:inline">Refresh</span>
        </button>
      </header>

      <main className="mx-auto max-w-5xl space-y-6 p-4 sm:p-7">
        <section className="overflow-hidden rounded-2xl bg-gradient-to-r from-pink-500 to-orange-400 p-6 text-white shadow-lg shadow-pink-100 sm:p-8">
          <div className="flex flex-wrap items-center justify-between gap-5">
            <div>
              <p className="text-sm font-medium text-white/80">Society Profile</p>
              <h2 className="mt-2 text-2xl font-extrabold sm:text-3xl">
                {society?.name || 'Society Details'}
              </h2>
              <p className="mt-2 text-sm text-white/80">
                Manage the registered information of your society.
              </p>
            </div>
            <div className="flex h-16 w-16 items-center justify-center rounded-2xl bg-white/20">
              <Building2 size={34} />
            </div>
          </div>
        </section>

        {error && (
          <div className="rounded-xl border border-rose-200 bg-rose-50 p-4 text-sm font-medium text-rose-600">
            {error}
          </div>
        )}

        {success && (
          <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 p-4 text-sm font-medium text-emerald-700">
            <CheckCircle2 size={18} />
            {success}
          </div>
        )}

        {loading ? (
          <div className="flex min-h-64 items-center justify-center rounded-2xl bg-white">
            <LoaderCircle size={30} className="animate-spin text-pink-500" />
          </div>
        ) : society ? (
          <section className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm sm:p-7">
            <div className="flex flex-wrap items-center justify-between gap-4 border-b border-slate-100 pb-5">
              <div>
                <h3 className="text-lg font-bold text-slate-900">Society Information</h3>
                <p className="mt-1 text-xs text-slate-400">
                  {editing ? 'Update the information and save your changes.' : 'Your registered society details.'}
                </p>
              </div>

              {!editing ? (
                <button
                  type="button"
                  onClick={() => {
                    setEditing(true);
                    setSuccess('');
                  }}
                  className="inline-flex items-center gap-2 rounded-xl bg-pink-500 px-4 py-2.5 text-sm font-bold text-white shadow-md shadow-pink-100 transition hover:bg-pink-600"
                >
                  <Edit3 size={16} />
                  Edit Details
                </button>
              ) : (
                <button
                  type="button"
                  onClick={handleCancel}
                  disabled={saving}
                  className="inline-flex items-center gap-2 rounded-xl border border-slate-200 px-4 py-2.5 text-sm font-semibold text-slate-600 hover:bg-slate-50 disabled:opacity-50"
                >
                  <X size={16} />
                  Cancel
                </button>
              )}
            </div>

            {editing ? (
              <form onSubmit={handleSave} className="mt-6 space-y-5">
                <div className="grid gap-5 sm:grid-cols-2">
                  {fields.map((field) => (
                    <div key={field.name} className={field.name === 'address' ? 'sm:col-span-2' : ''}>
                      <label htmlFor={field.name} className="mb-2 block text-sm font-semibold text-slate-700">
                        {field.label}
                      </label>
                      <input
                        id={field.name}
                        name={field.name}
                        type="text"
                        value={form[field.name]}
                        onChange={handleChange}
                        placeholder={field.placeholder}
                        maxLength={field.maxLength}
                        required
                        className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-800 outline-none transition placeholder:text-slate-400 focus:border-pink-400 focus:ring-4 focus:ring-pink-50"
                      />
                    </div>
                  ))}
                </div>

                <div className="flex justify-end border-t border-slate-100 pt-5">
                  <button
                    type="submit"
                    disabled={saving}
                    className="inline-flex items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-6 py-3 text-sm font-bold text-white shadow-md shadow-pink-100 transition hover:brightness-105 disabled:cursor-not-allowed disabled:opacity-60"
                  >
                    {saving ? <LoaderCircle size={17} className="animate-spin" /> : <Save size={17} />}
                    {saving ? 'Saving...' : 'Save Changes'}
                  </button>
                </div>
              </form>
            ) : (
              <div className="mt-6 grid gap-4 sm:grid-cols-2">
                <DetailCard icon={Building2} label="Society Name" value={society.name} />
                <DetailCard icon={MapPin} label="City" value={society.city} />
                <div className="sm:col-span-2">
                  <DetailCard icon={MapPin} label="Complete Address" value={society.address} />
                </div>
                <DetailCard icon={MapPin} label="Pincode" value={society.pincode} />
                <DetailCard icon={FileText} label="Registration Number" value={society.registrationNumber} />
                <DetailCard
                  icon={CalendarDays}
                  label="Registered On"
                  value={society.createdAt ? new Date(society.createdAt).toLocaleDateString(undefined, { day: 'numeric', month: 'long', year: 'numeric' }) : 'Not available'}
                />
                <DetailCard
                  icon={CalendarDays}
                  label="Last Updated"
                  value={society.updatedAt ? new Date(society.updatedAt).toLocaleDateString(undefined, { day: 'numeric', month: 'long', year: 'numeric' }) : 'Not available'}
                />
              </div>
            )}
          </section>
        ) : (
          <div className="rounded-2xl border border-slate-100 bg-white p-8 text-center text-sm text-slate-500">
            Society information could not be loaded.
          </div>
        )}
      </main>
    </div>
  );
}

export default SocietyPage;
