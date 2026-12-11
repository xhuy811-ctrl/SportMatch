import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:sportmatch/core/presentation/widget/customer_bottom_nav.dart';
import 'package:sportmatch/core/presentation/widget/customer_menubutton.dart';
import 'package:sportmatch/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:sportmatch/core/routing/go_router_refresh_change.dart';
import 'package:sportmatch/features/admin/history/presentation/page/history_page.dart';
import 'package:sportmatch/features/admin/home/presentation/pages/home_page.dart';
import 'package:sportmatch/features/admin/profile/presentation/pages/profile_page.dart';
import 'package:sportmatch/features/admin/profile/presentation/pages/setting_pages.dart';
import 'package:sportmatch/features/admin/restaurantsave/presentation/pages/restaurant_save_list.dart';
import 'package:sportmatch/features/auth/presentation/pages/login_page.dart';
import 'package:sportmatch/features/auth/presentation/pages/signup_page.dart';
import 'package:sportmatch/features/admin/courts/presentation/page/courts_page.dart';
import 'package:sportmatch/features/admin/ranking/presentation/page/ranking_page.dart';

class AppGoRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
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
          // --- (CẬP NHẬT) Lấy UID và Vị trí hiện tại ---
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            // Trường hợp này không nên xảy ra nếu redirect hoạt động
            return const Scaffold(body: Center(child: Text("Lỗi xác thực.")));
          }

          final String uid = user.uid;
          final String location = state.matchedLocation;

          // Tính toán index hiện tại dựa trên route
          int currentIndex = 0;
          if (location == AppRoutes.home) {
            currentIndex = 0;
          } else if (location.startsWith(AppRoutes.matchMaking)) {
            currentIndex = 1;
          } else if (location.startsWith(AppRoutes.myMatch)) {
            currentIndex = 2;
          } else if (location.startsWith(AppRoutes.courts)) {
            currentIndex = 3;
          } else if (location.startsWith(AppRoutes.ranking)) {
            currentIndex = 4;
          }

          return Scaffold(
            appBar: CustomerMenuButton(
              uid: uid,
              currentIndex: currentIndex,
            ),
            body: child,
            // (CẬP NHẬT) Truyền uid và currentIndex vào bottom nav
            bottomNavigationBar: CustomerBottomNav(
              initialIndex: currentIndex,
              uid: uid,
            ),
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) {
              return HomePage();
            }
          ),
          GoRoute(
            path: '${AppRoutes.saved}/:uid',
            builder: (context, state) {
              final uid = state.pathParameters['uid']!;
              return RestaurantSaveListPage(uid: uid);
            },
          ),
          GoRoute(
            path: '${AppRoutes.history}/:uid',
            builder: (context, state) {
              final uid = state.pathParameters['uid']!;
              return HistoryPage(uid: uid);
            }
          ),
          //GoRoute(
          //  path: '${AppRoutes.profile}/:uid',
          //  builder: (context, state) {
          //    final uid = state.pathParameters['uid']!;
          //    return ProfilePage(uid: uid);
          //  },
          //),
          GoRoute(
            path: '${AppRoutes.courts}/:uid',
            builder: (context, state) {
              final uid = state.pathParameters['uid']!;
              return CourtsPage(uid: uid);
            },
          ),
          GoRoute(
            path: '${AppRoutes.ranking}/:uid',
            builder: (context, state) {
              final uid = state.pathParameters['uid']!;
              return RankingPage(uid: uid);
            },
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final loggedIn = user != null;
      final loggingIn =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup;

      if (!loggedIn && !loggingIn) return AppRoutes.login;

      if (loggedIn && loggingIn) return AppRoutes.home;
      if (loggedIn && state.matchedLocation == AppRoutes.profile) {
        return '${AppRoutes.profile}/${user.uid}';
      }

      return null;
    },
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
  );
}