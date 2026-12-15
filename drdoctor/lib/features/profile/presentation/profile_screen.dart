import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const AppHeader(title: 'Profile'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: switch (authState.status) {
                  AuthStatus.restoring => const AppLoadingView(
                    message: 'Checking Doctor credentials…',
                  ),
                  AuthStatus.unauthenticated => AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RHODES ISLAND / DOCTOR DOSSIER',
                          style: AppTypography.eyebrow,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Anonymous Visitor',
                          style: AppTypography.sectionTitle,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Sign in to publish strategy showcases, star clears, and manage your plans.',
                          style: AppTypography.bodyMuted,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Log in / Register',
                          onPressed: () => context.push('/login'),
                        ),
                      ],
                    ),
                  ),
                  AuthStatus.authenticated => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'RHODES ISLAND / DOCTOR DOSSIER',
                              style: AppTypography.eyebrow,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              authState.user!.displayUsername,
                              style: AppTypography.sectionTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '@${authState.user!.displayUsername}',
                              style: AppTypography.bodyMuted,
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                border: Border.all(
                                  color: AppColors.gold,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Email',
                                    style: AppTypography.label,
                                  ),
                                  Flexible(
                                    child: Text(
                                      authState.user!.email,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.body,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppCard(
                        onTap: () => context.push('/profile/mine'),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'My Strategies / Plans',
                                    style: AppTypography.cardTitle,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Browse the plans you’ve created or shared.',
                                    style: AppTypography.bodyMuted,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Log out',
                        variant: AppButtonVariant.danger,
                        onPressed: () async {
                          await ref
                              .read(authControllerProvider.notifier)
                              .logout();
                        },
                      ),
                    ],
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
