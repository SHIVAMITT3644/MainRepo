import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  BriefcaseBusiness,
  CheckCircle2,
  Edit3,
  IndianRupee,
  Layers3,
  Plus,
  RefreshCw,
  Search,
  Star,
  Trash2,
  Users,
  Wrench,
  X,
} from 'lucide-react';

import { useAuth } from '../../context/auth_context';
import serviceApiService from '../../services/api/service_api_service';
import flatApiService from '../../services/api/flat_api_service';

const emptyCategory = { name: '', description: '' };

const emptyProvider = {
  personName: '',
  contactNumber: '',
  services: [
    {
      serviceId: '',
      serviceTitle: '',
      serviceDescription: '',
      basePrice: '',
    },
  ],
};

const getId = (value) => {
  if (!value) return '';
  return typeof value === 'object' ? value._id ?? value.id ?? '' : value;
};

const formatDate = (value) => {
  if (!value) return '—';
  return new Date(value).toLocaleDateString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
  });
};

const formatPrice = (value) =>
  `₹${Number(value || 0).toLocaleString('en-IN')}`;

const getReviewCount = (provider) =>
  Array.isArray(provider.ratings)
    ? provider.ratings.length
    : Number(provider.numberOfReviews ?? 0);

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

function Modal({ title, subtitle, onClose, children, size = 'max-w-xl' }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-slate-950/50 p-4">
      <div className={`my-auto w-full ${size} rounded-2xl bg-white shadow-2xl`}>
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5">
          <div>
            <h2 className="text-lg font-bold text-slate-800">{title}</h2>
            <p className="mt-1 text-sm text-slate-500">{subtitle}</p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-400 hover:bg-slate-100 hover:text-slate-700"
          >
            <X size={20} />
          </button>
        </div>
        {children}
      </div>
    </div>
  );
}

function CategoryModal({ category, onClose, onSave, saving }) {
  const [form, setForm] = useState(() => ({
    ...emptyCategory,
    name: category?.name ?? '',
    description: category?.description ?? '',
  }));
  const [error, setError] = useState('');

  const submit = async (event) => {
    event.preventDefault();

    if (form.name.trim().length < 2) {
      setError('Category name must contain at least 2 characters.');
      return;
    }

    setError('');
    await onSave({
      name: form.name.trim(),
      description: form.description.trim(),
    });
  };

  return (
    <Modal
      title={category ? 'Edit Service Category' : 'Add Service Category'}
      subtitle="Organise the services available in your society."
      onClose={onClose}
    >
      <form onSubmit={submit} className="space-y-5 p-6">
        {error && (
          <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
            {error}
          </div>
        )}

        <div>
          <label className="mb-2 block text-sm font-semibold text-slate-700">
            Category Name *
          </label>
          <input
            value={form.name}
            onChange={(e) => setForm((p) => ({ ...p, name: e.target.value }))}
            maxLength={50}
            placeholder="e.g. Plumbing"
            className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400 focus:ring-2 focus:ring-pink-100"
          />
          <p className="mt-1 text-right text-xs text-slate-400">
            {form.name.length}/50
          </p>
        </div>

        <div>
          <label className="mb-2 block text-sm font-semibold text-slate-700">
            Description
          </label>
          <textarea
            value={form.description}
            onChange={(e) =>
              setForm((p) => ({ ...p, description: e.target.value }))
            }
            maxLength={150}
            rows={3}
            placeholder="Describe this service category..."
            className="w-full resize-y rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400"
          />
          <p className="mt-1 text-right text-xs text-slate-400">
            {form.description.length}/150
          </p>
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
            className="rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-3 text-sm font-semibold text-white shadow-md shadow-pink-100 disabled:opacity-60"
          >
            {saving ? 'Saving...' : category ? 'Save Changes' : 'Create Category'}
          </button>
        </div>
      </form>
    </Modal>
  );
}

