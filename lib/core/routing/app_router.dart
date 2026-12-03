import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/firebase_config.dart';
import '../provider/current_user_role_provider.dart';
import '../../features/admins/access_management/domain/repositories/admin_repository.dart';
import '../../features/admins/access_management/domain/usecases/admin_management_use_cases.dart';
import '../../features/admins/access_management/presentation/pages/admin_management_page.dart';
import '../../features/admins/access_management/presentation/providers/admin_management_controller.dart';
import '../presentation/bottom_navigation/sportmatch_bottom_nav.dart';
import '../presentation/widgets/sportmatch_header.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/hosts/booking_management/presentation/pages/booking_management_page.dart';
import '../../features/hosts/court_management/presentation/pages/court_management_page.dart';
import '../../features/players/court_booking/presentation/pages/court_booking_page.dart';
import '../../features/players/find_opponent/presentation/pages/find_opponent_page.dart';
import '../../features/players/home/presentation/pages/home_page.dart';
import '../../features/players/leaderboard/presentation/pages/leaderboard_page.dart';
import '../../features/players/match_history/presentation/pages/match_history_page.dart';
import 'app_routes.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<User?> _subscription;

  GoRouterRefreshStream(Stream<User?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class AppGoRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: Firebase.apps.isEmpty
        ? null
        : GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
    redirect: (context, state) async {
      if (Firebase.apps.isEmpty) return null;

      final location = state.uri.path;
      final isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.signup;
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      final roleProvider = context.read<CurrentUserRoleProvider>();
      if (!roleProvider.isLoading && roleProvider.errorMessage != null) {
        await FirebaseAuth.instance.signOut();
        return AppRoutes.login;
      }

      if (isAuthRoute) {
        final roleId = roleProvider.roleId;
        return roleId == null ? null : AppRoutes.homeForRole(roleId);
      }

      try {
        await user.getIdToken(true);
      } on FirebaseAuthException catch (error) {
        const invalidSessionCodes = {
          'invalid-user-token',
          'user-token-expired',
          'session-cookie-revoked',
          'user-disabled',
        };
        if (invalidSessionCodes.contains(error.code)) {
          await FirebaseAuth.instance.signOut();
          return AppRoutes.login;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignUpPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final roleProvider = context.watch<CurrentUserRoleProvider>();
          final roleId = roleProvider.roleId;
          return Scaffold(
            appBar: const SportMatchHeader(),
            body: child,
            bottomNavigationBar: roleId == null
                ? roleProvider.isLoading
                      ? const LinearProgressIndicator()
                      : roleProvider.errorMessage == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            roleProvider.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                        )
                : SportMatchBottomNav(
                    currentPath: state.uri.path,
                    roleId: roleId,
                  ),
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.admin,
            builder: (context, state) =>
                _buildAdminPage(context, AdminManagementSection.users),
          ),
          GoRoute(
            path: AppRoutes.adminRoles,
            builder: (context, state) =>
                _buildAdminPage(context, AdminManagementSection.roles),
          ),
          GoRoute(
            path: AppRoutes.hostCourts,
            builder: (context, state) => const CourtManagementPage(),
          ),
          GoRoute(
            path: AppRoutes.hostBookings,
            builder: (context, state) => const BookingManagementPage(),
          ),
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

  static Widget _buildAdminPage(
    BuildContext context,
    AdminManagementSection section,
  ) {
    return ChangeNotifierProvider(
      create: (context) => AdminManagementController(
        AdminManagementUseCases(context.read<AdminRepository>()),
        currentUserId: FirebaseAuth.instance.currentUser?.uid,
        currentUserEmail: FirebaseAuth.instance.currentUser?.email,
        currentUserEmailVerified:
            FirebaseAuth.instance.currentUser?.emailVerified ?? false,
        superAdminEmail: FirebaseConfig.superAdminEmail,
      )..load(),
      child: AdminManagementPage(section: section),
    );
  }
}
