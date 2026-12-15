import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';

class StrategyDetailScreen extends StatelessWidget {
  const StrategyDetailScreen({super.key, required this.planId});

  final String planId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Strategy',
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Expanded(
                child: AppEmptyView(
                  title: 'Strategy Detail',
                  message: 'Details for $planId will be wired in Priority 3.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
