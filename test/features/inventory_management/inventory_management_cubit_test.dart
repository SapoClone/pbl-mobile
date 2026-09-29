import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/inventory_management/inventory_management_cubit.dart';
import 'package:flutter_template/features/inventory_management/inventory_management_state.dart';

void main() {
  group('InventoryManagementCubit', () {
    test('filters low-stock inventory', () async {
      final cubit = InventoryManagementCubit();
      addTearDown(cubit.close);

      await cubit.loadInventory();
      cubit.filterChanged(InventoryFilter.lowStock);

      expect(cubit.state.visibleItems, hasLength(2));
      expect(cubit.state.visibleItems.every((item) => item.isLowStock), isTrue);
    });

    test(
      'prevents overdraw and applies a valid stock-out adjustment',
      () async {
        final cubit = InventoryManagementCubit();
        addTearDown(cubit.close);
        await cubit.loadInventory();
        final item = cubit.state.items.firstWhere(
          (inventoryItem) => inventoryItem.productId == 'P002-HC',
        );

        cubit
          ..prepareAdjustment(item)
          ..adjustmentTypeChanged(StockAdjustmentType.stockOut)
          ..adjustmentQuantityChanged('8');
        expect(cubit.submitAdjustment(), isFalse);
        expect(cubit.state.adjustmentError, isNotNull);

        cubit.adjustmentQuantityChanged('7');
        expect(cubit.submitAdjustment(), isTrue);
        expect(
          cubit.state.items
              .firstWhere(
                (inventoryItem) => inventoryItem.productId == 'P002-HC',
              )
              .quantity,
          0,
        );
      },
    );
  });
}
