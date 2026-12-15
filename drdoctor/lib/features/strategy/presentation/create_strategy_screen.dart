import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../auth/presentation/auth_controller.dart';
import '../../operators/presentation/operator_picker_sheet.dart';
import '../../stages/presentation/stages_controller.dart';
import '../../tags/data/tag_repository.dart';
import '../data/strategy_repository.dart';
import 'strategies_controller.dart';

class CreateStrategyScreen extends ConsumerStatefulWidget {
  const CreateStrategyScreen({super.key, this.initialStageId});

  final String? initialStageId;

  @override
  ConsumerState<CreateStrategyScreen> createState() =>
      _CreateStrategyScreenState();
}

class _CreateStrategyScreenState extends ConsumerState<CreateStrategyScreen> {
  static const int _maxThumbnailBytes = 5 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _picker = ImagePicker();

  final Set<String> _selectedTagIds = <String>{};
  final List<OperatorSummary> _selectedOperators = [];
  bool _isPublic = true;

  Uint8List? _thumbnailBytes;
  String? _thumbnailFilename;

  bool _isSubmitting = false;
  String? _errorMessage;

  // Preserved across partial failures so retries do not create duplicate drafts.
  String? _createdDraftPlanId;
  bool _thumbnailUploaded = false;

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
      setState(() {
        _errorMessage = 'Unable to pick thumbnail image.';
      });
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

  Future<void> _submit(String? stageId) async {
    if (stageId == null || stageId.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please choose a stage before publishing.';
      });
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final repo = ref.read(strategyRepositoryProvider);

