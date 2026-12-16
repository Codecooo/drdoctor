import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../shared/models/operator_summary.dart';
import '../../operators/presentation/operator_picker_sheet.dart';
import '../../tags/data/tag_repository.dart';
import '../data/strategy_models.dart';
import '../data/strategy_repository.dart';
import 'strategies_controller.dart';

class ForkStrategyScreen extends ConsumerStatefulWidget {
  const ForkStrategyScreen({
    super.key,
    required this.forkPlanId,
    this.initialFork,
    this.parentTitle,
    this.parentAuthor,
  });

  final String forkPlanId;
  final PlanDetailDto? initialFork;
  final String? parentTitle;
  final String? parentAuthor;

  @override
  ConsumerState<ForkStrategyScreen> createState() => _ForkStrategyScreenState();
}

class _ForkStrategyScreenState extends ConsumerState<ForkStrategyScreen> {
  static const int _maxThumbnailBytes = 5 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _picker = ImagePicker();

  final Set<String> _selectedTagIds = <String>{};
  final List<OperatorSummary> _selectedOperators = [];
  bool _initializedFromPlan = false;

  Uint8List? _thumbnailBytes;
  String? _thumbnailFilename;
  bool _thumbnailUploaded = false;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialFork != null) {
      _hydrateFromPlan(widget.initialFork!);
    }
  }

  void _hydrateFromPlan(PlanDetailDto plan) {
    if (_initializedFromPlan) return;
    _initializedFromPlan = true;
    _titleController.text = plan.title;
    _descriptionController.text = plan.description ?? '';
    _videoUrlController.text = plan.videoUrl ?? '';
    _selectedTagIds.addAll(plan.tags.map((t) => t.id));
    _selectedOperators.addAll(
      plan.operators.map(
        (op) => OperatorSummary(
          operatorId: op.operatorId,
          name: op.name,
          rarity: op.rarity,
          operatorClass: '',
          archetypeId: '',
          avatarUrl: op.avatarUrl,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickThumbnail() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > _maxThumbnailBytes) {
        setState(() {
          _errorMessage = 'Thumbnail image must be 5 MiB or smaller.';
        });
        return;
      }
      setState(() {
        _thumbnailBytes = bytes;
        _thumbnailFilename = file.name.isNotEmpty ? file.name : 'thumbnail.png';
        _thumbnailUploaded = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Unable to pick thumbnail image.');
    }
  }

  Future<void> _pickOperators() async {
    final result = await showModalBottomSheet<List<OperatorSummary>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          OperatorPickerSheet(initiallySelected: _selectedOperators),
    );
    if (result == null || !mounted) return;
    setState(() {
      _selectedOperators
        ..clear()
        ..addAll(result);
    });
  }

  Future<void> _publishFork() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final repo = ref.read(strategyRepositoryProvider);
    try {
      await repo.updatePlan(
        planId: widget.forkPlanId,
        title: _titleController.text,
        description: _descriptionController.text,
        videoUrl: _videoUrlController.text,
        tagIds: _selectedTagIds.toList(),
      );

      if (_thumbnailBytes != null && !_thumbnailUploaded) {
        await repo.uploadThumbnail(
          planId: widget.forkPlanId,
          bytes: _thumbnailBytes!,
          filename: _thumbnailFilename ?? 'thumbnail.png',
        );
        _thumbnailUploaded = true;
      }

      await repo.publishPlan(widget.forkPlanId);

      ref.invalidate(trendingPlansProvider);
      ref.invalidate(latestPlansProvider);
      ref.invalidate(publicStrategiesControllerProvider);
      ref.invalidate(planDetailProvider(widget.forkPlanId));

      if (!mounted) return;
      context.go('/strategies/${widget.forkPlanId}');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Unable to publish forked strategy.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = widget.initialFork != null
        ? AsyncValue.data(widget.initialFork!)
        : ref.watch(planDetailProvider(widget.forkPlanId));
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Fork & Publish',
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.gold, width: 1.5),
                  ),
                  child: Text(
                    'UNPUBLISHED',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: detailAsync.when(
                  loading: () =>
                      const AppLoadingView(message: 'Loading forked draft…'),
                  error: (e, _) => AppErrorView(
                    message: e.toString(),
                    onRetry: () =>
                        ref.invalidate(planDetailProvider(widget.forkPlanId)),
                  ),
                  data: (plan) {
                    _hydrateFromPlan(plan);
                    return Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        children: [
                          AppCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    border: Border.all(
                                      color: AppColors.gold,
                                      width: 1.5,
                                    ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'PARENT STRATEGY',
                                        style: AppTypography.eyebrow,
                                      ),
                                      Text(
                                        widget.parentTitle ?? plan.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.label,
                                      ),
                                      if (widget.parentAuthor != null)
                                        Text(
                                          'By ${widget.parentAuthor}',
                                          style: AppTypography.caption,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                border: Border.all(
                                  color: AppColors.burgundy,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.burgundy,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          const Text(
                            '01  Plan Details',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            label: 'Strategy title',
                            controller: _titleController,
                            enabled: !_isSubmitting,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Strategy title is required.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            label: 'Description',
                            controller: _descriptionController,
                            maxLines: 4,
                            enabled: !_isSubmitting,
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            '02  Showcase',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            label: 'Video showcase URL',
                            hintText: 'Paste a video link',
                            controller: _videoUrlController,
                            enabled: !_isSubmitting,
                            validator: (v) {
                              final trimmed = v?.trim() ?? '';
                              if (trimmed.isEmpty) {
                                return 'Video showcase URL is required.';
                              }
                              final uri = Uri.tryParse(trimmed);
                              if (uri == null ||
                                  !uri.isAbsolute ||
                                  !(uri.isScheme('http') ||
                                      uri.isScheme('https'))) {
                                return 'Enter a valid absolute HTTP/HTTPS URL.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 96,
                                  height: 58,
                                  color: AppColors.surfaceAlt,
                                  child: _thumbnailBytes != null
                                      ? Image.memory(
                                          _thumbnailBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Center(
                                          child: Text(
                                            'Optional',
                                            style: AppTypography.caption,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _isSubmitting
                                        ? null
                                        : _pickThumbnail,
                                    icon: const Icon(
                                      Icons.upload_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Upload thumbnail'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            '03  Squad & Tags',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ..._selectedOperators.map(
                                (op) => Chip(
                                  label: Text(op.name),
                                  onDeleted: _isSubmitting
                                      ? null
                                      : () => setState(
                                          () => _selectedOperators.removeWhere(
                                            (o) =>
                                                o.operatorId == op.operatorId,
                                          ),
                                        ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : _pickOperators,
                                child: const Text('+ Add operator'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          tagsAsync.when(
                            loading: () => const Text('Loading tags…'),
                            error: (_, _) => const SizedBox.shrink(),
                            data: (tags) => Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: tags.map((tag) {
                                final selected = _selectedTagIds.contains(
                                  tag.id,
                                );
                                return InkWell(
                                  onTap: _isSubmitting
                                      ? null
                                      : () => setState(() {
                                          if (selected) {
                                            _selectedTagIds.remove(tag.id);
                                          } else {
                                            _selectedTagIds.add(tag.id);
                                          }
                                        }),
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
                                        color: AppColors.gold,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      selected
                                          ? '${tag.name} ×'
                                          : '+ ${tag.name}',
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
                          const Text(
                            '04  Visibility',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 8),
                          const AppCard(
                            backgroundColor: AppColors.sageLight,
                            borderColor: AppColors.green,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Public', style: AppTypography.label),
                                SizedBox(height: 2),
                                Text(
                                  'Forks are always public when published. Anyone can find and view them.',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: AppButton(
                                  label: 'Cancel',
                                  variant: AppButtonVariant.outline,
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => context.pop(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 3,
                                child: AppButton(
                                  label: 'Publish fork',
                                  isLoading: _isSubmitting,
                                  onPressed: _publishFork,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
