import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/models/operator_summary.dart';
import '../../operators/data/operator_repository.dart';
import '../../operators/presentation/operator_picker_sheet.dart';
import '../../stages/data/stage_models.dart';
import '../../stages/data/stage_repository.dart';
import '../data/randomizer_models.dart';
import '../data/randomizer_service.dart';
import 'generated_randomizer_popup.dart';
import 'saved_randomizers_sheet.dart';

class RandomizerPopup extends ConsumerStatefulWidget {
  const RandomizerPopup({super.key, this.initialConfig});

  final RandomizerConfig? initialConfig;

  @override
  ConsumerState<RandomizerPopup> createState() => _RandomizerPopupState();
}

class _RandomizerPopupState extends ConsumerState<RandomizerPopup> {
  static const _rarities = [6, 5, 4, 3, 1];
  static const _classes = [
    ('VANGUARD', 'Vanguard'),
    ('GUARD', 'Guard'),
    ('DEFENDER', 'Defender'),
    ('SNIPER', 'Sniper'),
    ('MEDIC', 'Medic'),
    ('SUPPORTER', 'Supporter'),
    ('SPECIALIST', 'Specialist'),
    ('CASTER', 'Caster'),
  ];

  late RandomizerConfig _config;
  List<StageListItemDto> _stages = const [];
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig ?? const RandomizerConfig();
    Future.microtask(_loadStages);
  }

  Future<void> _loadStages() async {
    try {
      final res = await ref
          .read(stageRepositoryProvider)
          .fetchStages(page: 1, pageSize: 100);
      if (!mounted) return;
      setState(() => _stages = res.items);
    } catch (_) {
      // Errors are surfaced cleanly if user rolls without loaded stages.
    }
  }

  Future<void> _pickExcludedOperators() async {
    final picked = await showModalBottomSheet<List<OperatorSummary>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          OperatorPickerSheet(initiallySelected: _config.excludedOperators),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _config = _config.copyWith(excludedOperators: picked);
    });
  }

  Future<void> _generate() async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      var stages = _stages;
      if (stages.isEmpty && _config.selectedStage == null) {
        final stageRes = await ref
            .read(stageRepositoryProvider)
            .fetchStages(page: 1, pageSize: 100);
        stages = stageRes.items;
      }

      final opRepo = ref.read(operatorRepositoryProvider);
      final operators = <OperatorSummary>[];
      var page = 1;
      var totalPages = 1;
      while (page <= totalPages && operators.length < 200) {
        final opRes = await opRepo.fetchOperators(page: page, pageSize: 100);
        operators.addAll(opRes.items);
        totalPages = opRes.totalPages;
        page++;
      }

      final rolled = RandomizerEngine().roll(
        config: _config,
        availableStages: stages,
        availableOperators: operators,
      );

      if (!mounted) return;
      setState(() => _isGenerating = false);

      final action = await showDialog<String>(
        context: context,
        builder: (_) => GeneratedRandomizerPopup(challenge: rolled),
      );
      if (!mounted) return;
      if (action != 'edit') {
        Navigator.of(context).pop();
      }
    } on RandomizerException catch (e) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = e.message;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = 'Unable to generate challenge. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Randomizer',
                      style: AppTypography.sectionTitle,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const SavedRandomizersSheet(),
                      );
                    },
                    child: Text(
                      'Saved',
                      style: AppTypography.label.copyWith(
                        color: AppColors.burgundy,
                      ),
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
                    const Text(
                      'Pick a stage or leave it on Any. Each roll draws one tag from your pool.',
                      style: AppTypography.bodyMuted,
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(
                            color: AppColors.burgundy,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.burgundy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Stage', style: AppTypography.label),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String?>(
                                initialValue: _config.selectedStage?.stageId,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.background,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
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
                                items: [
                                  const DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text('Any stage'),
                                  ),
                                  ..._stages.map(
                                    (s) => DropdownMenuItem<String?>(
                                      value: s.stageId,
                                      child: Text(
                                        s.displayCode,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: _isGenerating
                                    ? null
                                    : (val) {
                                        if (val == null) {
                                          setState(() {
                                            _config = _config.copyWith(
                                              clearStage: true,
                                            );
                                          });
                                        } else {
                                          final match = _stages.firstWhere(
                                            (s) => s.stageId == val,
                                          );
                                          setState(() {
                                            _config = _config.copyWith(
                                              selectedStage: match,
                                            );
                                          });
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Squad size',
                                style: AppTypography.label,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  border: Border.all(
                                    color: AppColors.terracotta,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      onPressed:
                                          _isGenerating ||
                                              _config.squadSize <= 1
                                          ? null
                                          : () => setState(() {
                                              _config = _config.copyWith(
                                                squadSize:
                                                    _config.squadSize - 1,
                                              );
                                            }),
                                      icon: const Icon(Icons.remove, size: 18),
                                    ),
                                    Text(
                                      '${_config.squadSize} ops',
                                      style: AppTypography.label,
                                    ),
                                    IconButton(
                                      onPressed:
                                          _isGenerating ||
                                              _config.squadSize >= 12
                                          ? null
                                          : () => setState(() {
                                              _config = _config.copyWith(
                                                squadSize:
                                                    _config.squadSize + 1,
                                              );
                                            }),
                                      icon: const Icon(Icons.add, size: 18),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text('Tag pool', style: AppTypography.label),
                    const SizedBox(height: 2),
                    const Text(
                      'One of the selected tags will become your rule.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: defaultChallengeRules.map((rule) {
                        final selected = _config.selectedRuleNames.contains(
                          rule.name,
                        );
                        return _ToggleChip(
                          label: rule.name,
                          selected: selected,
                          selectedColor: AppColors.goldBright,
                          onTap: () {
                            final next = Set<String>.from(
                              _config.selectedRuleNames,
                            );
                            if (selected) {
                              next.remove(rule.name);
                            } else {
                              next.add(rule.name);
                            }
                            setState(() {
                              _config = _config.copyWith(
                                selectedRuleNames: next,
                              );
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text('Allowed rarities', style: AppTypography.label),
                    const SizedBox(height: 2),
                    const Text(
                      'Only operators of these rarities can join your squad.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _rarities.map((rarity) {
                        final selected = _config.allowedRarities.contains(
                          rarity,
                        );
                        return _ToggleChip(
                          label: '$rarity★',
                          selected: selected,
                          selectedColor: AppColors.sageLight,
                          onTap: () {
                            final next = Set<int>.from(_config.allowedRarities);
                            if (selected) {
                              next.remove(rarity);
                            } else {
                              next.add(rarity);
                            }
                            setState(() {
                              _config = _config.copyWith(allowedRarities: next);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text('Allowed classes', style: AppTypography.label),
                    const SizedBox(height: 2),
                    const Text(
                      'Only checked classes can appear in the rolled squad.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _classes.map((entry) {
                        final (code, label) = entry;
                        final selected = _config.allowedClasses.contains(code);
                        return _ToggleChip(
                          label: label,
                          selected: selected,
                          selectedColor: AppColors.sageLight,
                          onTap: () {
                            final next = Set<String>.from(
                              _config.allowedClasses,
                            );
                            if (selected) {
                              next.remove(code);
                            } else {
                              next.add(code);
                            }
                            setState(() {
                              _config = _config.copyWith(allowedClasses: next);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text('Exclude operators', style: AppTypography.label),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._config.excludedOperators.map(
                          (op) => InkWell(
                            onTap: () {
                              setState(() {
                                _config = _config.copyWith(
                                  excludedOperators: _config.excludedOperators
                                      .where(
                                        (o) => o.operatorId != op.operatorId,
                                      )
                                      .toList(),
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
                          onTap: _isGenerating ? null : _pickExcludedOperators,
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
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.outline,
                      onPressed: _isGenerating
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: AppButton(
                      label: 'Generate challenge',
                      isLoading: _isGenerating,
                      onPressed: _generate,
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

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.background,
          border: Border.all(
            color: selected ? AppColors.green : AppColors.gold,
            width: 1.5,
          ),
        ),
        child: Text(
          selected ? '✓ $label' : label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
