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

    if (_apiService != null) {
      try {
        final responses = await Future.wait([
          _apiService.getStockLevels(),
          _apiService.getStockSummary(),
        ]);
        final summary = responses[1];
        final items = apiItems(responses[0])
            .map((raw) {
              final variantId = apiString(raw, ['id', 'variantId', 'skuId']);
              final branchId = apiString(raw, ['branchId', 'warehouseId']);
              return InventoryItem(
                productId: branchId.isEmpty
                    ? variantId
                    : '$variantId:$branchId',
                name: apiString(raw, ['name', 'productName']),
                sku: apiString(raw, ['sku', 'skuCode']),
                warehouse: apiString(raw, [
                  'branchName',
                  'warehouseName',
                  'branchId',
                ]),
                quantity: apiNumber(raw, ['available', 'onHand']).toInt(),
                minimumStock: apiNumber(raw, [
                  'minQuantity',
                  'minimumStock',
                ]).toInt(),
                costPrice: apiNumber(raw, [
                  'averageCost',
                  'costPrice',
                  'unitCost',
                ]).toInt(),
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
      return;
    }

    // TODO: Replace mock data with InventoryRepository.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    emit(
      state.copyWith(
        status: InventoryManagementStatus.success,
        reportedSkuCount: state.selectedWarehouse == 'All warehouses' ? 256 : 0,
        reportedLowStockCount: state.selectedWarehouse == 'All warehouses'
            ? 12
            : 0,
        reportedOutOfStockCount: state.selectedWarehouse == 'All warehouses'
            ? 3
            : 0,
        reportedTotalValue: state.selectedWarehouse == 'All warehouses'
            ? 125000000
            : 0,
        items: const [
          InventoryItem(
            productId: 'P001-HC',
            name: 'Basic cotton T-shirt',
            sku: 'TS-BASIC-WH-M',
            warehouse: 'Downtown',
            quantity: 42,
            minimumStock: 10,
            costPrice: 95000,
          ),
          InventoryItem(
            productId: 'P002-HC',
            name: 'Straight fit jeans',
            sku: 'JN-ST-BL-30',
            warehouse: 'Downtown',
            quantity: 7,
            minimumStock: 10,
            costPrice: 265000,
          ),
          InventoryItem(
            productId: 'P003-HC',
            name: 'Floral midi dress',
            sku: 'DR-MIDI-FL-S',
            warehouse: 'Downtown',
            quantity: 0,
            minimumStock: 5,
            costPrice: 310000,
          ),
          InventoryItem(
            productId: 'P004-TK',
            name: 'Oxford long-sleeve shirt',
            sku: 'SH-OXF-NV-L',
            warehouse: 'Westside',
            quantity: 18,
            minimumStock: 8,
            costPrice: 220000,
          ),
          InventoryItem(
            productId: 'P005-ST',
            name: 'Canvas tote bag',
            sku: 'BG-TOTE-BG',
            warehouse: 'Riverside',
            quantity: 5,
            minimumStock: 8,
            costPrice: 72000,
          ),
        ],
      ),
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

  bool submitAdjustment() {
    final itemIndex = state.items.indexWhere(
      (item) => item.productId == state.adjustmentItemId,
    );
    final quantity = int.tryParse(state.adjustmentQuantity.trim());
    if (itemIndex == -1 || quantity == null || quantity <= 0) {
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
}
