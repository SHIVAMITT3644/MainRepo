import apiClient from './api_client';

const userApiService = {
  async getUsers() {
    const response = await apiClient.get('/users');
    return response.data?.data ?? [];
  },

  async getUserById(userId) {
    const response = await apiClient.get(`/users/${userId}`);
    return response.data?.data ?? null;
  },

  async createUser(userData) {
    const response = await apiClient.post('/users', userData);
    return response.data;
  },

  async updateUser(userId, userData) {
    const response = await apiClient.patch(`/users/${userId}`, userData);
    return response.data;
  },

  async deleteUser(userId) {
    const response = await apiClient.delete(`/users/${userId}`);
    return response.data;
  },
};

export default userApiService;
