import 'package:equatable/equatable.dart';

import '../product_management_state.dart';

enum ProductDetailStatus { initial, loading, success, failure }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    required this.product,
    this.selectedColor,
    this.selectedSize,
    this.status = ProductDetailStatus.initial,
    this.variations = const [],
    this.attributeOptions = const [],
    this.selectedVariationId,
    this.errorMessage,
  });

  final ProductItem product;
  final String? selectedColor;
  final String? selectedSize;
  final ProductDetailStatus status;
  final List<ProductVariation> variations;
  final List<ProductAttributeOption> attributeOptions;
  final String? selectedVariationId;
  final String? errorMessage;

  ProductVariation? get selectedVariation {
    for (final variation in variations) {
      if (variation.id == selectedVariationId) return variation;
    }
    return variations.isEmpty ? null : variations.first;
  }

  ProductDetailState copyWith({
    String? selectedColor,
    String? selectedSize,
    ProductDetailStatus? status,
    List<ProductVariation>? variations,
    List<ProductAttributeOption>? attributeOptions,
    String? selectedVariationId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailState(
      product: product,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
      status: status ?? this.status,
      variations: variations ?? this.variations,
      attributeOptions: attributeOptions ?? this.attributeOptions,
      selectedVariationId: selectedVariationId ?? this.selectedVariationId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    product,
    selectedColor,
    selectedSize,
    status,
    variations,
    attributeOptions,
    selectedVariationId,
    errorMessage,
  ];
}
