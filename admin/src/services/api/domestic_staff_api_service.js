import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const domesticStaffApiService = {
  async getDomesticStaff() {
    const response = await apiClient.get(API_ENDPOINTS.DOMESTIC_STAFF);
    return response.data?.data ?? [];
  },
};

export default domesticStaffApiService;
