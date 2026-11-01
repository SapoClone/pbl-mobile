import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'inventory_alert_state.dart';

class InventoryAlertCubit extends Cubit<InventoryAlertState> {
  InventoryAlertCubit({this.branch, ApiService? apiService})
    : _apiService = apiService,
      super(const InventoryAlertState());

  final String? branch;
  final ApiService? _apiService;

  Future<void> loadAlerts() async {
    emit(
      state.copyWith(status: InventoryAlertStatus.loading, clearError: true),
    );

    if (_apiService != null) {
      try {
        final response = await _apiService.getStockLevels(level: 'below_min');
        final alerts = apiItems(response)
            .map((raw) {
              return LowStockAlertItem(
                id: apiString(raw, ['id', 'variantId', 'skuId']),
                name: apiString(raw, ['name', 'productName']),
                variant: apiString(raw, ['variantName'], 'Variant'),
                sku: apiString(raw, ['sku', 'skuCode']),
                currentStock: apiNumber(raw, ['available', 'onHand']).toInt(),
                threshold: apiNumber(raw, [
                  'minQuantity',
                  'minimumStock',
                ]).toInt(),
                warehouse: apiString(raw, ['branchName', 'warehouseName']),
              );
            })
            .toList(growable: false);
        emit(
          state.copyWith(
            status: InventoryAlertStatus.success,
            alerts: branch == null
                ? alerts
                : alerts.where((item) => item.warehouse == branch).toList(),
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            status: InventoryAlertStatus.failure,
            errorMessage: apiError(error),
          ),
        );
      }
      return;
    }

    // TODO: Replace mock data with InventoryRepository.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    const allAlerts = [
      LowStockAlertItem(
        id: 'AL-001',
        name: 'Classic Jeans',
        variant: 'Size M',
        sku: 'JEAN-01-M',
        currentStock: 3,
        threshold: 5,
        warehouse: 'Downtown',
      ),
      LowStockAlertItem(
        id: 'AL-002',
        name: 'Black Polo Shirt',
        variant: 'Size L',
        sku: 'POLO-BL-L',
        currentStock: 2,
        threshold: 10,
        warehouse: 'Downtown',
      ),
      LowStockAlertItem(
        id: 'AL-003',
        name: 'Summer Dress',
        variant: 'Size S',
        sku: 'VAY-NU-S',
        currentStock: 4,
        threshold: 5,
        warehouse: 'Westside',
      ),
      LowStockAlertItem(
        id: 'AL-004',
        name: 'Essential Hoodie',
        variant: 'Size L',
        sku: 'HOODIE-L',
        currentStock: 1,
        threshold: 5,
        warehouse: 'Riverside',
      ),
    ];
    emit(
      state.copyWith(
        status: InventoryAlertStatus.success,
        alerts: branch == null
            ? allAlerts
            : allAlerts.where((item) => item.warehouse == branch).toList(),
      ),
    );
  }
}
