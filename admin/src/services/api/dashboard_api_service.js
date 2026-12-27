import apiClient from './api_client';

const dashboardApiService = {
  async getSociety(societyId) {
    const response = await apiClient.get(`/societies/${societyId}`);
    return response.data?.data ?? null;
  },

  async getFlats() {
    const response = await apiClient.get('/flats');
    return response.data?.data ?? [];
  },

  async getUsers() {
    const response = await apiClient.get('/users');
    return response.data?.data ?? [];
  },

  async getAnnouncements(societyId) {
    const response = await apiClient.get('/announcements', {
      params: { societyId },
    });

    return response.data?.data ?? [];
  },

  async getDashboardData(societyId) {
    const [society, flats, users, announcements] = await Promise.all([
      this.getSociety(societyId),
      this.getFlats(),
      this.getUsers(),
      this.getAnnouncements(societyId),
    ]);

    const flatOwners = users.filter((user) => user.role === 'flatOwner');
    const guards = users.filter((user) => user.role === 'guard');

    const activeAnnouncements = announcements.filter(
      (announcement) => announcement.status === 'active',
    );

    return {
      society,
      flats,
      users,
      flatOwners,
      guards,
      totalFlats: flats.length,
      occupiedFlats: flats.filter((flat) => flat.status === 'occupied').length,
      vacantFlats: flats.filter((flat) => flat.status === 'vacant').length,
      totalFlatOwners: flatOwners.length,
      totalGuards: guards.length,
      activeAnnouncements,
    };
  },
};

export default dashboardApiService;
