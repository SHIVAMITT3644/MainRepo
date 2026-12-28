import apiClient from './api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const familyMemberApiService = {
  async getFamilyMembers() {
    const response = await apiClient.get(API_ENDPOINTS.FAMILY_MEMBERS);
    return response.data?.data ?? [];
  },
};

export default familyMemberApiService;
