import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const announcementApiService = {
  async getAnnouncements(societyId, status) {
    const response = await apiClient.get(API_ENDPOINTS.ANNOUNCEMENTS, {
      params: { societyId, ...(status ? { status } : {}) },
    });

    return response.data?.data ?? [];
  },

  async getAnnouncementById(id, societyId) {
    const response = await apiClient.get(
      `${API_ENDPOINTS.ANNOUNCEMENTS}/${id}`,
      { params: { societyId } }
    );

    return response.data?.data ?? null;
  },

  async createAnnouncement(data) {
    const response = await apiClient.post(
      API_ENDPOINTS.ANNOUNCEMENTS,
      data
    );

    return response.data;
  },

  async updateAnnouncement(id, societyId, data) {
    const response = await apiClient.patch(
      `${API_ENDPOINTS.ANNOUNCEMENTS}/${id}`,
      data,
      { params: { societyId } }
    );

    return response.data;
  },

  async deleteAnnouncement(id, societyId) {
    const response = await apiClient.delete(
      `${API_ENDPOINTS.ANNOUNCEMENTS}/${id}`,
      { params: { societyId } }
    );

    return response.data;
  },
};

export default announcementApiService;
