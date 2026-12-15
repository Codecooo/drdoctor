import 'package:flutter/material.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_state_views.dart';

class AllStrategiesScreen extends StatelessWidget {
  const AllStrategiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Strategies',
              subtitle: 'All strategies that the community shares',
            ),
            Expanded(
              child: AppEmptyView(
                title: 'Public Strategies',
                message: 'Public strategy listing will be wired in Priority 3.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
