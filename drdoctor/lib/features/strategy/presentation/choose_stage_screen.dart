import 'package:flutter/material.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_state_views.dart';

class ChooseStageScreen extends StatelessWidget {
  const ChooseStageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Planner', subtitle: 'Choose a Stage'),
            Expanded(
              child: AppEmptyView(
                title: 'Stage Catalog',
                message: 'Stage discovery will be wired in Priority 2.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
