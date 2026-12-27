import apiClient from '../api/api_client';
import API_ENDPOINTS from '../../constants/api_endpoints';

const authService = {
  async login(credentials) {
    const response = await apiClient.post(
      API_ENDPOINTS.AUTH.LOGIN,
      {
        email: credentials.email.trim().toLowerCase(),
        password: credentials.password,
      },
    );

    const result = response.data?.data;

    if (!result?.accessToken || !result?.user) {
      throw {
        message: 'Invalid login response received from server.',
        status: response.status,
      };
    }

    if (result.user.role !== 'admin') {
      throw {
        message: 'Access denied. Only society administrators can log in.',
        status: 403,
      };
    }

    return {
      accessToken: result.accessToken,
      user: result.user,
    };
  },
};

export default authService;
