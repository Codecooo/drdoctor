import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../data/randomizer_service.dart';
import 'generated_randomizer_popup.dart';

class SavedRandomizersSheet extends ConsumerWidget {
  const SavedRandomizersSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedRandomizersProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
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
                  const Text(
                    'Saved Challenges',
                    style: AppTypography.sectionTitle,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: savedAsync.when(
                loading: () =>
                    const AppLoadingView(message: 'Loading saved challenges…'),
                error: (e, _) => AppErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(savedRandomizersProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const AppEmptyView(
                      title: 'No saved challenges',
                      message: 'Roll a challenge in the Randomizer and tap Save challenge to keep it here.',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              builder: (_) => GeneratedRandomizerPopup(
                                challenge: item,
                                isViewingSaved: true,
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.stageCode}  ·  ${item.ruleName}',
                                      style: AppTypography.cardTitle,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.rolledSquad
                                          .map((op) => op.name)
                                          .join(', '),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.burgundy,
                                ),
                                onPressed: () async {
                                  await ref
                                      .read(savedRandomizerStorageProvider)
                                      .delete(item.id);
                                  ref.invalidate(savedRandomizersProvider);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
