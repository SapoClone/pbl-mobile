import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../common/widgets/app_bottom_navigation.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final canManageMultipleBranches =
        getIt<AuthenticationRepository>().canManageMultipleBranches;
    final auth = getIt<AuthenticationRepository>();
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 78,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Management',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Downtown Store',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Store management',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (auth.hasPermission('products.view')) ...[
            _ManagementTile(
              icon: Icons.inventory_2_outlined,
              title: 'Products',
              subtitle: 'Product catalog and stock levels',
              onTap: () => context.pushNamed(AppRouteName.productManagement),
            ),
            const SizedBox(height: 10),
          ],
          if (auth.hasPermission('inventory.view')) ...[
            _ManagementTile(
              icon: Icons.warehouse_outlined,
              title: 'Inventory',
              subtitle: canManageMultipleBranches
                  ? 'Overview and inventory by branch'
                  : 'Inventory at your managed branch',
              onTap: () => context.pushNamed(AppRouteName.inventoryManagement),
            ),
            const SizedBox(height: 10),
          ],
          if (auth.hasPermission('inventory.create')) ...[
            _ManagementTile(
              icon: Icons.fact_check_outlined,
              title: 'Stocktake',
              subtitle: 'Scan products and verify physical quantities',
              onTap: () => context.pushNamed(AppRouteName.stocktake),
            ),
            const SizedBox(height: 10),
          ],
          if (auth.hasPermission('inventory.view')) ...[
            _ManagementTile(
              icon: Icons.warning_amber_rounded,
              title: 'Inventory alerts',
              subtitle: 'Low-stock products that need replenishment',
              onTap: () => context.pushNamed(AppRouteName.lowStockAlerts),
            ),
            const SizedBox(height: 10),
          ],
          if (auth.hasPermission('customers.view'))
            _ManagementTile(
              icon: Icons.people_outline_rounded,
              title: 'Customers',
              subtitle: 'Customer list and purchase history',
              onTap: () => context.pushNamed(AppRouteName.customerManagement),
            ),
          const SizedBox(height: 18),
          const Text(
            'Account & utilities',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Orders, inventory, and store activity',
            onTap: () => context.pushNamed(AppRouteName.notifications),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.person_outline_rounded,
            title: 'Account',
            subtitle: canManageMultipleBranches
                ? 'Profile, branches, and security'
                : 'Profile and account security',
            onTap: () => context.pushNamed(AppRouteName.profile),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 4,
        onSelected: (index) {
          if (index == 0) context.goNamed(AppRouteName.home);
          if (index == 1) context.goNamed(AppRouteName.orderManagement);
          if (index == 2) context.pushNamed(AppRouteName.productScan);
          if (index == 3) context.goNamed(AppRouteName.reports);
        },
      ),
    );
  }
}

class _ManagementTile extends StatelessWidget {
  const _ManagementTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _blueLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _blue, size: 24),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
