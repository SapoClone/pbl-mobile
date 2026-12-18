import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import '../inventory_management/inventory_management_state.dart';
import 'inventory_alert_cubit.dart';
import 'inventory_alert_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _orange = Color(0xFFFF8A3D);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

class InventoryAlertPage extends StatelessWidget {
  const InventoryAlertPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => InventoryAlertCubit(
        branch: auth.activeBranchName,
        branchId: auth.activeBranchId,
        branchName: auth.activeBranchName,
        apiService: getIt<ApiService>(),
      )..loadAlerts(),
      child: const _InventoryAlertView(),
    );
  }
}

class _InventoryAlertView extends StatelessWidget {
  const _InventoryAlertView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryAlertCubit, InventoryAlertState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: const Text(
              'Inventory alerts',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body:
              state.status == InventoryAlertStatus.loading &&
                  state.alerts.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : RefreshIndicator(
                  color: _blue,
                  onRefresh: context.read<InventoryAlertCubit>().loadAlerts,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(14),
                    children: [
                      if (state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(color: _red),
                          ),
                        ),
                      if (state.alerts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text('No low-stock items found.'),
                          ),
                        )
                      else
                        ...state.alerts.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _AlertCard(item: item),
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

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.item});

  final LowStockAlertItem item;

  @override
  Widget build(BuildContext context) {
    final critical = item.currentStock <= 2;
    final color = critical ? _red : _orange;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        onTap: () => context.pushNamed(
          AppRouteName.inventoryDetail,
          extra: InventoryItem(
            productId: item.id,
            name: '${item.name} - ${item.variant}',
            sku: item.sku,
            warehouse: item.warehouse,
            quantity: item.onHand,
            minimumStock: item.threshold,
            costPrice: 0,
            variantId: item.id,
            warehouseId: item.warehouseId,
            barcode: item.barcode,
            reserved: item.reserved,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.name} - ${item.variant}',
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Remaining: ${item.currentStock}',
                          style: TextStyle(
                            fontFamily: _fontFamily,
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          '•',
                          style: TextStyle(color: _textSecondary),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          'Threshold: ${item.threshold}',
                          style: const TextStyle(
                            fontFamily: _fontFamily,
                            color: _textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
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
