import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/firebase_config.dart';
import '../../features/admins/domain/repositories/admin_repository.dart';
import '../../features/admins/domain/usecases/admin_management_use_cases.dart';
import '../../features/admins/presentation/pages/admin_management_page.dart';
import '../../features/admins/presentation/providers/admin_management_controller.dart';
import '../presentation/bottom_navigation/sportmatch_bottom_nav.dart';
import '../presentation/widgets/sportmatch_header.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/players/court_booking/presentation/pages/court_booking_page.dart';
import '../../features/players/find_opponent/presentation/pages/find_opponent_page.dart';
import '../../features/players/home/presentation/pages/home_page.dart';
import '../../features/players/leaderboard/presentation/pages/leaderboard_page.dart';
import '../../features/players/match_history/presentation/pages/match_history_page.dart';
import 'app_routes.dart';

class AppGoRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => AdminManagementController(
            AdminManagementUseCases(context.read<AdminRepository>()),
            currentUserId: FirebaseAuth.instance.currentUser?.uid,
            currentUserEmail: FirebaseAuth.instance.currentUser?.email,
            superAdminEmail: FirebaseConfig.superAdminEmail,
          )..load(),
          child: const AdminManagementPage(),
        ),
      ),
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
