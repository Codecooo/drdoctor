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
import '../../strategy/data/strategy_models.dart';
import '../../strategy/presentation/widgets/strategy_card.dart';
import 'my_plans_controller.dart';

class MyStrategiesScreen extends ConsumerWidget {
  const MyStrategiesScreen({super.key});

  Future<void> _editPlan(
    BuildContext context,
    WidgetRef ref,
    PlanListItemDto plan,
  ) async {
    final titleController = TextEditingController(text: plan.title);
    final descController = TextEditingController(text: plan.description ?? '');
    final videoController = TextEditingController(text: plan.videoUrl ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Edit Strategy', style: AppTypography.sectionTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: videoController,
                decoration: const InputDecoration(
                  labelText: 'Video Showcase URL',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final error = await ref
          .read(myPlansControllerProvider.notifier)
          .editPlan(
            plan: plan,
            title: titleController.text,
            description: descController.text,
            videoUrl: videoController.text,
          );
      if (context.mounted && error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    }

    titleController.dispose();
    descController.dispose();
    videoController.dispose();
  }

  Future<void> _deletePlan(
    BuildContext context,
    WidgetRef ref,
    PlanListItemDto plan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Strategy', style: AppTypography.sectionTitle),
        content: Text(
          'Delete "${plan.title}"? This action cannot be undone.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.burgundy),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final error = await ref
        .read(myPlansControllerProvider.notifier)
        .deletePlan(plan.id);
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final myPlansState = ref.watch(myPlansControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(title: 'My Strategies / Plans'),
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
                      'Published Plans',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Strategies you’ve created or shared with the community.',
                      style: AppTypography.bodyMuted,
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('RECENT PLANS', style: AppTypography.eyebrow),
                        Text('Newest first', style: AppTypography.caption),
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
                    : _buildList(context, ref, myPlansState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, MyPlansState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const AppLoadingView(message: 'Loading your strategies…');
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return AppErrorView(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(myPlansControllerProvider.notifier).loadInitial(),
      );
    }

    if (state.items.isEmpty) {
      return AppEmptyView(
        title: 'No strategies present',
        message: 'You haven’t created any strategies yet.',
        actionLabel: 'Create Strategy',
        onAction: () => context.go('/planner'),
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () =>
          ref.read(myPlansControllerProvider.notifier).loadInitial(),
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
                    : 'Load more plans',
                isLoading: state.isLoadingMore,
                variant: AppButtonVariant.outline,
                onPressed: () =>
                    ref.read(myPlansControllerProvider.notifier).loadMore(),
              ),
            );
          }

          final plan = state.items[index];
          final isPublic = plan.visibility == PlanVisibility.public;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StrategyCard(
                  plan: plan,
                  showAuthor: false,
                  showChevron: true,
                  onTap: () => context.push('/strategies/${plan.id}'),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      left: BorderSide(color: AppColors.surfaceAlt, width: 1.5),
                      right: BorderSide(
                        color: AppColors.surfaceAlt,
                        width: 1.5,
                      ),
                      bottom: BorderSide(
                        color: AppColors.surfaceAlt,
                        width: 1.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: isPublic
                            ? AppColors.green
                            : AppColors.terracotta,
                        child: Text(
                          plan.visibility.label,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.background,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: state.isMutating
                            ? null
                            : () async {
                                final err = await ref
                                    .read(myPlansControllerProvider.notifier)
                                    .togglePublish(plan);
                                if (context.mounted && err != null) {
                                  ScaffoldMessenger.of(
                                    context,
                                  ).showSnackBar(SnackBar(content: Text(err)));
                                }
                              },
                        child: Text(isPublic ? 'Unpublish' : 'Publish'),
                      ),
                      TextButton(
                        onPressed: state.isMutating
                            ? null
                            : () => _editPlan(context, ref, plan),
                        child: const Text('Edit'),
                      ),
                      TextButton(
                        onPressed: state.isMutating
                            ? null
                            : () => _deletePlan(context, ref, plan),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.burgundy,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
