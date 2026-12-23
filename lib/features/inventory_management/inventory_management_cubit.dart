import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'inventory_management_state.dart';

class InventoryManagementCubit extends Cubit<InventoryManagementState> {
  InventoryManagementCubit({
    String initialWarehouse = 'All warehouses',
    String? branchId,
    ApiService? apiService,
  }) : _apiService = apiService,
       _branchId = branchId,
       super(InventoryManagementState(selectedWarehouse: initialWarehouse));

  final ApiService? _apiService;
  final String? _branchId;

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
      // Summary enriches the warehouse balances, but is not required to show them.
      var summary = <String, dynamic>{};
      try {
        summary = await api.getStockSummary(branchId: _branchId);
      } catch (_) {
        // Warehouse balances remain the source for inventory rows.
      }
      final warehouseRows = apiItems({
        'data': await api.getWarehouses(branchId: _branchId),
      });

      final metadataByVariant = <String, Map<String, dynamic>>{};
      final variants = <Map<String, dynamic>>[];
      final firstVariantPage = await api.getProductVariants(
        page: 1,
        limit: 100,
      );
      variants.addAll(apiItems(firstVariantPage));
      final variantPagination = apiMap(firstVariantPage['pagination']);
      final variantTotalPages = apiNumber(variantPagination, [
        'totalPages',
      ], 1).toInt();
      for (var page = 2; page <= variantTotalPages; page++) {
        variants.addAll(
          apiItems(await api.getProductVariants(page: page, limit: 100)),
        );
      }
      for (final variant in variants) {
        final variantId = apiString(variant, ['variantId', 'id']);
        if (variantId.isNotEmpty)
          metadataByVariant.putIfAbsent(variantId, () => variant);
      }

      final items = <InventoryItem>[];
      final activeWarehouses = warehouseRows.where((warehouse) {
        final status = apiString(warehouse, ['status'], 'ACTIVE').toUpperCase();
        final kind = apiString(warehouse, ['kind'], 'BRANCH').toUpperCase();
        return status == 'ACTIVE' && kind == 'BRANCH';
      });
      for (final warehouse in activeWarehouses) {
        final warehouseId = apiString(warehouse, ['id']);
        if (warehouseId.isEmpty) continue;
        final stockRows = <Map<String, dynamic>>[];
        final firstPage = await api.getWarehouseStocks(
          warehouseId: warehouseId,
          page: 1,
          limit: 100,
        );
        stockRows.addAll(apiItems(firstPage));
        final pagination = apiMap(firstPage['pagination']);
        final pages = apiNumber(pagination, ['totalPages'], 1).toInt();
        for (var page = 2; page <= pages; page++) {
          stockRows.addAll(
            apiItems(
              await api.getWarehouseStocks(
                warehouseId: warehouseId,
                page: page,
                limit: 100,
              ),
            ),
          );
        }
        final thresholds = apiItems({
          'data': await api.getWarehouseStockThresholds(
            warehouseId: warehouseId,
          ),
        });
        final balancesBySku = {
          for (final row in stockRows) apiString(row, ['skuId']): row,
        };
        final thresholdsBySku = {
          for (final row in thresholds) apiString(row, ['skuId']): row,
        };
        final skuIds = {...balancesBySku.keys, ...thresholdsBySku.keys}
          ..remove('');
        for (final skuId in skuIds) {
          final balance = balancesBySku[skuId] ?? const <String, dynamic>{};
          final threshold = thresholdsBySku[skuId] ?? balance;
          final variant = metadataByVariant[skuId] ?? const <String, dynamic>{};
          items.add(
            InventoryItem(
              productId: '$skuId:$warehouseId',
              name: apiString(variant, [
                'name',
                'productName',
              ], 'Unnamed product'),
              sku: apiString(variant, ['skuCode', 'sku']),
              warehouse: apiString(balance, [
                'warehouseName',
              ], apiString(warehouse, ['name', 'code'])),
              quantity: apiNumber(balance, ['onHandQty']).toInt(),
              minimumStock: apiNumber(threshold, ['minQty']).toInt(),
              costPrice: apiNumber(balance, ['avgUnitCost']).toInt(),
              variantId: skuId,
              warehouseId: warehouseId,
              stockGroupKey: '$skuId:$warehouseId',
              barcode: apiString(variant, ['barcode']),
              reserved: apiNumber(balance, ['reservedQty']).toInt(),
            ),
          );
        }
      }

      final availableByStockGroup = <String, int>{};
      for (final item in items) {
        final key = item.effectiveStockGroupKey;
        availableByStockGroup.update(
          key,
          (current) => current + item.availableQuantity,
          ifAbsent: () => item.availableQuantity,
        );
      }
      for (var index = 0; index < items.length; index++) {
        final item = items[index];
        final key = item.effectiveStockGroupKey;
        items[index] = item.copyWith(
          groupAvailableQuantity: availableByStockGroup[key],
        );
      }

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
