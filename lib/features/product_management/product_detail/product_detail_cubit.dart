import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';
import '../product_management_state.dart';
import 'product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(ProductItem product, {ApiService? apiService})
    : _apiService = apiService,
      super(
        ProductDetailState(
          product: product,
          selectedColor: product.colors.isEmpty ? null : product.colors.first,
          selectedSize: product.sizes.isEmpty ? null : product.sizes.first,
          variations: product.variations,
          attributeOptions: product.attributeOptions,
          selectedVariationId: product.variantId,
        ),
      );

  final ApiService? _apiService;

  Future<void> load() async {
    final productId = state.product.productId ?? state.product.id;
    if (_apiService == null || productId.isEmpty) {
      emit(state.copyWith(status: ProductDetailStatus.success));
      return;
    }

    emit(state.copyWith(status: ProductDetailStatus.loading, clearError: true));
    try {
      final responses = await Future.wait([
        _apiService.getProduct(productId),
        _apiService.getProductAttributes(productId),
      ]);
      final productResponse = responses[0];
      final variantRows = productResponse['variants'] is List
          ? (productResponse['variants'] as List).whereType<Map>()
          : const <Map>[];
      final variations = variantRows
          .map((rawVariant) {
            final variant = Map<String, dynamic>.from(rawVariant);
            final attributeRows = variant['attributes'] is List
                ? (variant['attributes'] as List).whereType<Map>()
                : const <Map>[];
            return ProductVariation(
              id: apiString(variant, ['id']),
              sku: apiString(variant, ['skuCode']),
              barcode: apiString(variant, ['barcode']),
              price: apiNumber(variant, ['basePrice']).toInt(),
              status: apiString(variant, ['status'], 'ACTIVE'),
              version: apiNumber(variant, ['version'], 1).toInt(),
              attributes: {
                for (final rawAttribute in attributeRows)
                  if (apiString(Map<String, dynamic>.from(rawAttribute), [
                    'attributeName',
                  ]).isNotEmpty)
                    apiString(Map<String, dynamic>.from(rawAttribute), [
                      'attributeName',
                    ]): apiString(Map<String, dynamic>.from(rawAttribute), [
                      'value',
                    ]),
              },
            );
          })
          .toList(growable: false);

      final attributeResponse = responses[1];
      final attributeRows = attributeResponse['attributes'] is List
          ? (attributeResponse['attributes'] as List).whereType<Map>()
          : const <Map>[];
      final attributeOptions = attributeRows
          .map((rawAttribute) {
            final attribute = Map<String, dynamic>.from(rawAttribute);
            final values = attribute['values'] is List
                ? (attribute['values'] as List).whereType<Map>()
                : const <Map>[];
            return ProductAttributeOption(
              id: apiString(attribute, ['attributeId']),
              name: apiString(attribute, ['name']),
              values: values
                  .map((rawValue) {
                    final value = Map<String, dynamic>.from(rawValue);
                    return ProductAttributeValue(
                      id: apiString(value, ['id']),
                      value: apiString(value, ['value']),
                    );
                  })
                  .toList(growable: false),
            );
          })
          .toList(growable: false);

      emit(
        state.copyWith(
          status: ProductDetailStatus.success,
          variations: variations,
          attributeOptions: attributeOptions,
          selectedVariationId:
              variations.any(
                (variation) => variation.id == state.selectedVariationId,
              )
              ? state.selectedVariationId
              : variations.isEmpty
              ? null
              : variations.first.id,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ProductDetailStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  void colorChanged(String value) => emit(state.copyWith(selectedColor: value));

  void sizeChanged(String value) => emit(state.copyWith(selectedSize: value));

  void variationChanged(String id) =>
      emit(state.copyWith(selectedVariationId: id));
}
