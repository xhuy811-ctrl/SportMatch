import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../presentation/bottom_navigation/sportmatch_bottom_nav.dart';
import '../presentation/widgets/sportmatch_header.dart';
import '../../features/court_booking/presentation/pages/court_booking_page.dart';
import '../../features/find_opponent/presentation/pages/find_opponent_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/leaderboard/presentation/pages/leaderboard_page.dart';
import '../../features/match_history/presentation/pages/match_history_page.dart';
import 'app_routes.dart';

class AppGoRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) => Scaffold(
          appBar: const SportMatchHeader(),
          body: child,
          bottomNavigationBar: SportMatchBottomNav(currentPath: state.uri.path),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.findMatch,
            builder: (context, state) => const FindOpponentPage(),
          ),
          GoRoute(
            path: AppRoutes.matchHistory,
            builder: (context, state) => const MatchHistoryPage(),
          ),
          GoRoute(
            path: AppRoutes.bookCourt,
            builder: (context, state) => const CourtBookingPage(),
          ),
          GoRoute(
            path: AppRoutes.leaderboard,
            builder: (context, state) => const LeaderboardPage(),
          ),
        ],
      ),
    ],
  );
}
