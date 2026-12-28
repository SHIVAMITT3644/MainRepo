import apiClient from './api_client';

const flatApiService = {
  async getFlats() {
    const response = await apiClient.get('/flats');
    return response.data?.data ?? [];
  },

  async getFlatById(flatId) {
    const response = await apiClient.get(`/flats/${flatId}`);
    return response.data?.data ?? null;
  },

  async getFlatOwners() {
    const response = await apiClient.get('/users');

    return (response.data?.data ?? []).filter(
      (user) => user.role === 'flatOwner' && user.isActive === true,
    );
  },

  async createFlat(flatData) {
    const response = await apiClient.post('/flats', flatData);
    return response.data;
  },

  async updateFlat(flatId, flatData) {
    const response = await apiClient.patch(`/flats/${flatId}`, flatData);
    return response.data;
  },

  async assignOwner(flatId, ownerId) {
    const response = await apiClient.patch(`/flats/${flatId}/assign`, {
      ownerId,
    });
    return response.data;
  },

  async makeVacant(flatId) {
    const response = await apiClient.patch(`/flats/${flatId}/vacant`);
    return response.data;
  },

  async deleteFlat(flatId) {
    const response = await apiClient.delete(`/flats/${flatId}`);
    return response.data;
  },
};

export default flatApiService;