    try {
      var planId = _createdDraftPlanId;
      if (planId == null) {
        final created = await repo.createPlan(
          stageId: stageId,
          title: _titleController.text,
          description: _descriptionController.text,
          videoUrl: _videoUrlController.text,
          tagIds: _selectedTagIds.toList(),
          operatorIds: _selectedOperators.map((o) => o.operatorId).toList(),
        );
        planId = created.id;
        _createdDraftPlanId = planId;
      }

      if (_thumbnailBytes != null && !_thumbnailUploaded) {
        try {
          await repo.uploadThumbnail(
            planId: planId,
            bytes: _thumbnailBytes!,
            filename: _thumbnailFilename ?? 'thumbnail.png',
          );
          _thumbnailUploaded = true;
        } on ApiException catch (e) {
          if (!mounted) return;
          setState(() {
            _isSubmitting = false;
            _errorMessage =
                'Private draft saved, but thumbnail upload failed: ${e.message}';
          });
          return;
        }
      }

      if (_isPublic) {
        try {
          await repo.publishPlan(planId);
        } on ApiException catch (e) {
          if (!mounted) return;
          setState(() {
            _isSubmitting = false;
            _errorMessage =
                'Private draft saved, but publishing failed: ${e.message}';
          });
          return;
        }
      }

      ref.invalidate(trendingPlansProvider);
      ref.invalidate(latestPlansProvider);
      ref.invalidate(publicStrategiesControllerProvider);
      ref.read(selectedStageForCreateProvider.notifier).select(null);

      if (!mounted) return;
      context.go('/strategies/$planId');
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
        _errorMessage = 'Unable to save strategy showcase. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final selectedStage = ref.watch(selectedStageForCreateProvider);
    final stageId = selectedStage?.stageId ?? widget.initialStageId;
    final stageLabel = selectedStage?.displayCode ?? widget.initialStageId;
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Create & Publish',
                leading: IconButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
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
                    _createdDraftPlanId == null
                        ? 'UNPUBLISHED'
                        : 'PRIVATE DRAFT',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: !authState.isAuthenticated
                    ? AppUnauthorizedView(
                        title: 'Sign in to publish',
                        message: 'Log in with your Doctor account to create and publish a video strategy showcase.',
                        onSignIn: () => context.push('/login'),
                      )
                    : Form(
                        key: _formKey,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                          children: [
                            AppCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'SELECTED STAGE',
                                          style: AppTypography.eyebrow,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          stageLabel ?? 'No stage selected',
                                          style: AppTypography.cardTitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                  AppButton(
                                    label: stageLabel == null
                                        ? 'Choose Stage'
                                        : 'Change',
                                    variant: AppButtonVariant.outline,
                                    expanded: false,
                                    onPressed: _isSubmitting
                                        ? null
                                        : () => context.go('/planner'),
                                  ),
                                ],
                              ),
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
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
                            const _StepSectionHeader(
                              number: '01',
                              title: 'Plan Details',
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Strategy title',
                              hintText: 'EA-EX-8 · Relay Practice',
                              controller: _titleController,
                              enabled:
                                  !_isSubmitting && _createdDraftPlanId == null,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Strategy title is required.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Description',
                              hintText: 'Describe key timings, operator roles, and clear notes.',
                              controller: _descriptionController,
                              maxLines: 4,
                              enabled:
                                  !_isSubmitting && _createdDraftPlanId == null,
                            ),
                            const SizedBox(height: 20),
                            const _StepSectionHeader(
                              number: '02',
                              title: 'Showcase',
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Video showcase URL',
                              hintText: 'https://www.youtube.com/watch?v=...',
                              controller: _videoUrlController,
                              keyboardType: TextInputType.url,
                              enabled:
                                  !_isSubmitting && _createdDraftPlanId == null,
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
                            const SizedBox(height: 4),
                            const Text(
                              'Supported: YouTube, Bilibili, or any HTTP/HTTPS video link.',
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Strategy thumbnail',
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: 8),
                            AppCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 112,
                                    height: 68,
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Cover image',
                                          style: AppTypography.label,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _thumbnailFilename ??
                                              'PNG, JPG, or WebP (max 5 MiB).',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          children: [
                                            OutlinedButton.icon(
                                              onPressed: _isSubmitting
                                                  ? null
                                                  : _pickThumbnail,
                                              icon: const Icon(
                                                Icons.upload_outlined,
                                                size: 16,
                                              ),
                                              label: Text(
                                                _thumbnailBytes == null
                                                    ? 'Upload thumbnail'
                                                    : 'Change',
                                              ),
                                            ),
                                            if (_thumbnailBytes != null)
                                              TextButton(
                                                onPressed: _isSubmitting
                                                    ? null
                                                    : () {
                                                        setState(() {
                                                          _thumbnailBytes =
                                                              null;
                                                          _thumbnailFilename =
                                                              null;
                                                          _thumbnailUploaded =
                                                              false;
                                                        });
                                                      },
                                                child: const Text('Remove'),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            const _StepSectionHeader(
                              number: '03',
                              title: 'Squad & Tags',
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Operators',
                                  style: AppTypography.label,
                                ),
                                Text(
                                  '${_selectedOperators.length} selected',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ..._selectedOperators.map(
                                  (op) => InkWell(
                                    onTap:
                                        (_isSubmitting ||
                                            _createdDraftPlanId != null)
                                        ? null
                                        : () {
                                            setState(() {
                                              _selectedOperators.removeWhere(
                                                (item) =>
                                                    item.operatorId ==
                                                    op.operatorId,
                                              );
                                            });
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        border: Border.all(
                                          color: AppColors.gold,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        '${op.name}  ×',
                                        style: AppTypography.caption.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap:
                                      (_isSubmitting ||
                                          _createdDraftPlanId != null)
                                      ? null
                                      : _pickOperators,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      border: Border.all(
                                        color: AppColors.terracotta,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '+ Add operator',
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.burgundy,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Tags', style: AppTypography.label),
                                Text(
                                  '${_selectedTagIds.length} selected',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            tagsAsync.when(
                              loading: () => const Text(
                                'Loading curated tags…',
                                style: AppTypography.caption,
                              ),
                              error: (_, _) => const Text(
                                'Could not load curated tags.',
                                style: AppTypography.caption,
                              ),
                              data: (tags) => Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: tags.map((tag) {
                                  final selected = _selectedTagIds.contains(
                                    tag.id,
                                  );
                                  return InkWell(
                                    onTap:
                                        (_isSubmitting ||
                                            _createdDraftPlanId != null)
                                        ? null
                                        : () {
                                            setState(() {
                                              if (selected) {
                                                _selectedTagIds.remove(tag.id);
                                              } else {
                                                _selectedTagIds.add(tag.id);
                                              }
                                            });
                                          },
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
                                        selected
                                            ? '${tag.name}  ×'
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
                            const SizedBox(height: 20),
                            const _StepSectionHeader(
                              number: '04',
                              title: 'Visibility',
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _VisibilityOption(
                                    title: 'Public',
                                    badge: 'DEFAULT',
                                    subtitle: 'Anyone can find and view it.',
                                    selected: _isPublic,
                                    onTap: _isSubmitting
                                        ? null
                                        : () =>
                                              setState(() => _isPublic = true),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _VisibilityOption(
                                    title: 'Private',
                                    subtitle: 'Only you can view it.',
                                    selected: !_isPublic,
                                    onTap: _isSubmitting
                                        ? null
                                        : () =>
                                              setState(() => _isPublic = false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: AppButton(
                                    label: 'Cancel',
                                    variant: AppButtonVariant.outline,
                                    onPressed: _isSubmitting
                                        ? null
                                        : () {
                                            if (context.canPop()) {
                                              context.pop();
                                            } else {
                                              context.go('/home');
                                            }
                                          },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 3,
                                  child: AppButton(
                                    label: _createdDraftPlanId != null
                                        ? 'Retry Publish'
                                        : (_isPublic
                                              ? 'Publish plan'
                                              : 'Save draft'),
                                    isLoading: _isSubmitting,
                                    onPressed: () => _submit(stageId),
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
    );
  }
}

class _StepSectionHeader extends StatelessWidget {
  const _StepSectionHeader({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.terracotta, width: 1.5),
          ),
          child: Text(number, style: AppTypography.eyebrow),
        ),
        const SizedBox(width: 10),
        Text(title, style: AppTypography.sectionTitle),
      ],
    );
  }
}

class _VisibilityOption extends StatelessWidget {
  const _VisibilityOption({
    required this.title,
    this.badge,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? badge;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.sageLight : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.green : AppColors.gold,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 18,
                    color: selected ? AppColors.green : AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(title, style: AppTypography.label),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      color: AppColors.surface,
                      child: Text(
                        badge!,
                        style: AppTypography.caption.copyWith(fontSize: 10),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(subtitle, style: AppTypography.caption),
            ],
          ),
        ),
      ),
    );
  }
}
