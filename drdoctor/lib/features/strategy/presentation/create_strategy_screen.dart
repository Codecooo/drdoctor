import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_state_views.dart';

class CreateStrategyScreen extends StatelessWidget {
  const CreateStrategyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Create & Publish',
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            const Expanded(
              child: AppEmptyView(
                title: 'New Video Showcase',
                message: 'Showcase creation will be wired in Priority 4.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
