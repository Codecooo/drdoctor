import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class AuthCheckpointCard extends StatelessWidget {
  const AuthCheckpointCard({
    super.key,
    required this.stepLabel,
    required this.eyebrow,
    required this.headline,
    required this.description,
    required this.passLabel,
  });

  final String stepLabel;
  final String eyebrow;
  final String headline;
  final String description;
  final String passLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.green,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DOCTOR CHECKPOINT',
                  style: AppTypography.bannerHeader,
                ),
                Text(stepLabel, style: AppTypography.bannerHeader),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow, style: AppTypography.eyebrow),
                const SizedBox(height: 6),
                Text(headline, style: AppTypography.heroTitle),
                const SizedBox(height: 8),
                Text(description, style: AppTypography.bodyMuted),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'DRDOCTOR / COMMUNITY ACCESS',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.eyebrow,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  passLabel,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthModeTabs extends StatelessWidget {
  const AuthModeTabs({
    super.key,
    required this.isLoginSelected,
    required this.onSelectLogin,
    required this.onSelectRegister,
  });

  final bool isLoginSelected;
  final VoidCallback onSelectLogin;
  final VoidCallback onSelectRegister;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TabButton(
            label: 'Log in',
            selected: isLoginSelected,
            onTap: onSelectLogin,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TabButton(
            label: 'Register',
            selected: !isLoginSelected,
            onTap: onSelectRegister,
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.green : AppColors.background,
      child: InkWell(
        onTap: selected ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.terracotta,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: selected ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthFieldTip extends StatelessWidget {
  const AuthFieldTip({super.key, required this.tip});

  final String tip;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      backgroundColor: AppColors.sageLight,
      borderColor: AppColors.green,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FIELD TIP  ', style: AppTypography.eyebrow),
          Expanded(child: Text(tip, style: AppTypography.body)),
        ],
      ),
    );
  }
}
