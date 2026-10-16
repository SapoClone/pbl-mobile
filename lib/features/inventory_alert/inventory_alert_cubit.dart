import 'package:flutter_bloc/flutter_bloc.dart';

import 'inventory_alert_state.dart';

class InventoryAlertCubit extends Cubit<InventoryAlertState> {
  InventoryAlertCubit({this.branch}) : super(const InventoryAlertState());

  final String? branch;

  Future<void> loadAlerts() async {
    emit(
      state.copyWith(status: InventoryAlertStatus.loading, clearError: true),
    );

    // TODO: Replace mock data with InventoryRepository.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    const allAlerts = [
      LowStockAlertItem(
        id: 'AL-001',
        name: 'Quần Jean',
        variant: 'Size M',
        sku: 'JEAN-01-M',
        currentStock: 3,
        threshold: 5,
        warehouse: 'Hải Châu',
      ),
      LowStockAlertItem(
        id: 'AL-002',
        name: 'Áo Polo Black',
        variant: 'Size L',
        sku: 'POLO-BL-L',
        currentStock: 2,
        threshold: 10,
        warehouse: 'Hải Châu',
      ),
      LowStockAlertItem(
        id: 'AL-003',
        name: 'Váy nữ',
        variant: 'Size S',
        sku: 'VAY-NU-S',
        currentStock: 4,
        threshold: 5,
        warehouse: 'Thanh Khê',
      ),
      LowStockAlertItem(
        id: 'AL-004',
        name: 'Áo hoodie',
        variant: 'Size L',
        sku: 'HOODIE-L',
        currentStock: 1,
        threshold: 5,
        warehouse: 'Sơn Trà',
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
