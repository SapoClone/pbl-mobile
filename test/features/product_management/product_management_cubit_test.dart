import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/product_management/product_management_cubit.dart';
import 'package:flutter_template/features/product_management/product_management_state.dart';

void main() {
  group('ProductManagementCubit', () {
    test('searches, filters and removes products', () {
      final cubit = ProductManagementCubit();
      addTearDown(cubit.close);

      _seedProducts(cubit);

      cubit.searchChanged('jeans');
      expect(cubit.state.visibleProducts.single.id, 'P002');

      cubit
        ..searchChanged('')
        ..filterChanged(ProductFilter.outOfStock);
      expect(cubit.state.visibleProducts.single.id, 'P003');

      cubit.deleteProduct('P003');
      expect(cubit.state.outOfStockCount, 0);
    });

    test('filters products by inventory status', () {
      final cubit = ProductManagementCubit();
      addTearDown(cubit.close);

      _seedProducts(cubit);
      expect(cubit.state.visibleProducts, hasLength(5));

      cubit.filterChanged(ProductFilter.lowStock);
      expect(
        cubit.state.visibleProducts.map((product) => product.id),
        unorderedEquals(['P001', 'P004']),
      );

      cubit.filterChanged(ProductFilter.all);
      expect(cubit.state.visibleProducts, hasLength(5));
    });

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

void _seedProducts(ProductManagementCubit cubit) {
  const products = [
    ProductItem(
      id: 'P001',
      name: 'T-shirt',
      sku: 'TS-001',
      category: 'T-shirts',
      price: 100000,
      stock: 4,
    ),
    ProductItem(
      id: 'P002',
      name: 'Jeans',
      sku: 'JN-002',
      category: 'Pants',
      price: 200000,
      stock: 20,
    ),
    ProductItem(
      id: 'P003',
      name: 'Hat',
      sku: 'HT-003',
      category: 'Accessories',
      price: 50000,
      stock: 0,
    ),
    ProductItem(
      id: 'P004',
      name: 'Shoes',
      sku: 'SH-004',
      category: 'Shoes',
      price: 300000,
      stock: 10,
    ),
    ProductItem(
      id: 'P005',
      name: 'Jacket',
      sku: 'JK-005',
      category: 'Outerwear',
      price: 400000,
      stock: 30,
    ),
  ];
  for (final product in products) {
    cubit.saveProduct(product);
  }
}
