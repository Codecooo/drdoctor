import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Bottom navigation bar matching the exported `#E7D3C9` shell and SVG icons.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(label: 'Home', iconPath: 'assets/icons/nav_home.svg'),
    _NavItem(
      label: 'Planner',
      iconPath: 'assets/icons/nav_planner.svg',
      selectedIconPath: 'assets/icons/nav_planner_selected.svg',
    ),
    _NavItem(label: 'Search', iconPath: 'assets/icons/nav_search.svg'),
    _NavItem(label: 'Strategies', iconPath: 'assets/icons/nav_strategies.svg'),
    _NavItem(label: 'Profile', iconPath: 'assets/icons/nav_profile.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navBar,
        border: Border(top: BorderSide(color: AppColors.gold, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final iconAsset = isSelected && item.selectedIconPath != null
                  ? item.selectedIconPath!
                  : item.iconPath;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: isSelected
                          ? BoxDecoration(
                              color: AppColors.terracotta,
                              borderRadius: BorderRadius.circular(8),
                            )
                          : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            iconAsset,
                            width: 24,
                            height: 24,
                            colorFilter: ColorFilter.mode(
                              isSelected
                                  ? AppColors.background
                                  : AppColors.terracotta,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              color: isSelected
                                  ? AppColors.background
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.iconPath,
    this.selectedIconPath,
  });

  final String label;
  final String iconPath;
  final String? selectedIconPath;
}
