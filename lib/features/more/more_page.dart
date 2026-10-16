import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';

const _blue = Color(0xFF0B6EF3);
const _blueLight = Color(0xFFEAF3FF);
const _background = Color(0xFFF6F8FC);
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
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Quản lý',
          style: TextStyle(
            fontFamily: _fontFamily,
            color: _textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Quản lý cửa hàng',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.inventory_2_outlined,
            title: 'Sản phẩm',
            subtitle: 'Danh sách và thông tin chi tiết sản phẩm',
            onTap: () => context.pushNamed(AppRouteName.productManagement),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.warehouse_outlined,
            title: 'Tồn kho',
            subtitle: canManageMultipleBranches
                ? 'Tổng quan và tồn kho theo chi nhánh'
                : 'Tồn kho tại chi nhánh đang quản lý',
            onTap: () => context.pushNamed(AppRouteName.inventoryManagement),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.fact_check_outlined,
            title: 'Kiểm kho',
            subtitle: 'Quét sản phẩm và đối chiếu số lượng thực tế',
            onTap: () => context.pushNamed(AppRouteName.stocktake),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.warning_amber_rounded,
            title: 'Cảnh báo tồn kho',
            subtitle: 'Sản phẩm sắp hết và cần nhập thêm',
            onTap: () => context.pushNamed(AppRouteName.lowStockAlerts),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.people_outline_rounded,
            title: 'Khách hàng',
            subtitle: 'Danh sách và lịch sử mua hàng',
            onTap: () => context.pushNamed(AppRouteName.customerManagement),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tài khoản & tiện ích',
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
            title: 'Thông báo',
            subtitle: 'Đơn hàng, tồn kho và hoạt động cửa hàng',
            onTap: () => context.pushNamed(AppRouteName.notifications),
          ),
          const SizedBox(height: 10),
          _ManagementTile(
            icon: Icons.person_outline_rounded,
            title: 'Tài khoản',
            subtitle: canManageMultipleBranches
                ? 'Hồ sơ, chi nhánh và bảo mật'
                : 'Hồ sơ và bảo mật tài khoản',
            onTap: () => context.pushNamed(AppRouteName.profile),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 70,
          backgroundColor: Colors.white,
          indicatorColor: _blueLight,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontFamily: _fontFamily,
              color: states.contains(WidgetState.selected)
                  ? _blue
                  : _textSecondary,
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w400,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? _blue
                  : _textSecondary,
              size: 22,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: 4,
          onDestinationSelected: (index) {
            if (index == 0) context.goNamed(AppRouteName.home);
            if (index == 1) context.goNamed(AppRouteName.orderManagement);
            if (index == 3) context.goNamed(AppRouteName.reports);
            if (index != 0 && index != 1 && index != 3 && index != 4) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('This feature is under development.'),
                    duration: Duration(seconds: 1),
                  ),
                );
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Scan',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'More',
            ),
          ],
        ),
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
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _blueLight,
                  borderRadius: BorderRadius.circular(11),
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
