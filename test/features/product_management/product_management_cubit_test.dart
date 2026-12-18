import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/product_management/product_management_cubit.dart';
import 'package:flutter_template/features/product_management/product_management_state.dart';

void main() {
  group('ProductManagementCubit', () {
    test('loads, searches, filters and removes products', () async {
      final cubit = ProductManagementCubit();
      addTearDown(cubit.close);

      await cubit.loadProducts();
      expect(cubit.state.products, hasLength(5));

      cubit.searchChanged('jeans');
      expect(cubit.state.visibleProducts.single.id, 'P002');

      cubit
        ..searchChanged('')
        ..filterChanged(ProductFilter.outOfStock);
      expect(cubit.state.visibleProducts.single.id, 'P003');

      cubit.deleteProduct('P003');
      expect(cubit.state.outOfStockCount, 0);
    });

    test(
      'filters products by sales channel and keeps all-channel view',
      () async {
        final cubit = ProductManagementCubit();
        addTearDown(cubit.close);

        await cubit.loadProducts();
        expect(cubit.state.visibleProducts, hasLength(5));

        cubit.channelChanged(ProductChannelFilter.tiktokShop);
        expect(
          cubit.state.visibleProducts.map((product) => product.id),
          unorderedEquals(['P001', 'P003']),
        );

        cubit.channelChanged(ProductChannelFilter.all);
        expect(cubit.state.visibleProducts, hasLength(5));
      },
    );

    test('adds and updates a product by id', () {
      final cubit = ProductManagementCubit();
      addTearDown(cubit.close);
      const product = ProductItem(
        id: 'new-id',
        name: 'New product',
        sku: 'NEW-001',
        category: 'T-shirts',
        price: 100000,
        stock: 3,
      );

      cubit
        ..saveProduct(product)
        ..saveProduct(product.copyWith(stock: 9));

      expect(cubit.state.products, hasLength(1));
      expect(cubit.state.products.single.stock, 9);
    });
  });
}
