import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import 'strategies_controller.dart';
import 'widgets/strategy_card.dart';

class AllStrategiesScreen extends ConsumerWidget {
  const AllStrategiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(publicStrategiesControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                title: 'Strategies',
                subtitle: 'All strategies that the community shares',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _SortChip(
                      label: 'Newest',
                      selected: state.sort == 'newest',
                      onTap: () => ref
                          .read(publicStrategiesControllerProvider.notifier)
                          .setSort('newest'),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      label: 'Popular',
                      selected: state.sort == 'popular',
                      onTap: () => ref
                          .read(publicStrategiesControllerProvider.notifier)
                          .setSort('popular'),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      label: 'Updated',
                      selected: state.sort == 'updated',
                      onTap: () => ref
                          .read(publicStrategiesControllerProvider.notifier)
                          .setSort('updated'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildBody(context, ref, state)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    PublicStrategiesState state,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const AppLoadingView(message: 'Loading public strategies…');
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return AppErrorView(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(publicStrategiesControllerProvider.notifier).loadInitial(),
      );
    }

    if (state.items.isEmpty) {
      return AppEmptyView(
        title: 'No strategies present',
        message: 'No public strategy showcases have been shared yet.',
        actionLabel: 'Refresh',
        onAction: () =>
            ref.read(publicStrategiesControllerProvider.notifier).loadInitial(),
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () =>
          ref.read(publicStrategiesControllerProvider.notifier).loadInitial(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: state.items.length + (state.hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.items.length) {
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: AppButton(
                label: state.isLoadingMore
                    ? 'Loading more…'
                    : 'Load more strategies',
                isLoading: state.isLoadingMore,
                variant: AppButtonVariant.outline,
                onPressed: () => ref
                    .read(publicStrategiesControllerProvider.notifier)
                    .loadMore(),
              ),
            );
          }

          final plan = state.items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: StrategyCard(
              plan: plan,
              showAuthor: false,
              showChevron: true,
              onTap: () => context.push('/strategies/${plan.id}'),
            ),
          );
        },
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.green : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.terracotta,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
