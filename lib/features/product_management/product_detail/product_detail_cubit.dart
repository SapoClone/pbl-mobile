import 'package:flutter_bloc/flutter_bloc.dart';

import '../product_management_state.dart';
import 'product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(ProductItem product)
    : super(
        ProductDetailState(
          product: product,
          selectedColor: product.colors.isEmpty ? null : product.colors.first,
          selectedSize: product.sizes.isEmpty ? null : product.sizes.first,
        ),
      );

  void colorChanged(String value) => emit(state.copyWith(selectedColor: value));

  void sizeChanged(String value) => emit(state.copyWith(selectedSize: value));
}
