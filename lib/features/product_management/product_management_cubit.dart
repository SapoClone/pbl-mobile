import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'product_management_state.dart';

class ProductManagementCubit extends Cubit<ProductManagementState> {
  ProductManagementCubit({ApiService? apiService})
    : _apiService = apiService,
      super(const ProductManagementState());

  final ApiService? _apiService;

  Future<void> loadProducts() async {
    emit(
      state.copyWith(status: ProductManagementStatus.loading, clearError: true),
    );

    if (_apiService != null) {
      try {
        final responses = await Future.wait([
          _apiService.getProductVariants(),
          _apiService.getStockLevels(),
        ]);
        final stockBySku = <String, int>{};
        for (final row in apiItems(responses[1])) {
          final sku = apiString(row, ['sku', 'skuCode']);
          stockBySku[sku] =
              (stockBySku[sku] ?? 0) +
              apiNumber(row, ['available', 'onHand']).toInt();
        }
        final productVariantRows = [...apiItems(responses[0])];
        final pagination = apiMap(responses[0]['pagination']);
        final totalPages = apiNumber(pagination, ['totalPages'], 1).toInt();
        for (var page = 2; page <= totalPages; page++) {
          productVariantRows.addAll(
            apiItems(await _apiService.getProductVariants(page: page)),
          );
        }
        final channelsByVariant = <String, Set<ProductSalesChannel>>{};
        try {
          final mappings = await _apiService.getSkuMappings();
          for (final mapping in apiItems({'data': mappings})) {
            if (apiString(mapping, ['status'], 'ACTIVE').toUpperCase() !=
                'ACTIVE') {
              continue;
            }
            final variantId = apiString(mapping, ['internalVariantId']);
            final channels = _salesChannelsFromApi([
              apiString(mapping, ['provider']),
            ]);
            if (variantId.isNotEmpty && channels.isNotEmpty) {
              channelsByVariant
                  .putIfAbsent(variantId, () => <ProductSalesChannel>{})
                  .addAll(channels);
            }
          }
        } catch (_) {
          // The catalog list remains usable when channel mappings are unavailable.
        }
        final products = productVariantRows
            .map((row) => _productFromApi(row, stockBySku, channelsByVariant))
            .toList(growable: false);
        emit(
          state.copyWith(
            status: ProductManagementStatus.success,
            products: products,
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            status: ProductManagementStatus.failure,
            errorMessage: apiError(error),
          ),
        );
      }
      return;
    }

    // TODO: Replace mock data with ProductRepository.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    emit(
      state.copyWith(
        status: ProductManagementStatus.success,
        products: const [
          ProductItem(
            id: 'P001',
            name: 'Basic cotton T-shirt',
            sku: 'TS-BASIC-WH-M',
            category: 'T-shirts',
            price: 189000,
            stock: 42,
            barcode: '090123456789',
            costPrice: 120000,
            colors: ['Black', 'White', 'Gray'],
            sizes: ['S', 'M', 'L', 'XL'],
            branchStocks: {'Downtown': 20, 'Westside': 15, 'Riverside': 7},
            salesChannels: [
              ProductSalesChannel.shopee,
              ProductSalesChannel.lazada,
              ProductSalesChannel.tiktokShop,
            ],
          ),
          ProductItem(
            id: 'P002',
            name: 'Straight fit jeans',
            sku: 'JN-ST-BL-30',
            category: 'Jeans',
            price: 459000,
            stock: 7,
            barcode: '090123456790',
            costPrice: 280000,
            colors: ['Blue', 'Black'],
            sizes: ['28', '30', '32'],
            branchStocks: {'Downtown': 3, 'Westside': 2, 'Riverside': 2},
            salesChannels: [
              ProductSalesChannel.shopee,
              ProductSalesChannel.website,
            ],
          ),
          ProductItem(
            id: 'P003',
            name: 'Floral midi dress',
            sku: 'DR-MIDI-FL-S',
            category: 'Dresses',
            price: 529000,
            stock: 0,
            barcode: '090123456791',
            costPrice: 310000,
            colors: ['Black'],
            sizes: ['S', 'M', 'L'],
            branchStocks: {'Downtown': 0, 'Westside': 0, 'Riverside': 0},
            salesChannels: [
              ProductSalesChannel.lazada,
              ProductSalesChannel.tiktokShop,
            ],
          ),
          ProductItem(
            id: 'P004',
            name: 'Oxford long-sleeve shirt',
            sku: 'SH-OXF-NV-L',
            category: 'Shirts',
            price: 399000,
            stock: 18,
            salesChannels: [ProductSalesChannel.website],
          ),
          ProductItem(
            id: 'P005',
            name: 'Canvas tote bag',
            sku: 'BG-TOTE-BG',
            category: 'Accessories',
            price: 149000,
            stock: 5,
            isActive: false,
            salesChannels: [ProductSalesChannel.pos],
          ),
        ],
      ),
    );
  }

  ProductItem _productFromApi(
    Map<String, dynamic> raw,
    Map<String, int> stockBySku,
    Map<String, Set<ProductSalesChannel>> channelsByVariant,
  ) {
    final sku = apiString(raw, ['skuCode', 'sku']);
    final status = apiString(raw, ['status'], 'ACTIVE').toUpperCase();
    return ProductItem(
      id: apiString(raw, ['productId', 'id']),
      productId: apiString(raw, ['productId', 'id']),
      variantId: apiString(raw, ['variantId', 'id']),
      name: apiString(raw, ['name']),
      sku: sku,
      category: apiString(apiMap(raw['category']), [
        'name',
      ], apiString(raw, ['categoryName', 'category'], 'Uncategorized')),
      variantLabel: apiString(raw, ['label']),
      price: apiNumber(raw, ['basePrice', 'price']).toInt(),
      stock: stockBySku[sku] ?? apiNumber(raw, ['stock', 'available']).toInt(),
      isActive: status == 'ACTIVE',
      barcode: apiString(raw, ['barcode']),
      costPrice: apiNumber(raw, ['costPrice', 'averageCost']).toInt(),
      salesChannels: _salesChannelsFromApi(raw['salesChannels']).isNotEmpty
          ? _salesChannelsFromApi(raw['salesChannels'])
          : channelsByVariant[apiString(raw, ['variantId', 'id'])]?.toList(
                  growable: false,
                ) ??
                const [],
    );
  }

  List<ProductSalesChannel> _salesChannelsFromApi(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((value) {
          final name =
              (value is Map
                      ? (value['channel'] ?? value['name'] ?? value['code'])
                      : value)
                  ?.toString()
                  .toLowerCase()
                  .replaceAll(RegExp(r'[^a-z]'), '');
          return switch (name) {
            'pos' => ProductSalesChannel.pos,
            'shopee' => ProductSalesChannel.shopee,
            'lazada' => ProductSalesChannel.lazada,
            'website' || 'web' => ProductSalesChannel.website,
            'tiktok' || 'tiktokshop' => ProductSalesChannel.tiktokShop,
            _ => null,
          };
        })
        .whereType<ProductSalesChannel>()
        .toSet()
        .toList(growable: false);
  }

  void searchChanged(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void filterChanged(ProductFilter filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  void channelChanged(ProductChannelFilter channel) {
    emit(state.copyWith(selectedChannel: channel));
  }

  void saveProduct(ProductItem product) {
    final products = [...state.products];
    final index = products.indexWhere((item) => item.id == product.id);
    if (index == -1) {
      products.insert(0, product);
    } else {
      products[index] = product;
    }
    emit(state.copyWith(products: products));
  }

  void deleteProduct(String id) {
    emit(
      state.copyWith(
        products: state.products.where((item) => item.id != id).toList(),
      ),
    );
  }
}
