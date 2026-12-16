import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_paper_background.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../strategy/presentation/widgets/strategy_card.dart';
import 'my_plans_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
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
                  AuthStatus.authenticated => _AuthenticatedProfileBody(
                    displayUsername: authState.user!.displayUsername,
                    email: authState.user!.email,
                    isEmailConfirmed: authState.user!.isEmailConfirmed,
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

class _AuthenticatedProfileBody extends ConsumerWidget {
  const _AuthenticatedProfileBody({
    required this.displayUsername,
    required this.email,
    required this.isEmailConfirmed,
  });

  final String displayUsername;
  final String email;
  final bool isEmailConfirmed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myPlans = ref.watch(myPlansControllerProvider);
    final totalCountText = myPlans.isLoading && myPlans.items.isEmpty
        ? '—'
        : '${myPlans.totalCount}';
    final publishedCountText = myPlans.isLoading && myPlans.items.isEmpty
        ? '—'
        : '${myPlans.publishedCount}';
    final starsEarnedText = myPlans.isLoading && myPlans.items.isEmpty
        ? '—'
        : '${myPlans.totalStarsEarned}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.gold, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                color: AppColors.green,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'RHODES ISLAND  /  DOCTOR DOSSIER',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bannerHeader,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEmailConfirmed ? 'VERIFIED' : 'ACTIVE',
                      style: AppTypography.bannerHeader,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        border: Border.all(color: AppColors.gold, width: 2),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/nav_profile.svg',
                              width: 28,
                              height: 28,
                              colorFilter: const ColorFilter.mode(
                                AppColors.terracotta,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              displayUsername.isNotEmpty
                                  ? displayUsername[0].toUpperCase()
                                  : 'D',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayUsername,
                            style: AppTypography.pageTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@$displayUsername',
                            style: AppTypography.bodyMuted,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEmailConfirmed
                                ? 'Verified Rhodes Island Doctor account.'
                                : 'Registered Doctor account (email unconfirmed).',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: AppColors.gold, width: 1.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'COMMUNITY ACCESS',
                      style: AppTypography.eyebrow,
                    ),
                    Row(
                      children: List.generate(
                        12,
                        (i) => Container(
                          width: i.isEven ? 2 : 3,
                          height: 14,
                          margin: const EdgeInsets.only(left: 2),
                          color: i % 3 == 0
                              ? AppColors.terracotta
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                value: totalCountText,
                label: 'Strategies',
                accentColor: AppColors.green,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                value: publishedCountText,
                label: 'Published',
                accentColor: AppColors.burgundy,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                value: starsEarnedText,
                label: 'Stars earned',
                accentColor: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const StrategySectionHeading(title: 'Strategies'),
        const SizedBox(height: 10),
        _ProfileNavCard(
          iconPath: 'assets/icons/nav_strategies.svg',
          title: 'My Strategies / Plans',
          subtitle: 'Browse the plans you’ve created or shared.',
          onTap: () => context.push('/profile/mine'),
        ),
        const SizedBox(height: 10),
        _ProfileNavCard(
          iconPath: 'assets/icons/star.svg',
          title: 'Starred Strategies',
          subtitle: 'Revisit the clears you’ve saved.',
          onTap: () => context.push('/profile/starred'),
        ),
        const SizedBox(height: 22),
        const StrategySectionHeading(title: 'Account & App Info'),
        const SizedBox(height: 10),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ACCOUNT', style: AppTypography.eyebrow),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Email', style: AppTypography.label),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            email,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.surfaceAlt),
              const Padding(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('APP INFO', style: AppTypography.eyebrow),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('App name', style: AppTypography.label),
                        Text('DrDoctor', style: AppTypography.bodyMuted),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Version', style: AppTypography.label),
                        Text('1.0.0', style: AppTypography.bodyMuted),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const AppCard(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unofficial fan project', style: AppTypography.eyebrow),
              SizedBox(height: 4),
              Text(
                'DrDoctor is not affiliated with Hypergryph (HG) or Yostar. Arknights and related assets belong to their respective rights holders.',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: AppColors.background,
          child: InkWell(
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.burgundy, width: 2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Log out',
                style: AppTypography.button.copyWith(color: AppColors.burgundy),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.accentColor,
  });

  final String value;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: accentColor, width: 3)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTypography.sectionTitle),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _ProfileNavCard extends StatelessWidget {
  const _ProfileNavCard({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: AppColors.surfaceAlt, width: 1.5),
            ),
            padding: const EdgeInsets.all(7),
            child: SvgPicture.asset(
              iconPath,
              colorFilter: const ColorFilter.mode(
                AppColors.terracotta,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.terracotta),
        ],
      ),
    );
  }
}
