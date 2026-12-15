import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../shared/models/paginated_response.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../strategy/data/strategy_models.dart';
import '../../strategy/presentation/strategies_controller.dart';
import '../../strategy/presentation/widgets/strategy_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final trendingAsync = ref.watch(trendingPlansProvider);
    final latestAsync = ref.watch(latestPlansProvider);

    final totalStrategies = latestAsync.whenOrNull(
      data: (res) => res.totalCount.toString(),
    );

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.green,
            onRefresh: () async {
              await Future.wait([
                ref.refresh(trendingPlansProvider.future),
                ref.refresh(latestPlansProvider.future),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                AppHeader(
                  title: 'Dashboard',
                  trailing: authState.isAuthenticated
                      ? TextButton(
                          onPressed: () => context.go('/profile'),
                          child: Text(
                            authState.user!.displayUsername,
                            style: AppTypography.label.copyWith(
                              color: AppColors.green,
                            ),
                          ),
                        )
                      : TextButton(
                          onPressed: () => context.push('/login'),
                          child: Text(
                            'Log in',
                            style: AppTypography.label.copyWith(
                              color: AppColors.burgundy,
                            ),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              label: 'New Strategy',
                              iconPath: 'assets/icons/new_strategy.svg',
                              onTap: () => context.push('/strategies/create'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionTile(
                              label: 'View Stages',
                              iconPath: 'assets/icons/view_stages.svg',
                              onTap: () => context.go('/planner'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionTile(
                              label: 'Randomizer',
                              iconPath: 'assets/icons/randomizer.svg',
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Randomizer will be enabled in Priority 7.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const StrategySectionHeading(
                        title: 'New Events',
                        trailing: 'GLOBAL | CN',
                      ),
                      const SizedBox(height: 10),
                      _StaticEventRow(totalStrategies: totalStrategies),
                      const SizedBox(height: 22),
                      const StrategySectionHeading(title: 'Trending'),
                      const SizedBox(height: 10),
                      _PlanSection(
                        asyncPlans: trendingAsync,
                        emptyMessage: 'No strategies present yet.',
                        onRetry: () => ref.invalidate(trendingPlansProvider),
                      ),
                      const SizedBox(height: 22),
                      const StrategySectionHeading(title: 'Latest Clears'),
                      const SizedBox(height: 10),
                      _PlanSection(
                        asyncPlans: latestAsync,
                        emptyMessage: 'No strategies present yet.',
                        onRetry: () => ref.invalidate(latestPlansProvider),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.iconPath,
    required this.onTap,
  });

  final String label;
  final String iconPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(iconPath, width: 38, height: 38),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label,
          ),
        ],
      ),
    );
  }
}

/// Isolated static event notice (no events endpoint exists in OpenAPI v1.json).
class _StaticEventRow extends StatelessWidget {
  const _StaticEventRow({this.totalStrategies});

  final String? totalStrategies;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('STATIC PREVIEW', style: AppTypography.eyebrow),
                  SizedBox(height: 4),
                  Text('Community Showcase', style: AppTypography.cardTitle),
                  SizedBox(height: 4),
                  Text(
                    'Share video clears and stage notes with fellow Doctors.',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalStrategies ?? '—',
                    style: AppTypography.sectionTitle,
                  ),
                  const Text(
                    'Public\nStrategies',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanSection extends StatelessWidget {
  const _PlanSection({
    required this.asyncPlans,
    required this.emptyMessage,
    required this.onRetry,
  });

  final AsyncValue<PaginatedResponse<PlanListItemDto>> asyncPlans;
  final String emptyMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return asyncPlans.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LinearProgressIndicator(
          color: AppColors.green,
          backgroundColor: AppColors.surfaceAlt,
        ),
      ),
      error: (error, _) =>
          AppErrorView(message: error.toString(), onRetry: onRetry),
      data: (res) {
        if (res.items.isEmpty) {
          return AppCard(
            child: Center(
              child: Text(emptyMessage, style: AppTypography.bodyMuted),
            ),
          );
        }
        return Column(
          children: res.items
              .map(
                (plan) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: StrategyCard(
                    plan: plan,
                    onTap: () => context.push('/strategies/${plan.id}'),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
