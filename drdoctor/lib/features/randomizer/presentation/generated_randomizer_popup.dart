import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../data/randomizer_models.dart';
import '../data/randomizer_service.dart';

class GeneratedRandomizerPopup extends ConsumerStatefulWidget {
  const GeneratedRandomizerPopup({
    super.key,
    required this.challenge,
    this.isViewingSaved = false,
  });

  final RolledChallenge challenge;
  final bool isViewingSaved;

  @override
  ConsumerState<GeneratedRandomizerPopup> createState() =>
      _GeneratedRandomizerPopupState();
}

class _GeneratedRandomizerPopupState
    extends ConsumerState<GeneratedRandomizerPopup> {
  bool _isSaved = false;
  bool _isSaving = false;

  Future<void> _saveChallenge() async {
    if (_isSaved || _isSaving) return;
    setState(() => _isSaving = true);
    await ref.read(savedRandomizerStorageProvider).save(widget.challenge);
    ref.invalidate(savedRandomizersProvider);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isSaved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge;

    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.gold, width: 2),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(
                        color: AppColors.terracotta,
                        width: 1.5,
                      ),
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/randomizer.svg',
                      width: 18,
                      height: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Challenge Rolled',
                      style: AppTypography.sectionTitle,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'FIELD ORDER',
                                style: AppTypography.eyebrow,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                color: AppColors.goldBright,
                                child: Text(
                                  c.ruleName,
                                  style: AppTypography.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.ruleHeadline,
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 6),
                          Text(c.ruleDescription, style: AppTypography.body),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rolled Squad',
                          style: AppTypography.cardTitle,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          color: AppColors.sageLight,
                          child: Text(
                            '${c.rolledSquad.length} / ${c.squadSize} operators',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: c.rolledSquad.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.8,
                          ),
                      itemBuilder: (context, index) {
                        final op = c.rolledSquad[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(
                              color: AppColors.surfaceAlt,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      op.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.label,
                                    ),
                                    Text(
                                      op.operatorClass,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                color: AppColors.background,
                                child: Text(
                                  '${op.rarity}★',
                                  style: AppTypography.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            label: 'Stage',
                            value: c.stageCode,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SummaryBox(
                            label: 'Squad size',
                            value: 'Exactly ${c.squadSize} operators',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            label: 'Allowed rarities',
                            value: c.allowedRarities
                                .map((r) => '$r★')
                                .join(' · '),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SummaryBox(
                            label: 'Excluded operators',
                            value: c.excludedNames.isEmpty
                                ? 'None'
                                : c.excludedNames.join(', '),
                          ),
                        ),
                      ],
                    ),
                    if (!widget.isViewingSaved) ...[
                      const SizedBox(height: 12),
                      AppButton(
                        label: _isSaved ? 'Saved to device' : 'Save challenge',
                        variant: AppButtonVariant.secondary,
                        isLoading: _isSaving,
                        onPressed: _isSaved ? null : _saveChallenge,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.navBar,
                border: Border(
                  top: BorderSide(color: AppColors.gold, width: 1.5),
                ),
              ),
              child: Row(
                children: [
                  if (!widget.isViewingSaved) ...[
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: 'Edit limits',
                        variant: AppButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop('edit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 3,
                    child: AppButton(
                      label: 'Done',
                      onPressed: () => Navigator.of(context).pop('done'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label,
          ),
        ],
      ),
    );
  }
}
