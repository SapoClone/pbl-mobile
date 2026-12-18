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
      final firstStockPage = await api.getStockLevels(
        page: 1,
        limit: 100,
        branchId: _branchId,
      );
      final rawStockRows = <Map<String, dynamic>>[...apiItems(firstStockPage)];
      final firstPagePagination = apiMap(firstStockPage['pagination']);
      final totalPages = apiNumber(firstPagePagination, [
        'totalPages',
      ], 1).toInt();
      for (var page = 2; page <= totalPages; page++) {
        final response = await api.getStockLevels(
          page: page,
          limit: 100,
          branchId: _branchId,
        );
        rawStockRows.addAll(apiItems(response));
      }

      // Summary and warehouse names enrich the list, but should not prevent
      // the actual stock-level rows from rendering when either endpoint fails.
      var summary = <String, dynamic>{};
      try {
        summary = await api.getStockSummary(branchId: _branchId);
      } catch (_) {
        // Stock-level rows are enough to show the inventory list.
      }
      var warehouseRows = <Map<String, dynamic>>[];
      try {
        warehouseRows = apiItems({
          'data': await api.getWarehouses(kind: 'BRANCH', branchId: _branchId),
        });
      } catch (_) {
        // Branch labels fall back to names included in stock/summary data.
      }

      final rawLotRows = <Map<String, dynamic>>[];
      try {
        final firstLotPage = await api.getStockLots(
          page: 1,
          limit: 100,
          branchId: _branchId,
        );
        rawLotRows.addAll(apiItems(firstLotPage));
        final lotPagination = apiMap(firstLotPage['pagination']);
        final lotTotalPages = apiNumber(lotPagination, [
          'totalPages',
        ], 1).toInt();
        for (var page = 2; page <= lotTotalPages; page++) {
          rawLotRows.addAll(
            apiItems(
              await api.getStockLots(
                page: page,
                limit: 100,
                branchId: _branchId,
              ),
            ),
          );
        }
      } catch (_) {
        // Keep the aggregate inventory visible if the backend has not deployed lot history yet.
      }

      final warehouseByBranch = <String, String>{
        for (final warehouse in warehouseRows)
          apiString(warehouse, ['branchId']): apiString(warehouse, ['id']),
      };
      final branchNameById = <String, String>{
        if (_branchId != null) _branchId: state.selectedWarehouse,
        for (final branch in apiItems({'data': summary['byBranch']}))
          apiString(branch, ['branchId']): apiString(branch, ['branchName']),
      };
      final lotsByStockKey = <String, List<Map<String, dynamic>>>{};
      for (final lot in rawLotRows) {
        final key = _stockKey(
          apiString(lot, ['variantId']),
          apiString(lot, ['branchId']),
        );
        lotsByStockKey.putIfAbsent(key, () => []).add(lot);
      }
      final items = <InventoryItem>[];
      final seenStockKeys = <String>{};
      for (final raw in rawStockRows) {
        final branchId = apiString(raw, ['branchId', 'warehouseId']);
        final variantId = apiString(raw, ['variantId', 'skuId', 'id']);
        final key = _stockKey(variantId, branchId);
        seenStockKeys.add(key);
        final matchingLots = lotsByStockKey[key];
        if (matchingLots == null || matchingLots.isEmpty) {
          items.add(
            _inventoryItemFromStock(
              raw,
              branchId: branchId,
              variantId: variantId,
              branchNameById: branchNameById,
              warehouseByBranch: warehouseByBranch,
            ),
          );
          continue;
        }
        for (final lot in matchingLots) {
          items.add(
            _inventoryItemFromLot(
              lot,
              branchName: branchNameById[branchId] ?? branchId,
              warehouseId: warehouseByBranch[branchId] ?? '',
              fallback: raw,
            ),
          );
        }
      }
      for (final lot in rawLotRows) {
        final branchId = apiString(lot, ['branchId']);
        final variantId = apiString(lot, ['variantId']);
        final key = _stockKey(variantId, branchId);
        if (seenStockKeys.contains(key)) continue;
        seenStockKeys.add(key);
        items.add(
          _inventoryItemFromLot(
            lot,
            branchName: branchNameById[branchId] ?? branchId,
            warehouseId: warehouseByBranch[branchId] ?? '',
          ),
        );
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

  String _stockKey(String variantId, String branchId) => '$variantId:$branchId';

  InventoryItem _inventoryItemFromStock(
    Map<String, dynamic> raw, {
    required String branchId,
    required String variantId,
    required Map<String, String> branchNameById,
    required Map<String, String> warehouseByBranch,
  }) {
    return InventoryItem(
      productId: _stockKey(variantId, branchId),
      name: apiString(raw, ['name', 'productName'], 'Unnamed product'),
      sku: apiString(raw, ['sku', 'skuCode']),
      warehouse: apiString(raw, [
        'branchName',
        'warehouseName',
      ], branchNameById[branchId] ?? branchId),
      quantity: apiNumber(raw, ['onHand', 'available']).toInt(),
      minimumStock: apiNumber(raw, ['minQuantity', 'minimumStock']).toInt(),
      costPrice: apiNumber(raw, [
        'averageCost',
        'costPrice',
        'unitCost',
      ]).toInt(),
      variantId: variantId,
      warehouseId: apiString(raw, [
        'warehouseId',
      ], warehouseByBranch[branchId] ?? ''),
      stockGroupKey: _stockKey(variantId, branchId),
      barcode: apiString(raw, ['barcode']),
      reserved: apiNumber(raw, ['reserved']).toInt(),
    );
  }

  InventoryItem _inventoryItemFromLot(
    Map<String, dynamic> lot, {
    required String branchName,
    required String warehouseId,
    Map<String, dynamic>? fallback,
  }) {
    final variantId = apiString(lot, ['variantId']);
    final branchId = apiString(lot, ['branchId']);
    final receivedAt = DateTime.tryParse(apiString(lot, ['receivedAt']));
    return InventoryItem(
      productId:
          '${_stockKey(variantId, branchId)}:${apiString(lot, ['lotId'])}',
      name: apiString(
        lot,
        ['name'],
        apiString(fallback ?? const {}, [
          'name',
          'productName',
        ], 'Unnamed product'),
      ),
      sku: apiString(lot, ['sku'], apiString(fallback ?? const {}, ['sku'])),
      warehouse: branchName,
      quantity: apiNumber(lot, ['quantity']).toInt(),
      minimumStock: apiNumber(fallback ?? const {}, [
        'minQuantity',
        'minimumStock',
      ]).toInt(),
      costPrice: apiNumber(fallback ?? const {}, [
        'averageCost',
        'costPrice',
        'unitCost',
      ]).toInt(),
      variantId: variantId,
      warehouseId: warehouseId,
      stockGroupKey: _stockKey(variantId, branchId),
      barcode: apiString(lot, [
        'barcode',
      ], apiString(fallback ?? const {}, ['barcode'])),
      reserved: apiNumber(lot, ['reserved']).toInt(),
      receivedAt: receivedAt,
      sourceType: apiString(lot, ['sourceType'], 'opening'),
      sourceCode: apiString(lot, ['sourceCode']).isEmpty
          ? null
          : apiString(lot, ['sourceCode']),
    );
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
