import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../data/strategy_models.dart';
import 'strategies_controller.dart';
import 'widgets/strategy_card.dart';

class StrategyDetailScreen extends ConsumerWidget {
  const StrategyDetailScreen({super.key, required this.planId});

  final String planId;

  Future<void> _openVideo(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid video showcase URL.')),
      );
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open video URL externally.')),
      );
    }
  }

  String _videoProviderLabel(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return 'YouTube';
    }
    if (host.contains('bilibili.com') || host.contains('b23.tv')) {
      return 'Bilibili';
    }
    return 'Video Showcase';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(planDetailProvider(planId));

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Strategy',
                leading: IconButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/strategies');
                    }
                  },
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Expanded(
                child: detailAsync.when(
                  loading: () =>
                      const AppLoadingView(message: 'Loading strategy record…'),
                  error: (error, _) => AppErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(planDetailProvider(planId)),
                  ),
                  data: (plan) => _buildContent(context, ref, plan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    PlanDetailDto plan,
  ) {
    final thumbUrl = plan.resolvedThumbnailUrl;
    final isFork = plan.parentPlanId != null && plan.parentPlanId!.isNotEmpty;
    final relatedAsync = ref.watch(
      relatedPlansProvider((stageId: plan.stageId, excludeId: plan.id)),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isFork ? 'FORKED STRATEGY' : 'OPERATION RECORD',
              style: AppTypography.eyebrow,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.gold, width: 1.5),
              ),
              child: Text(
                plan.visibility.label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(plan.title, style: AppTypography.pageTitle),
        const SizedBox(height: 4),
        Text(
          '${plan.author.displayUsername}  ·  ${plan.stageId}',
          style: AppTypography.bodyMuted,
        ),
        if (isFork) ...[
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            onTap: () => context.push('/strategies/${plan.parentPlanId}'),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    border: Border.all(color: AppColors.gold, width: 1.5),
                  ),
                  padding: const EdgeInsets.all(7),
                  child: SvgPicture.asset(
                    'assets/icons/fork.svg',
                    colorFilter: const ColorFilter.mode(
                      AppColors.burgundy,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('FORKED FROM', style: AppTypography.eyebrow),
                      const SizedBox(height: 2),
                      Text(
                        'View parent strategy (${plan.parentPlanId})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.terracotta),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (plan.videoUrl != null && plan.videoUrl!.trim().isNotEmpty)
          _VideoShowcasePlayerCard(
            videoUrl: plan.videoUrl!,
            providerLabel: _videoProviderLabel(plan.videoUrl!),
            thumbnailUrl: thumbUrl,
            stageId: plan.stageId,
            onOpen: () => _openVideo(context, plan.videoUrl!),
          )
        else if (thumbUrl != null)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.surfaceAlt,
                  alignment: Alignment.center,
                  child: const Text(
                    'Thumbnail unavailable',
                    style: AppTypography.caption,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        const Text('Description', style: AppTypography.sectionTitle),
        const SizedBox(height: 6),
        Text(
          (plan.description != null && plan.description!.trim().isNotEmpty)
              ? plan.description!
              : 'No description provided.',
          style: AppTypography.body,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Material(
                color: AppColors.surface,
                child: InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Starring will be wired in Priority 5.'),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/star.svg',
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(
                            plan.isStarred
                                ? AppColors.gold
                                : AppColors.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Star', style: AppTypography.label),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: AppColors.background,
                          child: Text(
                            '${plan.starCount}',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Material(
                color: AppColors.green,
                child: InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Forking is optional and scheduled for Priority 7.',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/fork.svg',
                          width: 18,
                          height: 18,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Fork', style: AppTypography.label),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (plan.operators.isNotEmpty || plan.tags.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (plan.operators.isNotEmpty)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Operators Involved',
                        style: AppTypography.label,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: plan.operators
                            .map(
                              (op) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                color: AppColors.surface,
                                child: Text(
                                  op.name,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              if (plan.operators.isNotEmpty && plan.tags.isNotEmpty)
                const SizedBox(width: 12),
              if (plan.tags.isNotEmpty)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tags', style: AppTypography.label),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: plan.tags
                            .map(
                              (t) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                color: AppColors.goldBright,
                                child: Text(
                                  t.name,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(child: StrategySectionHeading(title: 'Comments')),
            Text('${plan.commentCount} comments', style: AppTypography.caption),
          ],
        ),
        const SizedBox(height: 10),
        const AppCard(
          padding: EdgeInsets.all(12),
          child: Text(
            'Comments and star interactions will be enabled in Priority 5.',
            style: AppTypography.bodyMuted,
          ),
        ),
        const SizedBox(height: 22),
        const StrategySectionHeading(title: 'Related Strategies'),
        const SizedBox(height: 10),
        relatedAsync.when(
          loading: () => const LinearProgressIndicator(
            color: AppColors.green,
            backgroundColor: AppColors.surfaceAlt,
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (related) {
            if (related.isEmpty) {
              return const AppCard(
                padding: EdgeInsets.all(12),
                child: Text(
                  'No related strategies present for this stage.',
                  style: AppTypography.bodyMuted,
                ),
              );
            }
            return Column(
              children: related
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: StrategyCard(
                        plan: p,
                        showChevron: true,
                        onTap: () => context.push('/strategies/${p.id}'),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _VideoShowcasePlayerCard extends StatelessWidget {
  const _VideoShowcasePlayerCard({
    required this.videoUrl,
    required this.providerLabel,
    required this.thumbnailUrl,
    required this.stageId,
    required this.onOpen,
  });

  final String videoUrl;
  final String providerLabel;
  final String? thumbnailUrl;
  final String stageId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.textPrimary,
      child: InkWell(
        onTap: onOpen,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumbnailUrl != null)
                Image.network(
                  thumbnailUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: AppColors.textPrimary),
                ),
              Container(color: Colors.black.withValues(alpha: 0.42)),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  color: Colors.black.withValues(alpha: 0.72),
                  child: Text(
                    providerLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.background,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 56,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.burgundy,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: AppColors.background,
                    size: 28,
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        videoUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.background,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Open',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.goldBright,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
