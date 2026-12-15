import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../strategy/presentation/strategies_controller.dart';
import '../../strategy/presentation/widgets/strategy_card.dart';
import '../../tags/data/tag_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _titleController = TextEditingController();
  final _stageIdController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _stageIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(strategySearchControllerProvider);
    final tagsAsync = ref.watch(tagsProvider);
    final results = searchState.filteredItems;

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const AppHeader(title: 'Search'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Find a Strategy',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Filter community strategies by tag or stage, and narrow loaded results by title.',
                      style: AppTypography.bodyMuted,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Strategy title',
                      hintText: 'Enter a strategy title',
                      controller: _titleController,
                      onChanged: (v) => ref
                          .read(strategySearchControllerProvider.notifier)
                          .setTitleFilter(v),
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
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Stage ID (optional)',
                      hintText: 'e.g. main_01-07',
                      controller: _stageIdController,
                      onChanged: (v) => ref
                          .read(strategySearchControllerProvider.notifier)
                          .setStageIdFilter(v),
                    ),
                    const SizedBox(height: 14),
                    const Text('Tags', style: AppTypography.label),
                    const SizedBox(height: 8),
                    tagsAsync.when(
                      loading: () => const Text(
                        'Loading tags…',
                        style: AppTypography.caption,
                      ),
                      error: (_, _) => const Text(
                        'Tags unavailable',
                        style: AppTypography.caption,
                      ),
                      data: (tags) => tags.isEmpty
                          ? const Text(
                              'No curated tags available',
                              style: AppTypography.caption,
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: tags.map((tag) {
                                final selected = searchState.selectedTagSlugs
                                    .contains(tag.slug);
                                return InkWell(
                                  onTap: () => ref
                                      .read(
                                        strategySearchControllerProvider
                                            .notifier,
                                      )
                                      .toggleTag(tag.slug),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.goldBright
                                          : AppColors.background,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.gold
                                            : AppColors.terracotta,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      tag.name,
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: 'Search strategies',
                      isLoading: searchState.isLoading,
                      onPressed: () => ref
                          .read(strategySearchControllerProvider.notifier)
                          .search(),
                    ),
                    const SizedBox(height: 20),
                    if (searchState.errorMessage != null)
                      AppErrorView(
                        message: searchState.errorMessage!,
                        onRetry: () => ref
                            .read(strategySearchControllerProvider.notifier)
                            .search(),
                      )
                    else if (searchState.hasSearched &&
                        !searchState.isLoading &&
                        results.isEmpty)
                      const AppCard(
                        child: Center(
                          child: Text(
                            'No strategies present matching your filters.',
                            style: AppTypography.bodyMuted,
                          ),
                        ),
                      )
                    else if (results.isNotEmpty) ...[
                      Text(
                        '${results.length} strategy showcase(s)',
                        style: AppTypography.label,
                      ),
                      const SizedBox(height: 10),
                      ...results.map(
                        (plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: StrategyCard(
                            plan: plan,
                            onTap: () => context.push('/strategies/${plan.id}'),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