function ProviderModal({ provider, categories, initialCategoryId, onClose, onSave, saving }) {
  const [form, setForm] = useState(() => ({
    ...emptyProvider,
    personName: provider?.personName ?? '',
    contactNumber: provider?.contactNumber ?? '',
    services: provider?.services?.length
      ? provider.services.map((item) => ({
          serviceId: getId(item.serviceId),
          serviceTitle: item.serviceTitle ?? '',
          serviceDescription: item.serviceDescription ?? '',
          basePrice: item.basePrice ?? '',
        }))
      : [{
          ...emptyProvider.services[0],
          serviceId: initialCategoryId ?? '',
        }],
  }));

  const [error, setError] = useState('');

  const updateProviderField = (field, value) => {
    setForm((current) => ({ ...current, [field]: value }));
  };

  const updateService = (index, field, value) => {
    setForm((current) => ({
      ...current,
      services: current.services.map((item, i) =>
        i === index ? { ...item, [field]: value } : item
      ),
    }));
  };

  const addService = () => {
    setForm((current) => ({
      ...current,
      services: [
        ...current.services,
        { ...emptyProvider.services[0] },
      ],
    }));
  };

  const removeService = (index) => {
    setForm((current) => ({
      ...current,
      services: current.services.filter((_, i) => i !== index),
    }));
  };

  const submit = async (event) => {
    event.preventDefault();

    if (form.personName.trim().length < 2) {
      setError('Provider name must contain at least 2 characters.');
      return;
    }

    if (!/^\d{10,15}$/.test(form.contactNumber.trim())) {
      setError('Enter a valid contact number containing 10–15 digits.');
      return;
    }

    if (!form.services.length) {
      setError('Add at least one service.');
      return;
    }

    for (let i = 0; i < form.services.length; i += 1) {
      const item = form.services[i];

      if (!item.serviceId) {
        setError(`Select a category for service ${i + 1}.`);
        return;
      }

      if (!item.serviceTitle.trim()) {
        setError(`Enter a title for service ${i + 1}.`);
        return;
      }

      if (!item.serviceDescription.trim()) {
        setError(`Enter a description for service ${i + 1}.`);
        return;
      }

      if (item.serviceDescription.trim().split(/\s+/).length > 20) {
        setError(`Service ${i + 1} description cannot exceed 20 words.`);
        return;
      }

      if (
        item.basePrice === '' ||
        !Number.isFinite(Number(item.basePrice)) ||
        Number(item.basePrice) < 0
      ) {
        setError(`Enter a valid base price for service ${i + 1}.`);
        return;
      }
    }

    setError('');

    await onSave({
      personName: form.personName.trim(),
      contactNumber: form.contactNumber.trim(),
      services: form.services.map((item) => ({
        serviceId: item.serviceId,
        serviceTitle: item.serviceTitle.trim(),
        serviceDescription: item.serviceDescription.trim(),
        basePrice: Number(item.basePrice),
      })),
    });
  };

  return (
    <Modal
      title={provider ? 'Edit Service Provider' : 'Add Service Provider'}
      subtitle="Add provider details and the services they offer."
      onClose={onClose}
      size="max-w-3xl"
    >
      <form onSubmit={submit} className="space-y-5 p-6">
        {error && (
          <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
            {error}
          </div>
        )}

        <div className="grid gap-4 sm:grid-cols-2">
          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Provider Name *
            </label>
            <input
              value={form.personName}
              onChange={(e) => updateProviderField('personName', e.target.value)}
              maxLength={100}
              placeholder="Enter provider name"
              className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400"
            />
          </div>

          <div>
            <label className="mb-2 block text-sm font-semibold text-slate-700">
              Contact Number *
            </label>
            <input
              type="tel"
              value={form.contactNumber}
              onChange={(e) =>
                updateProviderField(
                  'contactNumber',
                  e.target.value.replace(/\D/g, '').slice(0, 15)
                )
              }
              maxLength={15}
              placeholder="10–15 digit mobile number"
              className="w-full rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-pink-400"
            />
          </div>
        </div>

        <div className="border-t border-slate-100 pt-5">
          <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="font-bold text-slate-800">Services Offered</h3>
              <p className="mt-1 text-xs text-slate-500">
                Add one or more services for this provider.
              </p>
            </div>
            <button
              type="button"
              onClick={addService}
              className="inline-flex items-center gap-2 rounded-xl border border-pink-200 px-3 py-2 text-sm font-semibold text-pink-600 hover:bg-pink-50"
            >
              <Plus size={16} />
              Add Service
            </button>
          </div>

          {categories.length === 0 && (
            <div className="mb-4 rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm text-amber-700">
              Create a service category before adding a provider.
            </div>
          )}

          <div className="space-y-4">
            {form.services.map((item, index) => (
              <div
                key={index}
                className="rounded-xl border border-slate-200 bg-slate-50/70 p-4"
              >
                <div className="mb-4 flex items-center justify-between">
                  <p className="text-sm font-bold text-slate-700">
                    Service {index + 1}
                  </p>
                  {form.services.length > 1 && (
                    <button
                      type="button"
                      onClick={() => removeService(index)}
                      className="rounded-lg p-2 text-rose-500 hover:bg-rose-50"
                      title="Remove service"
                    >
                      <Trash2 size={16} />
                    </button>
                  )}
                </div>

                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label className="mb-2 block text-xs font-semibold text-slate-600">
                      Category *
                    </label>
                    <select
                      value={item.serviceId}
                      onChange={(e) =>
                        updateService(index, 'serviceId', e.target.value)
                      }
                      className="w-full rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm outline-none focus:border-pink-400"
                    >
                      <option value="">Select category</option>
                      {categories
                        .filter(
                          (category) =>
                            !form.services.some(
                              (service, serviceIndex) =>
                                serviceIndex !== index &&
                                service.serviceId === category._id
                            )
                        )
                        .map((category) => (
                          <option key={category._id} value={category._id}>
                            {category.name}
                          </option>
                        ))}
                    </select>
                  </div>

                  <div>
                    <label className="mb-2 block text-xs font-semibold text-slate-600">
                      Service Title *
                    </label>
                    <input
                      value={item.serviceTitle}
                      onChange={(e) =>
                        updateService(index, 'serviceTitle', e.target.value)
                      }
                      maxLength={100}
                      placeholder="e.g. Bathroom pipe repair"
                      className="w-full rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm outline-none focus:border-pink-400"
                    />
                  </div>

                  <div className="sm:col-span-2">
                    <label className="mb-2 block text-xs font-semibold text-slate-600">
                      Description * (maximum 20 words)
                    </label>
                    <textarea
                      value={item.serviceDescription}
                      onChange={(e) =>
                        updateService(
                          index,
                          'serviceDescription',
                          e.target.value
                        )
                      }
                      rows={2}
                      placeholder="Describe the service..."
                      className="w-full resize-y rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm outline-none focus:border-pink-400"
                    />
                    <p className="mt-1 text-right text-xs text-slate-400">
                      {(item.serviceDescription.match(/\S+/g) || []).length}
                      /20 words
                    </p>
                  </div>

                  <div>
                    <label className="mb-2 block text-xs font-semibold text-slate-600">
                      Base Price (₹) *
                    </label>
                    <input
                      type="number"
                      min="0"
                      step="0.01"
                      value={item.basePrice}
                      onChange={(e) =>
                        updateService(index, 'basePrice', e.target.value)
                      }
                      placeholder="Enter base price"
                      className="w-full rounded-xl border border-slate-200 bg-white px-3 py-3 text-sm outline-none focus:border-pink-400"
                    />
                  </div>
                </div>
              </div>
            ))}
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
            disabled={saving || categories.length === 0}
            className="rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-5 py-3 text-sm font-semibold text-white shadow-md shadow-pink-100 disabled:opacity-60"
          >
            {saving ? 'Saving...' : provider ? 'Save Changes' : 'Add Provider'}
          </button>
        </div>
      </form>
    </Modal>
  );
}

