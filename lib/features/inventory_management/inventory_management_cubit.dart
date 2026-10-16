import 'package:flutter_bloc/flutter_bloc.dart';

import 'inventory_management_state.dart';

class InventoryManagementCubit extends Cubit<InventoryManagementState> {
  InventoryManagementCubit({String initialWarehouse = 'All warehouses'})
    : super(InventoryManagementState(selectedWarehouse: initialWarehouse));

  Future<void> loadInventory() async {
    emit(
      state.copyWith(
        status: InventoryManagementStatus.loading,
        clearError: true,
      ),
    );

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
            warehouse: 'Hải Châu',
            quantity: 42,
            minimumStock: 10,
            costPrice: 95000,
          ),
          InventoryItem(
            productId: 'P002-HC',
            name: 'Straight fit jeans',
            sku: 'JN-ST-BL-30',
            warehouse: 'Hải Châu',
            quantity: 7,
            minimumStock: 10,
            costPrice: 265000,
          ),
          InventoryItem(
            productId: 'P003-HC',
            name: 'Floral midi dress',
            sku: 'DR-MIDI-FL-S',
            warehouse: 'Hải Châu',
            quantity: 0,
            minimumStock: 5,
            costPrice: 310000,
          ),
          InventoryItem(
            productId: 'P004-TK',
            name: 'Oxford long-sleeve shirt',
            sku: 'SH-OXF-NV-L',
            warehouse: 'Thanh Khê',
            quantity: 18,
            minimumStock: 8,
            costPrice: 220000,
          ),
          InventoryItem(
            productId: 'P005-ST',
            name: 'Canvas tote bag',
            sku: 'BG-TOTE-BG',
            warehouse: 'Sơn Trà',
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
