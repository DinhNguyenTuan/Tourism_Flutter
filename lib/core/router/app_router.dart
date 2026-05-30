import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../shared/widgets/main_shell.dart';

class AppRouter {
  final AuthBloc _authBloc;

  AppRouter({required AuthBloc authBloc}) : _authBloc = authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: Routes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authState = _authBloc.state;
      final isLoggedIn = authState is AuthAuthenticated;
      final isLoggingIn = state.matchedLocation == Routes.login;

      if (!isLoggedIn && !isLoggingIn && state.matchedLocation != Routes.splash) {
        return Routes.login;
      }

      if (isLoggedIn && isLoggingIn) {
        return Routes.home;
      }

      return null;
    },
    refreshListenable: GoRouterRefreshStream(_authBloc.stream),
    routes: [
      GoRoute(
        path: Routes.splash,
        name: Routes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: Routes.login,
        name: Routes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final location = state.matchedLocation;
          int currentIndex = 0;
          if (location.startsWith(Routes.search)) {
            currentIndex = 1;
          } else if (location.startsWith(Routes.favorites)) {
            currentIndex = 2;
          } else if (location.startsWith(Routes.schedule)) {
            currentIndex = 3;
          } else if (location.startsWith(Routes.profile)) {
            currentIndex = 4;
          }
          return MainShell(
            currentIndex: currentIndex,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: Routes.home,
            name: Routes.homeName,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: Routes.search,
            name: Routes.searchName,
            builder: (context, state) => const _PlaceholderPage(title: 'Tìm kiếm'),
          ),
          GoRoute(
            path: Routes.favorites,
            name: Routes.favoritesName,
            builder: (context, state) => const _PlaceholderPage(title: 'Yêu thích'),
          ),
          GoRoute(
            path: Routes.schedule,
            name: Routes.scheduleName,
            builder: (context, state) => const _PlaceholderPage(title: 'Lịch trình'),
          ),
          GoRoute(
            path: Routes.profile,
            name: Routes.profileName,
            builder: (context, state) => const _PlaceholderPage(title: 'Cá nhân'),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '$title\n(Đang phát triển)',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
