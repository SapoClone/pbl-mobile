import 'package:flutter/material.dart';

import '../resources/app_colors.dart';
import '../resources/app_theme.dart';
import '../../core/di/di.dart';
import '../../features/authentication/data/repository/authentication_repository.dart';

/// Compact floating navigation shared by the five primary workspaces.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items =
      <
        ({
          IconData icon,
          IconData selectedIcon,
          String label,
          String? permission,
        })
      >[
        (
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: 'Home',
          permission: 'dashboard.view',
        ),
        (
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          label: 'Orders',
          permission: 'orders.view',
        ),
        (
          icon: Icons.qr_code_scanner_rounded,
          selectedIcon: Icons.qr_code_scanner_rounded,
          label: 'Scan',
          permission: 'products.view',
        ),
        (
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          label: 'Reports',
          permission: 'reports.view',
        ),
        (
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view_rounded,
          label: 'More',
          permission: null,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    final visibleItems = [
      for (var i = 0; i < _items.length; i++)
        if (_items[i].permission == null ||
            auth.hasPermission(_items[i].permission!))
          (index: i, item: _items[i]),
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Material(
        color: const Color(0xFF073D34),
        elevation: 10,
        shadowColor: const Color(0x33073D34),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(visibleItems.length, (position) {
              final index = visibleItems[position].index;
              final item = visibleItems[position].item;
              final selected = index == selectedIndex;
              return Expanded(
                child: Semantics(
                  selected: selected,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.brand
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              selected ? item.selectedIcon : item.icon,
                              size: 20,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFFB7D2CB),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFFB7D2CB),
                                fontSize: 8.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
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
