import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../stages/presentation/stages_controller.dart';

class CreateStrategyScreen extends ConsumerWidget {
  const CreateStrategyScreen({super.key, this.initialStageId});

  final String? initialStageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStage = ref.watch(selectedStageForCreateProvider);
    final stageLabel = selectedStage?.displayCode ?? initialStageId;

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Create & Publish',
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Expanded(
                child: AppEmptyView(
                  title: stageLabel != null
                      ? 'New Showcase · $stageLabel'
                      : 'New Video Showcase',
                  message: 'Showcase creation will be wired in Priority 4.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
