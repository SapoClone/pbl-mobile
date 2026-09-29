import 'package:equatable/equatable.dart';

import '../product_management_state.dart';

class ProductDetailState extends Equatable {
  const ProductDetailState({
    required this.product,
    this.selectedColor,
    this.selectedSize,
  });

  final ProductItem product;
  final String? selectedColor;
  final String? selectedSize;

  ProductDetailState copyWith({String? selectedColor, String? selectedSize}) {
    return ProductDetailState(
      product: product,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }

  @override
  List<Object?> get props => [product, selectedColor, selectedSize];
}
