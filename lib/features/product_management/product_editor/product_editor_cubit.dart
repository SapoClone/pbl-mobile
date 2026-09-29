import 'package:flutter_bloc/flutter_bloc.dart';

import '../product_management_state.dart';
import 'product_editor_state.dart';

class ProductEditorCubit extends Cubit<ProductEditorState> {
  ProductEditorCubit({ProductItem? product})
    : _product = product,
      super(
        ProductEditorState(
          name: product?.name ?? '',
          sku: product?.sku ?? '',
          category: product?.category ?? 'T-shirts',
          price: product?.price.toString() ?? '',
          stock: product?.stock.toString() ?? '',
          isActive: product?.isActive ?? true,
        ),
      );

  final ProductItem? _product;

  void nameChanged(String value) {
    emit(state.copyWith(name: value, clearNameError: true));
  }

  void skuChanged(String value) {
    emit(state.copyWith(sku: value, clearSkuError: true));
  }

  void categoryChanged(String value) {
    emit(state.copyWith(category: value));
  }

  void priceChanged(String value) {
    emit(state.copyWith(price: value, clearPriceError: true));
  }

  void stockChanged(String value) {
    emit(state.copyWith(stock: value, clearStockError: true));
  }

  void activeChanged(bool value) {
    emit(state.copyWith(isActive: value));
  }

  ProductEditorResult? submit() {
    final name = state.name.trim();
    final sku = state.sku.trim().toUpperCase();
    final price = int.tryParse(state.price.trim());
    final stock = int.tryParse(state.stock.trim());
    final nameError = name.isEmpty ? 'Product name is required.' : null;
    final skuError = sku.isEmpty ? 'SKU is required.' : null;
    final priceError = price == null || price <= 0
        ? 'Enter a price greater than 0.'
        : null;
    final stockError = stock == null || stock < 0
        ? 'Stock must be 0 or greater.'
        : null;

    if (nameError != null ||
        skuError != null ||
        priceError != null ||
        stockError != null) {
      emit(
        state.copyWith(
          status: ProductEditorStatus.invalid,
          nameError: nameError,
          skuError: skuError,
          priceError: priceError,
          stockError: stockError,
          clearNameError: nameError == null,
          clearSkuError: skuError == null,
          clearPriceError: priceError == null,
          clearStockError: stockError == null,
        ),
      );
      return null;
    }

    final product = ProductItem(
      id: _product?.id ?? 'P${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      sku: sku,
      category: state.category,
      price: price!,
      stock: stock!,
      isActive: state.isActive,
      barcode: _product?.barcode ?? '',
      costPrice: _product?.costPrice ?? 0,
      colors: _product?.colors ?? const [],
      sizes: _product?.sizes ?? const [],
      branchStocks: _product?.branchStocks ?? const {},
      salesChannels: _product?.salesChannels ?? const [ProductSalesChannel.pos],
    );
    emit(state.copyWith(status: ProductEditorStatus.success));
    return ProductEditorResult(product);
  }
}
