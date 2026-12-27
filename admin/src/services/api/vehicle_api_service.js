import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const vehicleApiService = {
  async getVehicles() {
    const response = await apiClient.get(API_ENDPOINTS.VEHICLES);
    return response.data?.data ?? [];
  },
};

export default vehicleApiService;
