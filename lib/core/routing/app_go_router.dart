import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/firebase_config.dart';
import '../provider/current_user_role_provider.dart';
import '../../features/auth/data/auth_session_storage.dart';
import '../../features/auth/data/auth_session_checker.dart';
import '../../features/admins/role_management/domain/repositories/role_management_repository.dart';
import '../../features/admins/role_management/domain/usecases/role_management_use_cases.dart';
import '../../features/admins/role_management/presentation/pages/admin_roles_page.dart';
import '../../features/admins/role_management/presentation/providers/role_management_controller.dart';
import '../../features/admins/user_management/domain/repositories/user_management_repository.dart';
import '../../features/admins/user_management/domain/usecases/user_management_use_cases.dart';
import '../../features/admins/user_management/presentation/pages/admin_users_page.dart';
import '../../features/admins/user_management/presentation/providers/user_management_controller.dart';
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
      final sessionIsValid = await AuthSessionChecker().checkSession();

      if (!context.mounted) return null;

      if (!sessionIsValid) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      final roleProvider = context.read<CurrentUserRoleProvider>();
      if (!roleProvider.isLoading && roleProvider.errorMessage != null) {
        try {
          await AuthSessionStorage().clearAll();
        } finally {
          await FirebaseAuth.instance.signOut();
        }
        return AppRoutes.login;
      }

      if (isAuthRoute) {
        final roleId = roleProvider.roleId;
        return roleId == null ? null : AppRoutes.homeForRole(roleId);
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
            path: AppRoutes.users,
            builder: (context, state) => _buildUsersPage(context),
          ),
          GoRoute(
            path: AppRoutes.roles,
            builder: (context, state) => _buildRolesPage(context),
          ),
          GoRoute(
            path: AppRoutes.courts,
            builder: (context, state) => const CourtManagementPage(),
          ),
          GoRoute(
            path: AppRoutes.bookings,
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

  static Widget _buildUsersPage(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => UserManagementController(
        UserManagementUseCases(context.read<UserManagementRepository>()),
        currentUserId: FirebaseAuth.instance.currentUser?.uid,
        currentUserEmail: FirebaseAuth.instance.currentUser?.email,
        currentUserEmailVerified:
            FirebaseAuth.instance.currentUser?.emailVerified ?? false,
        superAdminEmail: FirebaseConfig.superAdminEmail,
      )..load(),
      child: const AdminUsersPage(),
    );
  }

  static Widget _buildRolesPage(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RoleManagementController(
        RoleManagementUseCases(context.read<RoleManagementRepository>()),
        currentUserId: FirebaseAuth.instance.currentUser?.uid,
        currentUserEmail: FirebaseAuth.instance.currentUser?.email,
        currentUserEmailVerified:
            FirebaseAuth.instance.currentUser?.emailVerified ?? false,
        superAdminEmail: FirebaseConfig.superAdminEmail,
      )..load(),
      child: const AdminRolesPage(),
    );
  }
}
