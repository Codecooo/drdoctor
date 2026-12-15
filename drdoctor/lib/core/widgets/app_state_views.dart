import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import 'app_button.dart';
import 'app_card.dart';

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message = 'Loading…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(message, style: AppTypography.bodyMuted),
          ],
        ),
      ),
    );
  }
}

class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NO RECORDS', style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text(title, style: AppTypography.sectionTitle),
              const SizedBox(height: 6),
              Text(message, style: AppTypography.bodyMuted),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  expanded: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.title = 'Unable to load data',
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          borderColor: AppColors.burgundy,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('COMMUNICATION ERROR', style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text(title, style: AppTypography.sectionTitle),
              const SizedBox(height: 6),
              Text(message, style: AppTypography.bodyMuted),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                AppButton(
                  label: 'Retry',
                  onPressed: onRetry,
                  variant: AppButtonVariant.danger,
                  expanded: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppUnauthorizedView extends StatelessWidget {
  const AppUnauthorizedView({
    super.key,
    required this.onSignIn,
    this.title = 'Sign in required',
    this.message = 'Log in with your Doctor account to access this section.',
  });

  final String title;
  final String message;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DOCTOR CHECKPOINT', style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text(title, style: AppTypography.sectionTitle),
              const SizedBox(height: 6),
              Text(message, style: AppTypography.bodyMuted),
              const SizedBox(height: 16),
              AppButton(label: 'Log in', onPressed: onSignIn, expanded: false),
            ],
          ),
        ),
      ),
    );
  }
}