function ProviderDetailsModal({ provider, categories, flats, onClose }) {
  const categoryMap = useMemo(
    () => new Map(categories.map((item) => [String(item._id), item.name])),
    [categories]
  );

  const flatMap = useMemo(
    () => new Map(flats.map((flat) => [String(flat._id), flat])),
    [flats]
  );

  const reviews = Array.isArray(provider.ratings) ? provider.ratings : [];

  return (
    <Modal
      title="Provider Details"
      subtitle="Provider information and resident feedback."
      onClose={onClose}
      size="max-w-3xl"
    >
      <div className="space-y-6 p-6">
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="rounded-xl bg-slate-50 p-4">
            <p className="text-xs font-semibold uppercase tracking-wide text-slate-400">
              Provider Name
            </p>
            <p className="mt-2 font-bold text-slate-800">
              {provider.personName}
            </p>
          </div>
          <div className="rounded-xl bg-slate-50 p-4">
            <p className="text-xs font-semibold uppercase tracking-wide text-slate-400">
              Contact Number
            </p>
            <p className="mt-2 font-bold text-slate-800">
              {provider.contactNumber}
            </p>
          </div>
        </div>

        <div>
          <h3 className="mb-3 font-bold text-slate-800">Services Offered</h3>
          <div className="space-y-3">
            {(provider.services ?? []).map((item, index) => (
              <div
                key={`${getId(item.serviceId)}-${index}`}
                className="rounded-xl border border-slate-200 p-4"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <p className="font-semibold text-slate-800">
                      {item.serviceTitle}
                    </p>
                    <p className="mt-1 text-xs font-medium text-pink-600">
                      {categoryMap.get(String(getId(item.serviceId))) ??
                        'Category unavailable'}
                    </p>
                  </div>
                  <p className="font-bold text-slate-800">
                    {formatPrice(item.basePrice)}
                  </p>
                </div>
                <p className="mt-3 text-sm text-slate-500">
                  {item.serviceDescription}
                </p>
              </div>
            ))}
          </div>
        </div>

        <div className="rounded-xl border border-amber-100 bg-amber-50/70 p-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p className="text-sm font-semibold text-slate-700">
                Overall Rating
              </p>
              <div className="mt-2 flex items-center gap-2">
                <Star size={19} className="fill-amber-400 text-amber-400" />
                <span className="text-xl font-bold text-slate-800">
                  {Number(provider.overallRating ?? 0).toFixed(2)}
                </span>
                <span className="text-sm text-slate-500">
                  ({getReviewCount(provider)} reviews)
                </span>
              </div>
            </div>
          </div>
        </div>

        <div>
          <h3 className="mb-3 font-bold text-slate-800">
            Resident Reviews ({reviews.length})
          </h3>
          {reviews.length ? (
            <div className="max-h-80 space-y-3 overflow-y-auto">
              {reviews.map((rating, index) => {
                const flat = flatMap.get(String(getId(rating.flatId)));

                return (
                  <div
                    key={`${getId(rating.flatId)}-${index}`}
                    className="rounded-xl border border-slate-200 p-4"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div className="flex items-center gap-2">
                        <Star
                          size={15}
                          className="fill-amber-400 text-amber-400"
                        />
                        <span className="text-sm font-bold text-slate-700">
                          {rating.rating}/5
                        </span>
                      </div>
                      <span className="text-xs text-slate-400">
                        {formatDate(rating.createdAt)}
                      </span>
                    </div>

                    <p className="mt-2 text-xs font-semibold text-pink-600">
                      {flat
                        ? `Block ${flat.blockNumber} · Flat ${flat.flatNumber}`
                        : 'Flat details unavailable'}
                    </p>

                    {rating.review?.trim() && (
                      <p className="mt-2 text-sm text-slate-600">
                        {rating.review}
                      </p>
                    )}
                  </div>
                );
              })}
            </div>
          ) : (
            <div className="rounded-xl border border-dashed border-slate-200 py-8 text-center text-sm text-slate-400">
              No resident reviews yet.
            </div>
          )}
        </div>

        <div className="flex justify-end border-t border-slate-100 pt-5">
          <button
            type="button"
            onClick={onClose}
            className="rounded-xl border border-slate-200 px-5 py-3 text-sm font-semibold text-slate-600 hover:bg-slate-50"
          >
            Close
          </button>
        </div>
      </div>
    </Modal>
  );
}

