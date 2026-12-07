class AppRoutes {
  static const String home = '/home';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String users = '/users';
  static const String roles = '/roles';
  static const String courts = '/courts';
  static const String bookings = '/bookings';
  static const String findMatch = '/find-match';
  static const String matchHistory = '/match-history';
  static const String profile = '/profile';
  static const String bookCourt = '/book-court';
  static const String leaderboard = '/leaderboard';

  static String homeForRole(String roleId) => switch (roleId) {
    'admin' => users,
    'host' => courts,
    _ => home,
  };
}
