import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../comments/data/comment_models.dart';
import '../../comments/data/comment_repository.dart';
import '../../comments/presentation/comments_controller.dart';
import '../../profile/presentation/starred_plans_controller.dart';
import '../data/strategy_models.dart';
import '../data/strategy_repository.dart';
import 'strategies_controller.dart';
import 'widgets/strategy_card.dart';

class StrategyDetailScreen extends ConsumerStatefulWidget {
  const StrategyDetailScreen({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<StrategyDetailScreen> createState() =>
      _StrategyDetailScreenState();
}

class _StrategyDetailScreenState extends ConsumerState<StrategyDetailScreen> {
  final _commentController = TextEditingController();
  bool _isStarring = false;
  bool _isForking = false;
  PlanStarStatusDto? _starStatusOverride;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _promptSignIn(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sign in to $action.'),
        action: SnackBarAction(
          label: 'Log in',
          textColor: AppColors.goldBright,
          onPressed: () => context.push('/login'),
        ),
      ),
    );
  }

  Future<void> _toggleStar(PlanDetailDto plan) async {
    final authState = ref.read(authControllerProvider);
    if (!authState.isAuthenticated) {
      _promptSignIn('star strategies');
      return;
    }
    if (plan.visibility != PlanVisibility.public) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only public strategies can be starred.')),
      );
      return;
    }
    if (_isStarring) return;

    final currentlyStarred = _starStatusOverride?.isStarred ?? plan.isStarred;
    setState(() => _isStarring = true);
    try {
      final repo = ref.read(commentRepositoryProvider);
      final updated = currentlyStarred
          ? await repo.unstarPlan(plan.id)
          : await repo.starPlan(plan.id);
      if (!mounted) return;
      setState(() {
        _starStatusOverride = updated;
        _isStarring = false;
      });
      ref.invalidate(trendingPlansProvider);
      ref.invalidate(latestPlansProvider);
      ref.invalidate(publicStrategiesControllerProvider);
      ref.invalidate(starredPlansControllerProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isStarring = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isStarring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update star status.')),
      );
    }
  }

  Future<void> _forkPlan(PlanDetailDto plan) async {
    final authState = ref.read(authControllerProvider);
    if (!authState.isAuthenticated) {
      _promptSignIn('fork strategies');
      return;
    }
    if (plan.visibility != PlanVisibility.public) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only public strategies can be forked.')),
      );
      return;
    }
    if (_isForking) return;

    setState(() => _isForking = true);
    try {
      final fork = await ref.read(strategyRepositoryProvider).forkPlan(plan.id);
      if (!mounted) return;
      setState(() => _isForking = false);
      context.push(
        '/strategies/${fork.id}/fork',
        extra: {
          'fork': fork,
          'parentTitle': plan.title,
          'parentAuthor': plan.author.displayUsername,
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isForking = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isForking = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to fork strategy.')));
    }
  }

  Future<void> _postComment(PlanDetailDto plan) async {
    final authState = ref.read(authControllerProvider);
    if (!authState.isAuthenticated) {
      _promptSignIn('post comments');
      return;
    }
    if (plan.visibility != PlanVisibility.public) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Comments are only available on public strategies.'),
        ),
      );
      return;
    }

    final error = await ref
        .read(commentsControllerProvider(plan.id).notifier)
        .addComment(_commentController.text);
    if (!mounted) return;
    if (error == null) {
      _commentController.clear();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _editComment(PlanCommentDto comment) async {
    final editController = TextEditingController(text: comment.content);
    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Edit Comment', style: AppTypography.sectionTitle),
        content: TextField(
          controller: editController,
          maxLines: 4,
          maxLength: 2000,
          style: AppTypography.body,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Update your comment…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(editController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    editController.dispose();

    if (updatedText == null || !mounted) return;
    final error = await ref
        .read(commentsControllerProvider(widget.planId).notifier)
        .editComment(comment.id, updatedText);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteComment(PlanCommentDto comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Comment', style: AppTypography.sectionTitle),
        content: const Text(
          'Are you sure you want to delete this comment?',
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
    if (confirmed != true || !mounted) return;
    final error = await ref
        .read(commentsControllerProvider(widget.planId).notifier)
        .deleteComment(comment.id);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _openVideo(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid video showcase URL.')),
      );
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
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
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(planDetailProvider(widget.planId));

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
                    onRetry: () =>
                        ref.invalidate(planDetailProvider(widget.planId)),
                  ),
                  data: (plan) => _buildContent(plan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(PlanDetailDto plan) {
    final thumbUrl = plan.resolvedThumbnailUrl;
    final isFork = plan.parentPlanId != null && plan.parentPlanId!.isNotEmpty;
    final isStarred = _starStatusOverride?.isStarred ?? plan.isStarred;
    final starCount = _starStatusOverride?.starCount ?? plan.starCount;
    final authState = ref.watch(authControllerProvider);
    final currentUserEmail = authState.user?.email.toLowerCase();
    final isPublic = plan.visibility == PlanVisibility.public;

    final commentsState = isPublic
        ? ref.watch(commentsControllerProvider(plan.id))
        : const CommentsState();
    final relatedAsync = ref.watch(
      relatedPlansProvider((stageId: plan.stageId, excludeId: plan.id)),
    );

    final displayedCommentCount =
        (isPublic &&
            !commentsState.isLoading &&
            commentsState.errorMessage == null)
        ? commentsState.totalCount
        : plan.commentCount;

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
            onOpen: () => _openVideo(plan.videoUrl!),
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
                color: isStarred ? AppColors.sageLight : AppColors.surface,
                child: InkWell(
                  onTap: _isStarring ? null : () => _toggleStar(plan),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isStarred ? AppColors.green : AppColors.gold,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isStarring)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.green,
                            ),
                          )
                        else
                          SvgPicture.asset(
                            'assets/icons/star.svg',
                            width: 18,
                            height: 18,
                            colorFilter: ColorFilter.mode(
                              isStarred
                                  ? AppColors.gold
                                  : AppColors.textPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        const SizedBox(width: 8),
                        Text(
                          isStarred ? 'Starred' : 'Star',
                          style: AppTypography.label,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: AppColors.background,
                          child: Text(
                            '$starCount',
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
                  onTap: _isForking ? null : () => _forkPlan(plan),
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
            Text(
              '$displayedCommentCount comments',
              style: AppTypography.caption,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (!isPublic)
          const AppCard(
            padding: EdgeInsets.all(12),
            child: Text(
              'Publish this strategy to enable stars and community comments.',
              style: AppTypography.bodyMuted,
            ),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  enabled: !commentsState.isMutating,
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    hintText: 'Add a comment…',
                    hintStyle: AppTypography.body.copyWith(
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(
                        color: AppColors.terracotta,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(
                        color: AppColors.green,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Post',
                expanded: false,
                isLoading: commentsState.isMutating,
                onPressed: () => _postComment(plan),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (commentsState.isLoading && commentsState.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(
                color: AppColors.green,
                backgroundColor: AppColors.surfaceAlt,
              ),
            )
          else if (commentsState.errorMessage != null &&
              commentsState.items.isEmpty)
            AppErrorView(
              message: commentsState.errorMessage!,
              onRetry: () => ref
                  .read(commentsControllerProvider(plan.id).notifier)
                  .loadInitial(),
            )
          else if (commentsState.items.isEmpty)
            const AppCard(
              padding: EdgeInsets.all(12),
              child: Text('No comments yet.', style: AppTypography.bodyMuted),
            )
          else ...[
            ...commentsState.items.map((comment) {
              final isAuthor =
                  currentUserEmail != null &&
                  comment.author.userName?.toLowerCase() == currentUserEmail;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  borderWidth: 1.5,
                  borderColor: AppColors.surfaceAlt,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              comment.author.displayUsername,
                              style: AppTypography.label,
                            ),
                          ),
                          Text(
                            _formatCommentTime(comment),
                            style: AppTypography.caption,
                          ),
                          if (isAuthor)
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editComment(comment);
                                } else if (value == 'delete') {
                                  _deleteComment(comment);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(comment.content, style: AppTypography.body),
                    ],
                  ),
                ),
              );
            }),
            if (commentsState.hasNextPage)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AppButton(
                  label: commentsState.isLoadingMore
                      ? 'Loading more…'
                      : 'Load more comments',
                  isLoading: commentsState.isLoadingMore,
                  variant: AppButtonVariant.outline,
                  onPressed: () => ref
                      .read(commentsControllerProvider(plan.id).notifier)
                      .loadMore(),
                ),
              ),
          ],
        ],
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

String _formatCommentTime(PlanCommentDto comment) {
  final diff = DateTime.now().toUtc().difference(comment.createdAt.toUtc());
  final base = diff.inDays >= 1
      ? '${diff.inDays}d ago'
      : diff.inHours >= 1
      ? '${diff.inHours}h ago'
      : diff.inMinutes >= 1
      ? '${diff.inMinutes}m ago'
      : 'just now';
  return comment.updatedAt != null ? '$base (edited)' : base;
}

class _VideoShowcasePlayerCard extends StatelessWidget {
  const _VideoShowcasePlayerCard({
    required this.videoUrl,
    required this.providerLabel,
    required this.thumbnailUrl,
    required this.onOpen,
  });

  final String videoUrl;
  final String providerLabel;
  final String? thumbnailUrl;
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
