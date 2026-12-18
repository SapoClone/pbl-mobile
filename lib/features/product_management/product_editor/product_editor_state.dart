import 'package:equatable/equatable.dart';

import '../product_management_state.dart';

enum ProductEditorStatus { initial, invalid, submitting, success, failure }

class ProductEditorResult extends Equatable {
  const ProductEditorResult(this.product);

  final ProductItem product;

  @override
  List<Object> get props => [product];
}

class ProductEditorState extends Equatable {
  const ProductEditorState({
    this.status = ProductEditorStatus.initial,
    this.name = '',
    this.sku = '',
    this.category = 'T-shirts',
    this.price = '',
    this.stock = '',
    this.isActive = true,
    this.nameError,
    this.skuError,
    this.priceError,
    this.stockError,
    this.errorMessage,
  });

  final ProductEditorStatus status;
  final String name;
  final String sku;
  final String category;
  final String price;
  final String stock;
  final bool isActive;
  final String? nameError;
  final String? skuError;
  final String? priceError;
  final String? stockError;
  final String? errorMessage;

  ProductEditorState copyWith({
    ProductEditorStatus? status,
    String? name,
    String? sku,
    String? category,
    String? price,
    String? stock,
    bool? isActive,
    String? nameError,
    String? skuError,
    String? priceError,
    String? stockError,
    bool clearNameError = false,
    bool clearSkuError = false,
    bool clearPriceError = false,
    bool clearStockError = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductEditorState(
      status: status ?? this.status,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      nameError: clearNameError ? null : nameError ?? this.nameError,
      skuError: clearSkuError ? null : skuError ?? this.skuError,
      priceError: clearPriceError ? null : priceError ?? this.priceError,
      stockError: clearStockError ? null : stockError ?? this.stockError,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    name,
    sku,
    category,
    price,
    stock,
    isActive,
    nameError,
    skuError,
    priceError,
    stockError,
    errorMessage,
  ];
}
