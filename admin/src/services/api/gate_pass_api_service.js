import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const gatePassApiService = {
  async getGatePasses() {
    const response = await apiClient.get(API_ENDPOINTS.GATE_PASSES);
    return response.data?.data ?? [];
  },

  async deleteGatePass(gatePassId) {
    const response = await apiClient.delete(
      `${API_ENDPOINTS.GATE_PASSES}/${gatePassId}`
    );
    return response.data;
  },
};

export default gatePassApiService;
