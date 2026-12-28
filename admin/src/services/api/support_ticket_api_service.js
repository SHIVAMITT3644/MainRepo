import apiClient from './api_client';

const supportTicketApiService = {
  async getSupportTickets() {
    const response = await apiClient.get('/support-tickets');
    return response.data?.data ?? [];
  },

  async updateTicketStatus(ticketId, status) {
    const response = await apiClient.patch(
      `/support-tickets/${ticketId}/status`,
      { status },
    );

    return response.data?.data ?? null;
  },
};

export default supportTicketApiService;
