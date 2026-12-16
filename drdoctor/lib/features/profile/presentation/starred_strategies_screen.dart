import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../strategy/presentation/widgets/strategy_card.dart';
import 'starred_plans_controller.dart';

class StarredStrategiesScreen extends ConsumerWidget {
  const StarredStrategiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final starredState = ref.watch(starredPlansControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(title: 'Starred Strategies'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/profile');
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '<  Back to Profile',
                          style: AppTypography.label.copyWith(
                            color: AppColors.burgundy,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Saved Clears',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Strategies you’ve starred for another run.',
                      style: AppTypography.bodyMuted,
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('RECENT STARS', style: AppTypography.eyebrow),
                        Text('Recently starred', style: AppTypography.caption),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(
                child: !authState.isAuthenticated
                    ? AppUnauthorizedView(
                        onSignIn: () => context.push('/login'),
                      )
                    : _buildList(context, ref, starredState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    StarredPlansState state,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const AppLoadingView(message: 'Loading starred strategies…');
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return AppErrorView(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(starredPlansControllerProvider.notifier).loadInitial(),
      );
    }

    if (state.items.isEmpty) {
      return AppEmptyView(
        title: 'No strategies present',
        message: 'You haven’t starred any strategies yet.',
        actionLabel: 'Browse Strategies',
        onAction: () => context.go('/strategies'),
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () =>
          ref.read(starredPlansControllerProvider.notifier).loadInitial(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: state.items.length + (state.hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.items.length) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: AppButton(
                label: state.isLoadingMore
                    ? 'Loading more…'
                    : 'Load more stars',
                isLoading: state.isLoadingMore,
                variant: AppButtonVariant.outline,
                onPressed: () => ref
                    .read(starredPlansControllerProvider.notifier)
                    .loadMore(),
              ),
            );
          }

          final plan = state.items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: StrategyCard(
              plan: plan,
              showAuthor: true,
              showChevron: true,
              onTap: () => context.push('/strategies/${plan.id}'),
            ),
          );
        },
      ),
    );
  }
}
