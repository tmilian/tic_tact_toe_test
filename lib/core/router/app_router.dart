import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/game/presentation/pages/game_page.dart';
import '../../features/game/presentation/pages/history_page.dart';
import '../../features/game/presentation/pages/home_page.dart';

part 'app_router.g.dart';

@TypedGoRoute<HomeRoute>(
  path: '/',
  routes: [
    TypedGoRoute<GameRoute>(path: 'game'),
    TypedGoRoute<HistoryRoute>(path: 'history'),
  ],
)
@immutable
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HomePage();
  }
}

@immutable
class GameRoute extends GoRouteData with $GameRoute {
  const GameRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return GamePage();
  }
}

@immutable
class HistoryRoute extends GoRouteData with $HistoryRoute {
  const HistoryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return HistoryPage();
  }
}

abstract final class AppRouter {
  static final router = GoRouter(
    initialLocation: const HomeRoute().location,
    routes: $appRoutes,
  );
}
