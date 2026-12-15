import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../stages/data/stage_models.dart';
import '../../stages/presentation/stages_controller.dart';

class ChooseStageScreen extends ConsumerStatefulWidget {
  const ChooseStageScreen({super.key});

  @override
  ConsumerState<ChooseStageScreen> createState() => _ChooseStageScreenState();
}

class _ChooseStageScreenState extends ConsumerState<ChooseStageScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectStage(StageListItemDto stage) {
    ref.read(selectedStageForCreateProvider.notifier).select(stage);
    context.push(
      '/strategies/create?stageId=${Uri.encodeComponent(stage.stageId)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final stagesState = ref.watch(stagesControllerProvider);
    final filtered = stagesState.filteredItems;
    final categories = stagesState.availableCategories;

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(title: 'Planner'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose a Stage',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => ref
                          .read(stagesControllerProvider.notifier)
                          .setSearchQuery(value),
                      style: AppTypography.body,
                      decoration: InputDecoration(
                        hintText: 'Search stage name or identifier',
                        hintStyle: AppTypography.body.copyWith(
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.all(12),
                          child: SvgPicture.asset(
                            'assets/icons/nav_search.svg',
                            width: 20,
                            height: 20,
                            colorFilter: const ColorFilter.mode(
                              AppColors.terracotta,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.terracotta,
                            width: 3,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.green,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                    if (categories.isNotEmpty ||
                        stagesState.selectedCategory != null) ...[
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _CategoryChip(
                              label: 'All',
                              selected: stagesState.selectedCategory == null,
                              onTap: () => ref
                                  .read(stagesControllerProvider.notifier)
                                  .selectCategory(null),
                            ),
                            ...categories.map(
                              (cat) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _CategoryChip(
                                  label: cat,
                                  selected: stagesState.selectedCategory == cat,
                                  onTap: () => ref
                                      .read(stagesControllerProvider.notifier)
                                      .selectCategory(cat),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildBody(stagesState, filtered)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(StagesState stagesState, List<StageListItemDto> filtered) {
    if (stagesState.isLoading && stagesState.items.isEmpty) {
      return const AppLoadingView(message: 'Loading stage catalog…');
    }

    if (stagesState.errorMessage != null && stagesState.items.isEmpty) {
      return AppErrorView(
        message: stagesState.errorMessage!,
        onRetry: () =>
            ref.read(stagesControllerProvider.notifier).loadInitial(),
      );
    }

    if (filtered.isEmpty) {
      return AppEmptyView(
        title: 'No matching stages',
        message: stagesState.searchQuery.trim().isNotEmpty
            ? 'No loaded stages match "${stagesState.searchQuery.trim()}".'
            : 'No stages were returned by the catalog.',
        actionLabel: stagesState.searchQuery.trim().isNotEmpty
            ? 'Clear filter'
            : 'Refresh',
        onAction: () {
          if (stagesState.searchQuery.trim().isNotEmpty) {
            _searchController.clear();
            ref.read(stagesControllerProvider.notifier).setSearchQuery('');
          } else {
            ref.read(stagesControllerProvider.notifier).loadInitial();
          }
        },
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () =>
          ref.read(stagesControllerProvider.notifier).loadInitial(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final stage = filtered[index];
                return _StageTile(
                  stage: stage,
                  onTap: () => _selectStage(stage),
                );
              }, childCount: filtered.length),
            ),
          ),
          if (stagesState.hasNextPage)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: AppButton(
                  label: stagesState.isLoadingMore
                      ? 'Loading more…'
                      : 'Load more stages',
                  isLoading: stagesState.isLoadingMore,
                  variant: AppButtonVariant.outline,
                  onPressed: () =>
                      ref.read(stagesControllerProvider.notifier).loadMore(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({required this.stage, required this.onTap});

  final StageListItemDto stage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showSubtitle = stage.displayName != stage.displayCode;

    return Material(
      color: AppColors.green,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                stage.displayCode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                ),
              ),
              if (showSubtitle)
                Text(
                  stage.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.background,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
