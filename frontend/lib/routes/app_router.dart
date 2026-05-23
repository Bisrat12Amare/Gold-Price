import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/shell/presentation/screens/app_shell_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/subscription/presentation/screens/premium_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin/presentation/screens/admin_prices_screen.dart';
import '../features/admin/presentation/screens/admin_announcements_screen.dart';
import '../features/admin/presentation/screens/admin_users_screen.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final path = state.matchedLocation;
      final status = authState.status;

      if (status == AuthStatus.initial) {
        if (path != RouteNames.splash) return RouteNames.splash;
        return null;
      }

      final isAuth = authState.isAuthenticated;
      final isAuthRoute =
          path == RouteNames.login || path == RouteNames.register;

      if (!isAuth && !isAuthRoute && path != RouteNames.splash) {
        return RouteNames.login;
      }

      if (!isAuth && path == RouteNames.splash) {
        return RouteNames.login;
      }

      if (isAuth && (isAuthRoute || path == RouteNames.splash)) {
        return RouteNames.home;
      }

      if (isAuth &&
          path.startsWith('/app/admin') &&
          !authState.isAdmin) {
        return RouteNames.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShellScreen(child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            pageBuilder: (_, state) => _fadePage(state, const HomeScreen()),
          ),
          GoRoute(
            path: RouteNames.premium,
            pageBuilder: (_, state) => _fadePage(state, const PremiumScreen()),
          ),
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (_, state) => _fadePage(state, const ProfileScreen()),
          ),
          GoRoute(
            path: RouteNames.admin,
            pageBuilder: (_, state) =>
                _fadePage(state, const AdminDashboardScreen()),
          ),
          GoRoute(
            path: RouteNames.adminPrices,
            pageBuilder: (_, state) =>
                _fadePage(state, const AdminPricesScreen()),
          ),
          GoRoute(
            path: RouteNames.adminAnnouncements,
            pageBuilder: (_, state) =>
                _fadePage(state, const AdminAnnouncementsScreen()),
          ),
          GoRoute(
            path: RouteNames.adminUsers,
            pageBuilder: (_, state) =>
                _fadePage(state, const AdminUsersScreen()),
          ),
        ],
      ),
    ],
  );
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 280),
  );
}

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}
