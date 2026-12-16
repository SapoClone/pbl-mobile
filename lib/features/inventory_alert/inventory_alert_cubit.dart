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

    final api = _apiService;
    if (api == null) {
      emit(
        state.copyWith(
          status: InventoryAlertStatus.failure,
          errorMessage: 'Inventory API is not configured.',
        ),
      );
      return;
    }

    try {
      final responses = await Future.wait([
        api.getStockLevels(page: 1, limit: 100, level: 'below_min'),
        api.getStockSummary(),
      ]);
      final warehouseRows = await api.getWarehouses(kind: 'BRANCH');
      final rows = <Map<String, dynamic>>[...apiItems(responses[0])];
      final pagination = apiMap(responses[0]['pagination']);
      final totalPages = apiNumber(pagination, ['totalPages'], 1).toInt();
      for (var page = 2; page <= totalPages; page++) {
        final response = await api.getStockLevels(
          page: page,
          limit: 100,
          level: 'below_min',
        );
        rows.addAll(apiItems(response));
      }

      final branchNames = <String, String>{
        for (final row in apiItems({'data': responses[1]['byBranch']}))
          apiString(row, ['branchId']): apiString(row, ['branchName']),
      };
      final warehouseIds = <String, String>{
        for (final row in apiItems({'data': warehouseRows}))
          apiString(row, ['branchId']): apiString(row, ['id']),
      };
      final alerts = rows
          .map((raw) {
            final branchId = apiString(raw, ['branchId']);
            return LowStockAlertItem(
              id: apiString(raw, ['variantId', 'skuId', 'id']),
              name: apiString(raw, ['name', 'productName']),
              variant: apiString(raw, ['variantLabel', 'variantName']),
              sku: apiString(raw, ['sku', 'skuCode']),
              currentStock: apiNumber(raw, ['available', 'onHand']).toInt(),
              onHand: apiNumber(raw, ['onHand', 'available']).toInt(),
              reserved: apiNumber(raw, ['reserved']).toInt(),
              threshold: apiNumber(raw, [
                'minQuantity',
                'minimumStock',
              ]).toInt(),
              warehouse: apiString(raw, [
                'branchName',
                'warehouseName',
              ], branchNames[branchId] ?? branchId),
              warehouseId: warehouseIds[branchId],
              barcode: apiString(raw, ['barcode']),
            );
          })
          .where((item) => branch == null || item.warehouse == branch)
          .toList(growable: false);

      emit(
        state.copyWith(status: InventoryAlertStatus.success, alerts: alerts),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: InventoryAlertStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }
}
