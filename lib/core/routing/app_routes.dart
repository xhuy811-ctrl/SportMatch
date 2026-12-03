class AppRoutes {
  static const String home = '/home';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String admin = '/admin';
  static const String adminRoles = '/admin/roles';
  static const String hostCourts = '/host/courts';
  static const String hostBookings = '/host/bookings';
  static const String findMatch = '/find-match';
  static const String matchHistory = '/match-history';
  static const String profile = '/profile';
  static const String bookCourt = '/book-court';
  static const String leaderboard = '/leaderboard';

  static String homeForRole(String roleId) => switch (roleId) {
    'admin' => admin,
    'host' => hostCourts,
    _ => home,
  };
}
