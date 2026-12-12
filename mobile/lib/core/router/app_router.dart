// app_router.dart — Declarative navigation for Chillara.
//
// We use go_router, which is the recommended navigation package for Flutter.
// It works like a website's URL routing — each screen has a "path" like
// '/home', '/add-transaction', '/login' etc.
//
// The router automatically redirects unauthenticated users to the login screen.
// When they log in, it sends them to the dashboard.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/transactions/screens/transaction_history_screen.dart';
import '../../features/transactions/screens/add_transaction_screen.dart';
import '../../features/budget/screens/budget_screen.dart';
import '../../features/statistics/screens/statistics_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../shell/main_shell.dart';

part 'app_router.g.dart'; // Generated file (run build_runner to create)

// ─── Route Path Constants ─────────────────────────────────────────────────────
// Keeping paths as constants prevents typos throughout the app.

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';

  // Shell routes — these share the bottom navigation bar
  static const String home = '/home';
  static const String history = '/history';
  static const String statistics = '/statistics';
  static const String budget = '/budget';
  static const String profile = '/profile';

  // Modal routes — open on top of the main shell
  static const String addTransaction = '/add-transaction';
  static const String editTransaction = '/edit-transaction';
}

// ─── Router Provider ──────────────────────────────────────────────────────────
// Riverpod provider that exposes the GoRouter to the whole app.

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  // TODO (Phase 1): Watch the auth state provider to redirect automatically.
  // For now, the app goes directly to the dashboard so we can see the UI.

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true, // Logs route changes during development

    routes: [
      // ── Splash screen (shown briefly on startup) ───────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Auth screens ───────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),

      // ── Main app shell (with bottom navigation bar) ────────────────────────
      // ShellRoute wraps multiple routes inside a shared scaffold that
      // keeps the bottom nav bar visible across all main screens.
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.history,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TransactionHistoryScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.statistics,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StatisticsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.budget,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: BudgetScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),

      // ── Modal screens (full screen, no nav bar) ────────────────────────────
      GoRoute(
        path: AppRoutes.addTransaction,
        builder: (context, state) => const AddTransactionScreen(),
      ),
    ],
  );
}
