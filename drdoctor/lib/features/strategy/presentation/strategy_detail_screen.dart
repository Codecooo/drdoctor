import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../data/strategy_models.dart';
import 'strategies_controller.dart';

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
                  data: (plan) => _buildContent(context, plan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, PlanDetailDto plan) {
    final thumbUrl = plan.resolvedThumbnailUrl;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('OPERATION RECORD', style: AppTypography.eyebrow),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    color: plan.visibility == PlanVisibility.public
                        ? AppColors.green
                        : AppColors.terracotta,
                    child: Text(
                      plan.visibility.label,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.background,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(plan.title, style: AppTypography.sectionTitle),
              const SizedBox(height: 6),
              Text(
                '${plan.author.displayUsername}  ·  ${plan.stageId}',
                style: AppTypography.bodyMuted,
              ),
              if (thumbUrl != null) ...[
                const SizedBox(height: 12),
                AspectRatio(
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
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (plan.videoUrl != null && plan.videoUrl!.trim().isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _videoProviderLabel(plan.videoUrl!).toUpperCase(),
                  style: AppTypography.eyebrow,
                ),
                const SizedBox(height: 6),
                Text(
                  plan.videoUrl!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Open Video Showcase',
                  icon: const Icon(
                    Icons.play_circle_outline,
                    color: AppColors.background,
                    size: 18,
                  ),
                  onPressed: () => _openVideo(context, plan.videoUrl!),
                ),
              ],
            ),
          )
        else
          const AppCard(
            child: Text(
              'No video showcase URL attached to this strategy.',
              style: AppTypography.bodyMuted,
            ),
          ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Description', style: AppTypography.cardTitle),
              const SizedBox(height: 8),
              Text(
                (plan.description != null &&
                        plan.description!.trim().isNotEmpty)
                    ? plan.description!
                    : 'No description provided.',
                style: AppTypography.body,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/star.svg',
                    width: 18,
                    height: 18,
                    colorFilter: ColorFilter.mode(
                      plan.isStarred ? AppColors.gold : AppColors.textMuted,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('${plan.starCount} Stars', style: AppTypography.label),
                  const SizedBox(width: 20),
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${plan.commentCount} Comments',
                    style: AppTypography.label,
                  ),
                ],
              ),
              if (plan.tags.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('Tags', style: AppTypography.label),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: plan.tags
                      .map(
                        (t) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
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
            ],
          ),
        ),
      ],
    );
  }
}
