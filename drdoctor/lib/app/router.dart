import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_bottom_nav.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/profile/presentation/my_strategies_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/starred_strategies_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/strategy/data/strategy_models.dart';
import '../features/strategy/presentation/all_strategies_screen.dart';
import '../features/strategy/presentation/choose_stage_screen.dart';
import '../features/strategy/presentation/create_strategy_screen.dart';
import '../features/strategy/presentation/fork_strategy_screen.dart';
import '../features/strategy/presentation/strategy_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/planner',
                builder: (context, state) => const ChooseStageScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/strategies',
                builder: (context, state) => const AllStrategiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/strategies/create',
        builder: (context, state) => CreateStrategyScreen(
          initialStageId: state.uri.queryParameters['stageId'],
        ),
      ),
      GoRoute(
        path: '/strategies/:planId',
        builder: (context, state) {
          final planId = state.pathParameters['planId'] ?? '';
          return StrategyDetailScreen(planId: planId);
        },
      ),
      GoRoute(
        path: '/strategies/:planId/fork',
        builder: (context, state) {
          final planId = state.pathParameters['planId'] ?? '';
          final extra = state.extra as Map<String, dynamic>?;
          return ForkStrategyScreen(
            forkPlanId: planId,
            initialFork: extra?['fork'] as PlanDetailDto?,
            parentTitle: extra?['parentTitle'] as String?,
            parentAuthor: extra?['parentAuthor'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/profile/mine',
        builder: (context, state) => const MyStrategiesScreen(),
      ),
      GoRoute(
        path: '/profile/starred',
        builder: (context, state) => const StarredStrategiesScreen(),
      ),
    ],
  );
});

class _MainShell extends StatelessWidget {
  const _MainShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
