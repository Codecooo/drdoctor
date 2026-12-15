import 'package:flutter/material.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppHeader(title: 'Search', subtitle: 'Find a Strategy'),
              Expanded(
                child: AppEmptyView(
                  title: 'Strategy Search',
                  message: 'Strategy search & filtering will be wired in Priority 3.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
