import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'inventory_management_state.dart';

class InventoryManagementCubit extends Cubit<InventoryManagementState> {
  InventoryManagementCubit({
    String initialWarehouse = 'All warehouses',
    ApiService? apiService,
  }) : _apiService = apiService,
       super(InventoryManagementState(selectedWarehouse: initialWarehouse));

  final ApiService? _apiService;

  Future<void> loadInventory() async {
    emit(
      state.copyWith(
        status: InventoryManagementStatus.loading,
        clearError: true,
      ),
    );

    final api = _apiService;
    if (api == null) {
      emit(
        state.copyWith(
          status: InventoryManagementStatus.failure,
          errorMessage: 'Inventory API is not configured.',
        ),
      );
      return;
    }

    try {
      final responses = await Future.wait([
        api.getStockLevels(page: 1, limit: 100),
        api.getStockSummary(),
      ]);
      final warehouseRows = await api.getWarehouses(kind: 'BRANCH');
      final summary = responses[1];
      final rawStockRows = <Map<String, dynamic>>[...apiItems(responses[0])];
      final firstPagePagination = apiMap(responses[0]['pagination']);
      final totalPages = apiNumber(firstPagePagination, [
        'totalPages',
      ], 1).toInt();
      for (var page = 2; page <= totalPages; page++) {
        final response = await api.getStockLevels(page: page, limit: 100);
        rawStockRows.addAll(apiItems(response));
      }

      final warehouseByBranch = <String, String>{
        for (final warehouse in apiItems({'data': warehouseRows}))
          apiString(warehouse, ['branchId']): apiString(warehouse, ['id']),
      };
      final branchNameById = <String, String>{
        for (final branch in apiItems({'data': summary['byBranch']}))
          apiString(branch, ['branchId']): apiString(branch, ['branchName']),
      };
      final items = rawStockRows
          .map((raw) {
            final branchId = apiString(raw, ['branchId', 'warehouseId']);
            final variantId = apiString(raw, ['variantId', 'skuId', 'id']);
            return InventoryItem(
              productId: branchId.isEmpty ? variantId : '$variantId:$branchId',
              name: apiString(raw, ['name', 'productName'], 'Unnamed product'),
              sku: apiString(raw, ['sku', 'skuCode']),
              warehouse: apiString(raw, [
                'branchName',
                'warehouseName',
              ], branchNameById[branchId] ?? branchId),
              quantity: apiNumber(raw, ['onHand', 'available']).toInt(),
              minimumStock: apiNumber(raw, [
                'minQuantity',
                'minimumStock',
              ]).toInt(),
              costPrice: apiNumber(raw, [
                'averageCost',
                'costPrice',
                'unitCost',
              ]).toInt(),
              variantId: variantId,
              warehouseId: apiString(raw, [
                'warehouseId',
              ], warehouseByBranch[branchId] ?? ''),
              barcode: apiString(raw, ['barcode']),
              reserved: apiNumber(raw, ['reserved']).toInt(),
            );
          })
          .toList(growable: false);

      emit(
        state.copyWith(
          status: InventoryManagementStatus.success,
          items: items,
          reportedSkuCount: apiNumber(summary, ['skuCount']).toInt(),
          reportedLowStockCount: apiNumber(summary, [
            'belowMinCount',
            'lowStockCount',
          ]).toInt(),
          reportedOutOfStockCount: apiNumber(summary, [
            'outOfStockCount',
          ]).toInt(),
          reportedTotalValue: apiNumber(summary, ['stockValue']).toInt(),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: InventoryManagementStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  void searchChanged(String value) {
    emit(state.copyWith(searchQuery: value));
  }

  void filterChanged(InventoryFilter value) {
    emit(state.copyWith(selectedFilter: value));
  }

  void warehouseChanged(String value) {
    emit(state.copyWith(selectedWarehouse: value));
  }

  void prepareAdjustment(InventoryItem item) {
    emit(
      state.copyWith(
        adjustmentItemId: item.productId,
        adjustmentType: StockAdjustmentType.stockIn,
        adjustmentQuantity: '',
        adjustmentNote: '',
        clearAdjustmentError: true,
      ),
    );
  }

  void adjustmentTypeChanged(StockAdjustmentType value) {
    emit(state.copyWith(adjustmentType: value, clearAdjustmentError: true));
  }

  void adjustmentQuantityChanged(String value) {
    emit(state.copyWith(adjustmentQuantity: value, clearAdjustmentError: true));
  }

  void adjustmentNoteChanged(String value) {
    emit(state.copyWith(adjustmentNote: value));
  }

  Future<bool> submitAdjustment() async {
    final itemIndex = state.items.indexWhere(
      (item) => item.productId == state.adjustmentItemId,
    );
    final quantity = int.tryParse(state.adjustmentQuantity.trim());
    if (itemIndex == -1 ||
        quantity == null ||
        quantity < 0 ||
        (quantity == 0 &&
            state.adjustmentType != StockAdjustmentType.correction)) {
      emit(state.copyWith(adjustmentError: 'Enter a quantity greater than 0.'));
      return false;
    }

    final current = state.items[itemIndex];
    final updatedQuantity = switch (state.adjustmentType) {
      StockAdjustmentType.stockIn => current.quantity + quantity,
      StockAdjustmentType.stockOut => current.quantity - quantity,
      StockAdjustmentType.correction => quantity,
    };
    if (updatedQuantity < 0) {
      emit(
        state.copyWith(
          adjustmentError: 'Stock out cannot exceed ${current.quantity}.',
        ),
      );
      return false;
    }

    if (_apiService == null) {
      final items = [...state.items];
      items[itemIndex] = current.copyWith(quantity: updatedQuantity);
      emit(
        state.copyWith(
          items: items,
          clearAdjustmentItem: true,
          clearAdjustmentError: true,
        ),
      );
      return true;
    }
    if ((current.warehouseId ?? '').isEmpty ||
        (current.variantId ?? '').isEmpty) {
      emit(
        state.copyWith(adjustmentError: 'This stock row cannot be adjusted.'),
      );
      return false;
    }
    emit(
      state.copyWith(
        status: InventoryManagementStatus.loading,
        clearAdjustmentError: true,
      ),
    );
    try {
      final qty = quantity.toString();
      final idempotencyKey =
          'mobile-stock-${DateTime.now().microsecondsSinceEpoch}';
      switch (state.adjustmentType) {
        case StockAdjustmentType.stockIn:
          await _apiService.createStockReceipt(
            idempotencyKey: idempotencyKey,
            body: {
              'warehouseId': current.warehouseId,
              'sourceType': 'ADJUSTMENT',
              'autoPost': true,
              'items': [
                {
                  'skuId': current.variantId,
                  'qty': qty,
                  'unitCost': current.costPrice,
                },
              ],
            },
          );
          break;
        case StockAdjustmentType.stockOut:
          await _apiService.createStockIssue(
            idempotencyKey: idempotencyKey,
            body: {
              'warehouseId': current.warehouseId,
              'reasonCode': 'MANUAL_WITHDRAWAL',
              'autoPost': true,
              'items': [
                {'skuId': current.variantId, 'qty': qty},
              ],
            },
          );
          break;
        case StockAdjustmentType.correction:
          final stocktake = apiMap(
            await _apiService.createStocktake(
              body: {
                'warehouseId': current.warehouseId,
                'skuIds': [current.variantId],
                'note': state.adjustmentNote,
              },
            ),
          );
          final stocktakeId = apiString(
            apiMap(stocktake['data'] ?? stocktake),
            ['id'],
          );
          await _apiService.recordStocktakeCounts(
            stocktakeId,
            body: {
              'counts': [
                {'skuId': current.variantId, 'countedQty': qty},
              ],
            },
          );
          await _apiService.approveStocktake(
            stocktakeId,
            body: {
              if (state.adjustmentNote.trim().isNotEmpty)
                'note': state.adjustmentNote.trim(),
            },
          );
          break;
      }
      await loadInventory();
      emit(
        state.copyWith(clearAdjustmentItem: true, clearAdjustmentError: true),
      );
      return true;
    } catch (error) {
      emit(
        state.copyWith(
          status: InventoryManagementStatus.failure,
          adjustmentError: apiError(error),
        ),
      );
      return false;
    }
  }
}
