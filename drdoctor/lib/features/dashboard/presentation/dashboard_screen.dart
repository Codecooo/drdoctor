import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/config/app_config.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tags/data/tag_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.green,
            onRefresh: () => ref.refresh(tagsProvider.future),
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
                                      'Randomizer will be enabled after core MVP flows.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'API CONNECTION',
                              style: AppTypography.eyebrow,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Curated Strategy Tags',
                              style: AppTypography.sectionTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Endpoint: ${AppConfig.apiBaseUrl}/api/tags',
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: 12),
                            tagsAsync.when(
                              loading: () => const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: LinearProgressIndicator(
                                  color: AppColors.green,
                                  backgroundColor: AppColors.surfaceAlt,
                                ),
                              ),
                              error: (error, _) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    error.toString(),
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.burgundy,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () =>
                                        ref.invalidate(tagsProvider),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                              data: (tags) => tags.isEmpty
                                  ? const Text(
                                      'No active tags returned.',
                                      style: AppTypography.bodyMuted,
                                    )
                                  : Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: tags
                                          .map(
                                            (tag) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.sageLight,
                                                border: Border.all(
                                                  color: AppColors.green,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Text(
                                                tag.name,
                                                style: AppTypography.caption
                                                    .copyWith(
                                                      color:
                                                          AppColors.textPrimary,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                            ),
                          ],
                        ),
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
          SvgPicture.asset(iconPath, width: 36, height: 36),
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