function ServicesPage() {
  const { user } = useAuth();
  const societyId = user?.societyId;

  const [selectedCategory, setSelectedCategory] = useState(null);
  const [categories, setCategories] = useState([]);
  const [providers, setProviders] = useState([]);
  const [flats, setFlats] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [search, setSearch] = useState('');
  const [categoryModal, setCategoryModal] = useState(null);
  const [providerModal, setProviderModal] = useState(null);
  const [selectedProvider, setSelectedProvider] = useState(null);

  const loadData = useCallback(async () => {
    if (!societyId) {
      setError('Society information is missing from your account.');
      setLoading(false);
      return;
    }

    setLoading(true);
    setError('');

    try {
      const [categoryData, providerData, flatData] = await Promise.all([
        serviceApiService.getServices(societyId),
        serviceApiService.getProviders(societyId),
        flatApiService.getFlats(),
      ]);

      setCategories(categoryData);
      setProviders(providerData);
      setFlats(flatData);
    } catch (err) {
      setError(err.message || 'Unable to load service management data.');
    } finally {
      setLoading(false);
    }
  }, [societyId]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useEffect(() => {
    if (!success) return undefined;
    const timeout = setTimeout(() => setSuccess(''), 3500);
    return () => clearTimeout(timeout);
  }, [success]);

  const categoryMap = useMemo(
    () => new Map(categories.map((item) => [String(item._id), item.name])),
    [categories]
  );

  const filteredCategories = useMemo(() => {
    const query = search.trim().toLowerCase();
    if (!query) return categories;

    return categories.filter(
      (item) =>
        item.name?.toLowerCase().includes(query) ||
        item.description?.toLowerCase().includes(query)
    );
  }, [categories, search]);

  const filteredProviders = useMemo(() => {
    if (!selectedCategory) return [];

    const query = search.trim().toLowerCase();
    const categoryId = String(selectedCategory._id);

    return providers.filter((provider) => {
      const matchingService = (provider.services ?? []).find(
        (item) => String(getId(item.serviceId)) === categoryId
      );

      if (!matchingService) return false;
      if (!query) return true;

      return (
        provider.personName?.toLowerCase().includes(query) ||
        provider.contactNumber?.toLowerCase().includes(query) ||
        matchingService.serviceTitle?.toLowerCase().includes(query) ||
        matchingService.serviceDescription?.toLowerCase().includes(query)
      );
    });
  }, [providers, selectedCategory, search]);

  const handleCategorySave = async (data) => {
    setSaving(true);
    setError('');

    try {
      if (categoryModal?._id) {
        await serviceApiService.updateService(
          categoryModal._id,
          societyId,
          data
        );
        setSuccess('Service category updated successfully.');
      } else {
        await serviceApiService.createService({
          ...data,
          societyId,
        });
        setSuccess('Service category created successfully.');
      }

      setCategoryModal(null);
      await loadData();
    } catch (err) {
      setError(err.message || 'Unable to save service category.');
    } finally {
      setSaving(false);
    }
  };

  const handleProviderSave = async (data) => {
    setSaving(true);
    setError('');

    try {
      if (providerModal?._id) {
        await serviceApiService.updateProvider(
          providerModal._id,
          societyId,
          data
        );
        setSuccess('Service provider updated successfully.');
      } else {
        await serviceApiService.createProvider({
          ...data,
          societyId,
        });
        setSuccess('Service provider created successfully.');
      }

      setProviderModal(null);
      await loadData();
    } catch (err) {
      setError(err.message || 'Unable to save service provider.');
    } finally {
      setSaving(false);
    }
  };

  const handleCategoryDelete = async (category) => {
    const confirmed = window.confirm(
      `Delete the "${category.name}" category? This action cannot be undone.`
    );

    if (!confirmed) return;

    setError('');

    try {
      await serviceApiService.deleteService(category._id, societyId);
      setSuccess('Service category deleted successfully.');
      await loadData();
    } catch (err) {
      setError(err.message || 'Unable to delete service category.');
    }
  };

  const handleProviderDelete = async (provider) => {
    const confirmed = window.confirm(
      `Delete service provider "${provider.personName}"? This action cannot be undone.`
    );

    if (!confirmed) return;

    setError('');

    try {
      await serviceApiService.deleteProvider(provider._id, societyId);
      setSuccess('Service provider deleted successfully.');
      await loadData();
    } catch (err) {
      setError(err.message || 'Unable to delete service provider.');
    }
  };



  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <div className="flex items-center gap-2">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-pink-50 text-pink-600">
              <Wrench size={22} />
            </div>
            <div>
              <h1 className="text-2xl font-bold text-slate-800">
                Service Management
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                Manage society service categories and providers.
              </p>
            </div>
          </div>
        </div>

        <button
          type="button"
          onClick={loadData}
          disabled={loading}
          className="inline-flex items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-semibold text-slate-600 shadow-sm hover:bg-slate-50 disabled:opacity-60"
        >
          <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
          Refresh
        </button>
      </div>

      {error && (
        <div className="flex items-start justify-between gap-3 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
          <span>{error}</span>
          <button
            type="button"
            onClick={() => setError('')}
            className="shrink-0 rounded p-1 hover:bg-red-100"
          >
            <X size={16} />
          </button>
        </div>
      )}

      {success && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
          <CheckCircle2 size={17} />
          {success}
        </div>
      )}

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        <SummaryCard
          title="Service Categories"
          value={categories.length}
          icon={Layers3}
          color="bg-pink-50 text-pink-600"
        />
        <SummaryCard
          title="Service Providers"
          value={providers.length}
          icon={Users}
          color="bg-orange-50 text-orange-600"
        />
        <SummaryCard
          title="Total Resident Reviews"
          value={providers.reduce(
            (total, provider) => total + getReviewCount(provider),
            0
          )}
          icon={Star}
          color="bg-amber-50 text-amber-600"
        />
      </div>

      <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
        <div className="flex flex-col gap-4 border-b border-slate-100 p-5 sm:flex-row sm:items-center sm:justify-between">
          <div>
            {selectedCategory ? (
              <div>
                <button
                  type="button"
                  onClick={() => {
                    setSelectedCategory(null);
                    setSearch('');
                  }}
                  className="mb-2 text-sm font-semibold text-pink-600 hover:text-pink-700"
                >
                  ← Back to categories
                </button>
                <h2 className="text-lg font-bold text-slate-800">
                  {selectedCategory.name}
                </h2>
                <p className="mt-1 text-sm text-slate-500">
                  {selectedCategory.description || 'Providers assigned to this category.'}
                </p>
              </div>
            ) : (
              <div>
                <h2 className="text-lg font-bold text-slate-800">
                  Service Categories
                </h2>
                <p className="mt-1 text-sm text-slate-500">
                  Select a category to view its service providers.
                </p>
              </div>
            )}
          </div>

          <div className="flex flex-col gap-3 sm:flex-row">
            <div className="relative min-w-0 sm:w-64">
              <Search
                size={17}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400"
              />
              <input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder={
                  selectedCategory ? 'Search providers...' : 'Search categories...'
                }
                className="w-full rounded-xl border border-slate-200 py-2.5 pl-10 pr-4 text-sm outline-none focus:border-pink-400"
              />
            </div>

            <button
              type="button"
              onClick={() =>
                selectedCategory
                  ? setProviderModal({})
                  : setCategoryModal({})
              }
              className="inline-flex items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-pink-500 to-orange-400 px-4 py-2.5 text-sm font-semibold text-white shadow-md shadow-pink-100"
            >
              <Plus size={17} />
              {selectedCategory ? 'Add Provider' : 'Add Category'}
            </button>
          </div>
        </div>

        {loading ? (
          <div className="flex flex-col items-center justify-center py-20">
            <RefreshCw size={28} className="animate-spin text-pink-500" />
            <p className="mt-3 text-sm text-slate-500">
              Loading service management...
            </p>
          </div>
        ) : !selectedCategory ? (
          filteredCategories.length ? (
            <div className="grid gap-4 p-5 sm:grid-cols-2 xl:grid-cols-3">
              {filteredCategories.map((category) => {
                const providerCount = providers.filter((provider) =>
                  (provider.services ?? []).some(
                    (item) => String(getId(item.serviceId)) === String(category._id)
                  )
                ).length;

                return (
                  <div
                    key={category._id}
                    role="button"
                    tabIndex={0}
                    onClick={() => {
                      setSelectedCategory(category);
                      setSearch('');
                    }}
                    onKeyDown={(event) => {
                      if (event.key === 'Enter' || event.key === ' ') {
                        event.preventDefault();
                        setSelectedCategory(category);
                        setSearch('');
                      }
                    }}
                    className="group cursor-pointer rounded-2xl border border-slate-200 p-5 transition hover:border-pink-300 hover:bg-pink-50/30 hover:shadow-md"
                  >
                    <div className="flex items-start justify-between gap-3">
                      <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-pink-50 text-pink-600">
                        <BriefcaseBusiness size={22} />
                      </div>
                      <div className="flex gap-1">
                        <button
                          type="button"
                          onClick={(event) => {
                            event.stopPropagation();
                            setCategoryModal(category);
                          }}
                          title="Edit category"
                          className="rounded-lg p-2 text-slate-400 hover:bg-white hover:text-pink-600"
                        >
                          <Edit3 size={16} />
                        </button>
                        <button
                          type="button"
                          onClick={(event) => {
                            event.stopPropagation();
                            handleCategoryDelete(category);
                          }}
                          title="Delete category"
                          className="rounded-lg p-2 text-slate-400 hover:bg-white hover:text-rose-600"
                        >
                          <Trash2 size={16} />
                        </button>
                      </div>
                    </div>

                    <h3 className="mt-4 font-bold text-slate-800 group-hover:text-pink-600">
                      {category.name}
                    </h3>
                    <p className="mt-1 min-h-10 text-sm text-slate-500">
                      {category.description || 'No description available.'}
                    </p>
                    <div className="mt-4 flex items-center justify-between border-t border-slate-100 pt-3">
                      <span className="text-xs font-medium text-slate-500">
                        {providerCount} {providerCount === 1 ? 'Provider' : 'Providers'}
                      </span>
                      <span className="text-sm font-semibold text-pink-600">
                        View providers →
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          ) : (
            <div className="px-6 py-16 text-center">
              <Layers3 size={34} className="mx-auto text-slate-300" />
              <h3 className="mt-4 font-bold text-slate-700">
                {search ? 'No matching categories' : 'No service categories yet'}
              </h3>
              <p className="mt-1 text-sm text-slate-400">
                {search
                  ? 'Try another search term.'
                  : 'Create categories such as Plumbing, Electrical or Cleaning.'}
              </p>
            </div>
          )
        ) : filteredProviders.length ? (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[850px] text-left">
              <thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
                <tr>
                  <th className="px-6 py-4 font-semibold">Provider</th>
                  <th className="px-6 py-4 font-semibold">Service Details</th>
                  <th className="px-6 py-4 font-semibold">Base Price</th>
                  <th className="px-6 py-4 font-semibold">Rating</th>
                  <th className="px-6 py-4 font-semibold">Reviews</th>
                  <th className="px-6 py-4 text-right font-semibold">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredProviders.map((provider) => {
                  const matchingService = (provider.services ?? []).find(
                    (item) => String(getId(item.serviceId)) === String(selectedCategory._id)
                  );

                  return (
                    <tr key={provider._id} className="hover:bg-slate-50/70">
                      <td className="px-6 py-4">
                        <button
                          type="button"
                          onClick={() => setSelectedProvider(provider)}
                          className="text-left"
                        >
                          <p className="font-semibold text-slate-800 hover:text-pink-600">
                            {provider.personName}
                          </p>
                          <p className="mt-1 text-xs text-slate-500">
                            {provider.contactNumber}
                          </p>
                        </button>
                      </td>
                      <td className="max-w-sm px-6 py-4">
                        <p className="font-semibold text-slate-700">
                          {matchingService?.serviceTitle || selectedCategory.name}
                        </p>
                        <p className="mt-1 text-sm text-slate-500">
                          {matchingService?.serviceDescription || 'No description'}
                        </p>
                      </td>
                      <td className="px-6 py-4 text-sm font-semibold text-slate-700">
                        {formatPrice(matchingService?.basePrice)}
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-1.5">
                          <Star size={15} className="fill-amber-400 text-amber-400" />
                          <span className="text-sm font-semibold text-slate-700">
                            {Number(provider.overallRating ?? 0).toFixed(2)}
                          </span>
                        </div>
                      </td>
                      <td className="px-6 py-4 text-sm text-slate-600">
                        {provider.numberOfReviews ?? 0}
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex justify-end gap-2">
                          <button
                            type="button"
                            onClick={() => setSelectedProvider(provider)}
                            title="View details and reviews"
                            className="rounded-lg px-2.5 py-2 text-xs font-semibold text-slate-500 hover:bg-slate-100"
                          >
                            Details
                          </button>
                          <button
                            type="button"
                            onClick={() => setProviderModal(provider)}
                            title="Edit provider"
                            className="rounded-lg p-2 text-slate-500 hover:bg-pink-50 hover:text-pink-600"
                          >
                            <Edit3 size={17} />
                          </button>
                          <button
                            type="button"
                            onClick={() => handleProviderDelete(provider)}
                            title="Delete provider"
                            className="rounded-lg p-2 text-slate-500 hover:bg-rose-50 hover:text-rose-600"
                          >
                            <Trash2 size={17} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="px-6 py-16 text-center">
            <Users size={34} className="mx-auto text-slate-300" />
            <h3 className="mt-4 font-bold text-slate-700">
              {search ? 'No matching providers' : 'No providers in this category'}
            </h3>
            <p className="mt-1 text-sm text-slate-400">
              {search
                ? 'Try another search term.'
                : `No service providers have been assigned to ${selectedCategory.name} yet.`}
            </p>
          </div>
        )}
      </div>

      {categoryModal !== null && (
        <CategoryModal
          category={categoryModal?._id ? categoryModal : null}
          onClose={() => setCategoryModal(null)}
          onSave={handleCategorySave}
          saving={saving}
        />
      )}

      {providerModal !== null && (
        <ProviderModal
          provider={providerModal?._id ? providerModal : null}
          categories={categories}
          initialCategoryId={selectedCategory?._id ?? ''}
          onClose={() => setProviderModal(null)}
          onSave={handleProviderSave}
          saving={saving}
        />
      )}

      {selectedProvider && (
        <ProviderDetailsModal
          provider={selectedProvider}
          categories={categories}
          flats={flats}
          onClose={() => setSelectedProvider(null)}
        />
      )}
    </div>
  );
}

export default ServicesPage;
