import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/item_sets/presentation/pages/item_set_detail_page.dart';
import '../../features/items/presentation/pages/item_detail_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter(this._authBloc);
  final AuthBloc _authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: _GoRouterRefresh(_authBloc.stream),
    redirect: (context, state) {
      final status = _authBloc.state.status;
      final loc = state.matchedLocation;

      if (status == AuthStatus.unknown) {
        return loc == '/' ? null : '/';
      }

      final loggingIn = loc == '/login';
      if (status == AuthStatus.unauthenticated) {
        return loggingIn ? null : '/login';
      }

      // authenticated
      if (loc == '/login' || loc == '/') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/home',
        name: AppRoutes.home,
        builder: (context, state) => const HomeShell(),
      ),
      GoRoute(
        path: '/items/:id',
        name: AppRoutes.itemDetail,
        builder: (context, state) =>
            ItemDetailPage(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/item-sets/:id',
        name: AppRoutes.itemSetDetail,
        builder: (context, state) => ItemSetDetailPage(
          itemSetId: state.pathParameters['id']!,
          title: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: '/search',
        name: AppRoutes.search,
        builder: (context, state) => const SearchPage(),
      ),
    ],
  );
}

/// Bridges a Bloc stream to a [Listenable] so GoRouter can refresh on changes.
class _GoRouterRefresh extends ChangeNotifier {
  _GoRouterRefresh(Stream<dynamic> stream) {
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
