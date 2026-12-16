import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';

class StarredStrategiesScreen extends StatelessWidget {
  const StarredStrategiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const AppHeader(title: 'Starred Strategies'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/profile');
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '<  Back to Profile',
                          style: AppTypography.label.copyWith(
                            color: AppColors.burgundy,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Saved Clears',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Strategies you’ve starred for another run.',
                      style: AppTypography.bodyMuted,
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('RECENT STARS', style: AppTypography.eyebrow),
                        Text('Recently starred', style: AppTypography.caption),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ENDPOINT NOT AVAILABLE',
                            style: AppTypography.eyebrow,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Saved Clears List Deferred',
                            style: AppTypography.cardTitle,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'The current OpenAPI contract (v1.json) does not provide a starred-strategies listing endpoint yet. You can still star and unstar individual public strategies from their detail pages.',
                            style: AppTypography.bodyMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
