import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';

/// Wraps screen content with the exported `paper_grid.svg` at reduced opacity.
class AppPaperBackground extends StatelessWidget {
  const AppPaperBackground({
    super.key,
    required this.child,
    this.opacity = 0.45,
  });

  final Widget child;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Opacity(
                  opacity: opacity,
                  child: SvgPicture.asset(
                    'assets/icons/paper_grid.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
