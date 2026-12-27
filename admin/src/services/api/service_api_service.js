import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const serviceApiService = {
  // Service Categories
  async getServices(societyId) {
    const response = await apiClient.get(API_ENDPOINTS.SERVICES, {
      params: { societyId },
    });
    return response.data?.data ?? [];
  },

  async createService(data) {
    const response = await apiClient.post(API_ENDPOINTS.SERVICES, data);
    return response.data;
  },

  async updateService(id, societyId, data) {
    const response = await apiClient.patch(
      `${API_ENDPOINTS.SERVICES}/${id}`,
      data,
      { params: { societyId } }
    );
    return response.data;
  },

  async deleteService(id, societyId) {
    const response = await apiClient.delete(
      `${API_ENDPOINTS.SERVICES}/${id}`,
      { params: { societyId } }
    );
    return response.data;
  },

  // Service Providers
  async getProviders(societyId) {
    const response = await apiClient.get(
      API_ENDPOINTS.SERVICE_PROVIDERS,
      { params: { societyId } }
    );
    return response.data?.data ?? [];
  },

  async getProviderById(id, societyId) {
    const response = await apiClient.get(
      `${API_ENDPOINTS.SERVICE_PROVIDERS}/${id}`,
      { params: { societyId } }
    );
    return response.data?.data ?? null;
  },

  async createProvider(data) {
    const response = await apiClient.post(
      API_ENDPOINTS.SERVICE_PROVIDERS,
      data
    );
    return response.data;
  },

  async updateProvider(id, societyId, data) {
    const response = await apiClient.patch(
      `${API_ENDPOINTS.SERVICE_PROVIDERS}/${id}`,
      data,
      { params: { societyId } }
    );
    return response.data;
  },

  async deleteProvider(id, societyId) {
    const response = await apiClient.delete(
      `${API_ENDPOINTS.SERVICE_PROVIDERS}/${id}`,
      { params: { societyId } }
    );
    return response.data;
  },
};

export default serviceApiService;
