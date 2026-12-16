import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';
import '../product_management_state.dart';
import 'product_editor_state.dart';

class ProductEditorCubit extends Cubit<ProductEditorState> {
  ProductEditorCubit({ProductItem? product, ApiService? apiService})
    : _product = product,
      _apiService = apiService,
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
  final ApiService? _apiService;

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
    final nameError = name.isEmpty ? 'Product name is required.' : null;
    final skuError = sku.isEmpty ? 'SKU is required.' : null;
    final priceError = price == null || price <= 0
        ? 'Enter a price greater than 0.'
        : null;

    if (nameError != null || skuError != null || priceError != null) {
      emit(
        state.copyWith(
          status: ProductEditorStatus.invalid,
          nameError: nameError,
          skuError: skuError,
          priceError: priceError,
          clearNameError: nameError == null,
          clearSkuError: skuError == null,
          clearPriceError: priceError == null,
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
      stock: _product?.stock ?? 0,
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

  Future<ProductEditorResult?> save() async {
    final result = submit();
    if (result == null) return null;
    if (_apiService == null) return result;
    emit(
      state.copyWith(status: ProductEditorStatus.submitting, clearError: true),
    );
    try {
      Map<String, dynamic> response = const {};
      final productId = _product?.productId ?? _product?.id;
      if (productId == null || productId.isEmpty) {
        response = await _apiService!.createProduct(
          body: {
            'name': state.name.trim(),
            'status': state.isActive ? 'ACTIVE' : 'INACTIVE',
            'baseUnit': 'piece',
            'createDefaultVariant': true,
            'defaultSkuCode': state.sku.trim().toUpperCase(),
            if (_product != null && _product.barcode.isNotEmpty)
              'defaultBarcode': _product.barcode,
            'defaultBasePrice': int.parse(state.price.trim()),
          },
        );
      } else {
        response = await _apiService!.updateProduct(
          productId,
          body: {'name': state.name.trim()},
        );
        final variantId = _product?.variantId;
        if (variantId != null && variantId.isNotEmpty) {
          await _apiService!.updateVariant(
            variantId,
            body: {
              'skuCode': state.sku.trim().toUpperCase(),
              'basePrice': int.parse(state.price.trim()),
              if (_product!.barcode.isNotEmpty) 'barcode': _product.barcode,
            },
          );
        }
        await _apiService!.updateProductStatus(
          productId,
          body: {'status': state.isActive ? 'ACTIVE' : 'INACTIVE'},
        );
      }
      final payload = apiMap(response['data'] ?? response);
      final savedProduct = result.product.copyWith(
        id: apiString(payload, ['productId', 'id'], productId ?? ''),
        productId: apiString(payload, ['productId', 'id'], productId ?? ''),
        stock: _product?.stock ?? 0,
      );
      emit(state.copyWith(status: ProductEditorStatus.success));
      return ProductEditorResult(savedProduct);
    } catch (error) {
      emit(
        state.copyWith(
          status: ProductEditorStatus.failure,
          errorMessage: apiError(error),
        ),
      );
      return null;
    }
  }
}
