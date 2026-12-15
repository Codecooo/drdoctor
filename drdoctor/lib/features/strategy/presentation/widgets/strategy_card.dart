import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/config/app_config.dart';
import '../../data/strategy_models.dart';

class StrategySectionHeading extends StatelessWidget {
  const StrategySectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(title, style: AppTypography.sectionTitle),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  trailing!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 112,
          height: 3,
          child: Row(
            children: [
              Expanded(child: Container(color: AppColors.green)),
              Expanded(child: Container(color: AppColors.burgundy)),
              Expanded(child: Container(color: AppColors.gold)),
            ],
          ),
        ),
      ],
    );
  }
}

class StrategyCard extends StatelessWidget {
  const StrategyCard({
    super.key,
    required this.plan,
    required this.onTap,
    this.showAuthor = true,
    this.showChevron = false,
  });

  final PlanListItemDto plan;
  final VoidCallback onTap;
  final bool showAuthor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final thumbUrl = plan.resolvedThumbnailUrl;

    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.surfaceAlt, width: 1.5),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 112,
                  child: thumbUrl != null
                      ? Image.network(
                          thumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _ThumbnailPlaceholder(stageId: plan.stageId),
                        )
                      : _ThumbnailPlaceholder(stageId: plan.stageId),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                plan.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardTitle.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (showChevron) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: AppColors.terracotta,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (plan.operators.isNotEmpty) ...[
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              ...plan.operators.take(6).map((op) {
                                final avatar = AppConfig.resolveMediaUrl(
                                  op.avatarUrl,
                                );
                                return Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceAlt,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.gold,
                                      width: 1,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: avatar != null
                                      ? Image.network(
                                          avatar,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Center(
                                            child: Text(
                                              op.name.isNotEmpty
                                                  ? op.name[0]
                                                  : '?',
                                              style: AppTypography.caption
                                                  .copyWith(fontSize: 10),
                                            ),
                                          ),
                                        )
                                      : Center(
                                          child: Text(
                                            op.name.isNotEmpty
                                                ? op.name[0]
                                                : '?',
                                            style: AppTypography.caption
                                                .copyWith(fontSize: 10),
                                          ),
                                        ),
                                );
                              }),
                              if (plan.operators.length > 6)
                                Text(
                                  '+${plan.operators.length - 6}',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          showAuthor
                              ? '${plan.author.displayUsername}  ·  ${plan.stageId}'
                              : '${plan.stageId}  ·  ${_formatRelativeTime(plan.publishedAt ?? plan.createdAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: plan.tags
                                    .take(2)
                                    .map(
                                      (t) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.goldBright,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          t.name,
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SvgPicture.asset(
                              'assets/icons/star.svg',
                              width: 14,
                              height: 14,
                              colorFilter: ColorFilter.mode(
                                plan.isStarred
                                    ? AppColors.gold
                                    : AppColors.textMuted,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${plan.starCount}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder({required this.stageId});

  final String stageId;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      color: AppColors.green,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        stageId,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.label.copyWith(
          color: AppColors.background,
          fontSize: 13,
        ),
      ),
    );
  }
}

String _formatRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().toUtc().difference(dateTime.toUtc());
  if (diff.inDays >= 30) {
    final months = (diff.inDays / 30).floor();
    return '${months}mo ago';
  }
  if (diff.inDays >= 1) return '${diff.inDays}d ago';
  if (diff.inHours >= 1) return '${diff.inHours}h ago';
  if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
  return 'just now';
}
