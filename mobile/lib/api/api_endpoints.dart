class ApiEndpoints {
  ApiEndpoints._();

  // Base URL
  static const String baseUrl = 'http://10.211.213.186:3000/api/v1';

  // Authentication
  static const String login = '/auth/login';

  // Society
  static const String societies = '/societies';

  // Announcements
  static const String announcements = '/announcements';

  // Flats
  static const String flats = '/flats';

  // Family Members
  static const String familyMembers = '/family-members';

  // Vehicles
  static const String vehicles = '/vehicles';

  // Domestic Staff
  static const String domesticStaff = '/domestic-staff';

  // Staff Attendance
  static const String staffAttendance = '/staff-attendance';

  // Support Tickets
  static const String supportTickets = '/support-tickets';
  static const String mySupportTickets = '/support-tickets/my-tickets';

  // Gate Passes
  static const String gatePasses = '/gate-passes';
  static const String myGatePasses = '/gate-passes/my-passes';
  static const String pendingGatePassApprovals = '/gate-passes/pending-approvals';

    // Deliveries
  static const String deliveries = '/deliveries';
  static const String myDeliveries = '/deliveries/my-deliveries';

  // Services
  static const String services = '/services';
  static const String serviceProviders = '/service-providers';
}
