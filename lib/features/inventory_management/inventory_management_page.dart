import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'inventory_management_cubit.dart';
import 'inventory_management_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _orange = Color(0xFFFF8A3D);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

class InventoryManagementPage extends StatelessWidget {
  const InventoryManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => InventoryManagementCubit(
        initialWarehouse: auth.activeBranchName,
        branchId: auth.activeBranchId,
        apiService: getIt<ApiService>(),
      )..loadInventory(),
      child: const _InventoryOverviewView(),
    );
  }
}

class _InventoryOverviewView extends StatelessWidget {
  const _InventoryOverviewView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryManagementCubit, InventoryManagementState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            toolbarHeight: 76,
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inventory',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  state.selectedWarehouse,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => context.pushNamed(AppRouteName.inventoryList),
                icon: const Icon(Icons.list_alt_rounded, color: _blue),
              ),
            ],
          ),
          body:
              state.status == InventoryManagementStatus.loading &&
                  state.items.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : RefreshIndicator(
                  color: _blue,
                  onRefresh: context
                      .read<InventoryManagementCubit>()
                      .loadInventory,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    children: [
                      if (state.errorMessage != null) ...[
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: _red),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _InventoryTotalCard(value: state.skuCount),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              label: 'Low stock',
                              value: state.lowStockCount.toString(),
                              color: _orange,
                              background: const Color(0xFFFFF7EC),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _MetricCard(
                              label: 'Out of stock',
                              value: state.outOfStockCount.toString(),
                              color: _red,
                              background: const Color(0xFFFFF0F1),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _MetricCard(
                              label: 'Inventory value',
                              value:
                                  'VND ${NumberFormat.compact(locale: 'en').format(state.totalValue)}',
                              color: _blue,
                              background: AppColors.brandLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _BranchStockCard(items: state.items),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.pushNamed(AppRouteName.inventoryList),
                          icon: const Icon(Icons.inventory_2_outlined),
                          label: const Text('View inventory list'),
                          style: FilledButton.styleFrom(backgroundColor: _blue),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _InventoryTotalCard extends StatelessWidget {
  const _InventoryTotalCard({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF078A67), Color(0xFF14B486)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22078A67),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total products in stock',
                  style: TextStyle(
                    color: Color(0xD9FFFFFF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0x28FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _fontFamily,
              color: _textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontFamily: _fontFamily,
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchStockCard extends StatelessWidget {
  const _BranchStockCard({required this.items});

  final List<InventoryItem> items;

  @override
  Widget build(BuildContext context) {
    final unitsByBranch = <String, int>{};
    for (final item in items) {
      unitsByBranch.update(
        item.warehouse,
        (units) => units + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    final branches = unitsByBranch.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalUnits = branches.fold<int>(
      0,
      (total, branch) => total + branch.value,
    );
    const colors = [_blue, _green, _red, _orange];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Inventory by branch', style: _labelStyle),
          const SizedBox(height: 15),
          if (branches.isEmpty)
            const Text('No branch stock data available.', style: _labelStyle),
          ...branches.indexed.map((entry) {
            final (index, branch) = entry;
            final share = totalUnits == 0 ? 0.0 : branch.value / totalUnits;
            final color = colors[index % colors.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(branch.key)),
                      Text('${branch.value} units', style: _labelStyle),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: share,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(5),
                    color: color,
                    backgroundColor: _border,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

const _labelStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 12,
  fontWeight: FontWeight.w700,
);
