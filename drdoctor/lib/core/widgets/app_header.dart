import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Signature DrDoctor screen header with Outfit bold title and 3-color bar.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.pageTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
          const SizedBox(height: 8),
          const _TriColorBar(),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Text(subtitle!, style: AppTypography.bodyMuted),
          ],
        ],
      ),
    );
  }
}

class _TriColorBar extends StatelessWidget {
  const _TriColorBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 3,
      child: Row(
        children: [
          Expanded(child: Container(color: AppColors.green)),
          Expanded(child: Container(color: AppColors.burgundy)),
          Expanded(child: Container(color: AppColors.gold)),
        ],
      ),
    );
  }
}
