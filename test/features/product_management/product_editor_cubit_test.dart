import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/product_management/product_editor/product_editor_cubit.dart';
import 'package:flutter_template/features/product_management/product_editor/product_editor_state.dart';

void main() {
  test('validates required product fields before submitting', () {
    final cubit = ProductEditorCubit();
    addTearDown(cubit.close);

    expect(cubit.submit(), isNull);
    expect(cubit.state.status, ProductEditorStatus.invalid);
    expect(cubit.state.nameError, isNotNull);
    expect(cubit.state.skuError, isNotNull);
  });

  test('normalizes SKU and returns a valid product', () {
    final cubit = ProductEditorCubit();
    addTearDown(cubit.close);

    cubit
      ..nameChanged('Test product')
      ..skuChanged('test-01')
      ..priceChanged('120000')
      ..stockChanged('4');
    final result = cubit.submit();

    expect(result, isNotNull);
    final product = result!.product;
    expect(product.sku, 'TEST-01');
    expect(product.price, 120000);
    expect(cubit.state.status, ProductEditorStatus.success);
  });
}
