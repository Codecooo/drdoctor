import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';

class StarredStrategiesScreen extends StatelessWidget {
  const StarredStrategiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Starred Strategies',
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              const Expanded(
                child: AppEmptyView(
                  title: 'Saved Clears',
                  message:
                      'No starred-list endpoint is present in OpenAPI v1.json.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
