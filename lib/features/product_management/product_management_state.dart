import 'package:equatable/equatable.dart';

enum ProductManagementStatus { initial, loading, success, failure }

enum ProductFilter { all, active, lowStock, outOfStock }

enum ProductSalesChannel { pos, shopee, lazada, website, tiktokShop }

enum ProductChannelFilter { all, pos, shopee, lazada, website, tiktokShop }

class ProductInventoryLot extends Equatable {
  const ProductInventoryLot({
    required this.id,
    required this.quantity,
    required this.available,
    required this.branchName,
    required this.sourceType,
    this.receivedAt,
    this.sourceCode,
  });

  final String id;
  final int quantity;
  final int available;
  final String branchName;
  final String sourceType;
  final DateTime? receivedAt;
  final String? sourceCode;

  @override
  List<Object?> get props => [
    id,
    quantity,
    available,
    branchName,
    sourceType,
    receivedAt,
    sourceCode,
  ];
}

class ProductItem extends Equatable {
  const ProductItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.stock,
    this.productId,
    this.variantId,
    this.variantLabel = '',
    this.variations = const [],
    this.attributeOptions = const [],
    this.isActive = true,
    this.barcode = '',
    this.costPrice = 0,
    this.colors = const [],
    this.sizes = const [],
    this.branchStocks = const {},
    this.salesChannels = const [],
    this.inventoryLots = const [],
    this.lotHistoryLoaded = false,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final int price;
  final int stock;
  final String? productId;
  final String? variantId;
  final String variantLabel;
  final List<ProductVariation> variations;
  final List<ProductAttributeOption> attributeOptions;
  final bool isActive;
  final String barcode;
  final int costPrice;
  final List<String> colors;
  final List<String> sizes;
  final Map<String, int> branchStocks;
  final List<ProductSalesChannel> salesChannels;
  final List<ProductInventoryLot> inventoryLots;
  final bool lotHistoryLoaded;

  ProductItem copyWith({
    String? id,
    String? name,
    String? sku,
    String? category,
    int? price,
    int? stock,
    String? productId,
    String? variantId,
    String? variantLabel,
    List<ProductVariation>? variations,
    List<ProductAttributeOption>? attributeOptions,
    bool? isActive,
    String? barcode,
    int? costPrice,
    List<String>? colors,
    List<String>? sizes,
    Map<String, int>? branchStocks,
    List<ProductSalesChannel>? salesChannels,
    List<ProductInventoryLot>? inventoryLots,
    bool? lotHistoryLoaded,
  }) {
    return ProductItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      variantLabel: variantLabel ?? this.variantLabel,
      variations: variations ?? this.variations,
      attributeOptions: attributeOptions ?? this.attributeOptions,
      isActive: isActive ?? this.isActive,
      barcode: barcode ?? this.barcode,
      costPrice: costPrice ?? this.costPrice,
      colors: colors ?? this.colors,
      sizes: sizes ?? this.sizes,
      branchStocks: branchStocks ?? this.branchStocks,
      salesChannels: salesChannels ?? this.salesChannels,
      inventoryLots: inventoryLots ?? this.inventoryLots,
      lotHistoryLoaded: lotHistoryLoaded ?? this.lotHistoryLoaded,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    category,
    price,
    stock,
    productId,
    variantId,
    variantLabel,
    variations,
    attributeOptions,
    isActive,
    barcode,
    costPrice,
    colors,
    sizes,
    branchStocks,
    salesChannels,
    inventoryLots,
    lotHistoryLoaded,
  ];
}

class ProductVariation extends Equatable {
  const ProductVariation({
    required this.id,
    required this.sku,
    required this.price,
    required this.status,
    this.barcode = '',
    this.version = 1,
    this.attributes = const {},
  });

  final String id;
  final String sku;
  final int price;
  final String status;
  final String barcode;
  final int version;
  final Map<String, String> attributes;

  String get label => attributes.values.join(' / ');

  @override
  List<Object?> get props => [
    id,
    sku,
    price,
    status,
    barcode,
    version,
    attributes,
  ];
}

class ProductAttributeOption extends Equatable {
  const ProductAttributeOption({
    required this.id,
    required this.name,
    this.values = const [],
  });

  final String id;
  final String name;
  final List<ProductAttributeValue> values;

  @override
  List<Object?> get props => [id, name, values];
}

class ProductAttributeValue extends Equatable {
  const ProductAttributeValue({required this.id, required this.value});

  final String id;
  final String value;

  @override
  List<Object?> get props => [id, value];
}

class ProductManagementState extends Equatable {
  const ProductManagementState({
    this.status = ProductManagementStatus.initial,
    this.products = const [],
    this.selectedFilter = ProductFilter.all,
    this.selectedChannel = ProductChannelFilter.all,
    this.searchQuery = '',
    this.errorMessage,
  });

  final ProductManagementStatus status;
  final List<ProductItem> products;
  final ProductFilter selectedFilter;
  final ProductChannelFilter selectedChannel;
  final String searchQuery;
  final String? errorMessage;

  int get activeCount => products.where((item) => item.isActive).length;
  int get lowStockCount => products
      .where((item) => item.isActive && item.stock > 0 && item.stock <= 10)
      .length;
  int get outOfStockCount => products.where((item) => item.stock == 0).length;

  List<ProductItem> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();
    return products
        .where((product) {
          final matchesFilter = switch (selectedFilter) {
            ProductFilter.all => true,
            ProductFilter.active => product.isActive,
            ProductFilter.lowStock => product.stock > 0 && product.stock <= 10,
            ProductFilter.outOfStock => product.stock == 0,
          };
          final matchesSearch =
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.sku.toLowerCase().contains(query) ||
              product.barcode.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query);
          final matchesChannel = switch (selectedChannel) {
            ProductChannelFilter.all => true,
            ProductChannelFilter.pos => product.salesChannels.contains(
              ProductSalesChannel.pos,
            ),
            ProductChannelFilter.shopee => product.salesChannels.contains(
              ProductSalesChannel.shopee,
            ),
            ProductChannelFilter.lazada => product.salesChannels.contains(
              ProductSalesChannel.lazada,
            ),
            ProductChannelFilter.website => product.salesChannels.contains(
              ProductSalesChannel.website,
            ),
            ProductChannelFilter.tiktokShop => product.salesChannels.contains(
              ProductSalesChannel.tiktokShop,
            ),
          };
          return matchesFilter && matchesSearch && matchesChannel;
        })
        .toList(growable: false);
  }

  ProductManagementState copyWith({
    ProductManagementStatus? status,
    List<ProductItem>? products,
    ProductFilter? selectedFilter,
    ProductChannelFilter? selectedChannel,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductManagementState(
      status: status ?? this.status,
      products: products ?? this.products,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    selectedFilter,
    selectedChannel,
    searchQuery,
    errorMessage,
  ];
}
