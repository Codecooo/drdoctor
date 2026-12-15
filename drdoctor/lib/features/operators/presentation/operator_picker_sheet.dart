import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../shared/models/operator_summary.dart';
import '../data/operator_repository.dart';

class OperatorPickerSheet extends ConsumerStatefulWidget {
  const OperatorPickerSheet({super.key, required this.initiallySelected});

  final List<OperatorSummary> initiallySelected;

  @override
  ConsumerState<OperatorPickerSheet> createState() =>
      _OperatorPickerSheetState();
}

class _OperatorPickerSheetState extends ConsumerState<OperatorPickerSheet> {
  static const _classes = [
    'VANGUARD',
    'GUARD',
    'DEFENDER',
    'SNIPER',
    'CASTER',
    'MEDIC',
    'SUPPORTER',
    'SPECIALIST',
  ];

  final _searchController = TextEditingController();
  final List<OperatorSummary> _items = [];
  late final Map<String, OperatorSummary> _selectedById;

  String? _selectedClass;
  String _searchQuery = '';
  int _page = 1;
  int _totalPages = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedById = {
      for (final op in widget.initiallySelected) op.operatorId: op,
    };
    Future.microtask(_loadInitial);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await ref
          .read(operatorRepositoryProvider)
          .fetchOperators(page: 1, pageSize: 40, operatorClass: _selectedClass);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(res.items);
        _page = res.page;
        _totalPages = res.totalPages;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load operators.';
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _page >= _totalPages) return;
    setState(() => _isLoadingMore = true);
    try {
      final res = await ref
          .read(operatorRepositoryProvider)
          .fetchOperators(
            page: _page + 1,
            pageSize: 40,
            operatorClass: _selectedClass,
          );
      if (!mounted) return;
      setState(() {
        _items.addAll(res.items);
        _page = res.page;
        _totalPages = res.totalPages;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  List<OperatorSummary> get _filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items
        .where(
          (op) =>
              op.name.toLowerCase().contains(q) ||
              op.operatorId.toLowerCase().contains(q) ||
              op.operatorClass.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Operators',
                        style: AppTypography.sectionTitle,
                      ),
                      Text(
                        '${_selectedById.length} selected',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(_selectedById.values.toList()),
                    child: Text(
                      'Done',
                      style: AppTypography.label.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: 'Search operator name or class',
                  hintStyle: AppTypography.body.copyWith(
                    color: AppColors.textMuted,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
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
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _ClassChip(
                    label: 'All Classes',
                    selected: _selectedClass == null,
                    onTap: () {
                      setState(() => _selectedClass = null);
                      _loadInitial();
                    },
                  ),
                  ..._classes.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _ClassChip(
                        label: c,
                        selected: _selectedClass == c,
                        onTap: () {
                          setState(() => _selectedClass = c);
                          _loadInitial();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoading
                  ? const AppLoadingView(message: 'Loading operators…')
                  : _errorMessage != null && _items.isEmpty
                  ? AppErrorView(message: _errorMessage!, onRetry: _loadInitial)
                  : filtered.isEmpty
                  ? const AppEmptyView(
                      title: 'No operators found',
                      message: 'No operators match the current filter.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      itemCount:
                          filtered.length + (_page < _totalPages ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == filtered.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: AppButton(
                              label: _isLoadingMore
                                  ? 'Loading…'
                                  : 'Load more operators',
                              isLoading: _isLoadingMore,
                              variant: AppButtonVariant.outline,
                              onPressed: _loadMore,
                            ),
                          );
                        }

                        final op = filtered[index];
                        final isSelected = _selectedById.containsKey(
                          op.operatorId,
                        );
                        final avatar = AppConfig.resolveMediaUrl(op.avatarUrl);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: isSelected
                                ? AppColors.sageLight
                                : AppColors.surface,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedById.remove(op.operatorId);
                                  } else {
                                    _selectedById[op.operatorId] = op;
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.green
                                        : AppColors.gold,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      color: AppColors.surfaceAlt,
                                      child: avatar != null
                                          ? Image.network(
                                              avatar,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Center(
                                                child: Text(
                                                  op.name.isNotEmpty
                                                      ? op.name[0]
                                                      : '?',
                                                  style: AppTypography.label,
                                                ),
                                              ),
                                            )
                                          : Center(
                                              child: Text(
                                                op.name.isNotEmpty
                                                    ? op.name[0]
                                                    : '?',
                                                style: AppTypography.label,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            op.name,
                                            style: AppTypography.label,
                                          ),
                                          Text(
                                            '${op.rarity}★  ·  ${op.operatorClass}',
                                            style: AppTypography.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.check_box
                                          : Icons.check_box_outline_blank,
                                      color: isSelected
                                          ? AppColors.green
                                          : AppColors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassChip extends StatelessWidget {
  const _ClassChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.green : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.terracotta,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
