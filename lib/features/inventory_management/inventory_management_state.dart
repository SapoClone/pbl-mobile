import 'package:equatable/equatable.dart';

enum InventoryManagementStatus { initial, loading, success, failure }

enum InventoryFilter { all, inStock, lowStock, outOfStock }

enum StockAdjustmentType { stockIn, stockOut, correction }

class InventoryItem extends Equatable {
  const InventoryItem({
    required this.productId,
    required this.name,
    required this.sku,
    required this.warehouse,
    required this.quantity,
    required this.minimumStock,
    required this.costPrice,
    this.variantId,
    this.warehouseId,
    this.barcode = '',
    this.reserved = 0,
    this.receivedAt,
    this.sourceType = 'opening',
    this.sourceCode,
    this.stockGroupKey = '',
    this.groupAvailableQuantity,
  });

  final String productId;
  final String name;
  final String sku;
  final String warehouse;
  final int quantity;
  final int minimumStock;
  final int costPrice;
  final String? variantId;
  final String? warehouseId;
  final String barcode;
  final int reserved;
  final DateTime? receivedAt;
  final String sourceType;
  final String? sourceCode;
  final String stockGroupKey;
  final int? groupAvailableQuantity;

  String get receivedDateLabel {
    if (receivedAt == null) return 'Date unavailable';
    return switch (sourceType) {
      'receipt' => 'Received',
      'transfer_in' => 'Moved in',
      'stock_take' => 'Adjusted',
      _ => 'Stock added',
    };
  }

  int get availableQuantity {
    final available = quantity - reserved;
    return available < 0 ? 0 : available;
  }

  bool get isLowStock =>
      stockGroupAvailableQuantity > 0 &&
      stockGroupAvailableQuantity <= minimumStock;

  int get stockGroupAvailableQuantity =>
      groupAvailableQuantity ?? availableQuantity;

  String get effectiveStockGroupKey =>
      stockGroupKey.isEmpty ? productId : stockGroupKey;

  InventoryItem copyWith({int? quantity, int? groupAvailableQuantity}) {
    return InventoryItem(
      productId: productId,
      name: name,
      sku: sku,
      warehouse: warehouse,
      quantity: quantity ?? this.quantity,
      minimumStock: minimumStock,
      costPrice: costPrice,
      variantId: variantId,
      warehouseId: warehouseId,
      barcode: barcode,
      reserved: reserved,
      receivedAt: receivedAt,
      sourceType: sourceType,
      sourceCode: sourceCode,
      stockGroupKey: stockGroupKey,
      groupAvailableQuantity:
          groupAvailableQuantity ?? this.groupAvailableQuantity,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    name,
    sku,
    warehouse,
    quantity,
    minimumStock,
    costPrice,
    variantId,
    warehouseId,
    barcode,
    reserved,
    receivedAt,
    sourceType,
    sourceCode,
    stockGroupKey,
    groupAvailableQuantity,
  ];
}

class InventoryManagementState extends Equatable {
  const InventoryManagementState({
    this.status = InventoryManagementStatus.initial,
    this.items = const [],
    this.selectedFilter = InventoryFilter.all,
    this.selectedWarehouse = 'All warehouses',
    this.searchQuery = '',
    this.adjustmentType = StockAdjustmentType.stockIn,
    this.adjustmentQuantity = '',
    this.adjustmentNote = '',
    this.reportedSkuCount = 0,
    this.reportedLowStockCount = 0,
    this.reportedOutOfStockCount = 0,
    this.reportedTotalValue = 0,
    this.adjustmentItemId,
    this.adjustmentError,
    this.errorMessage,
  });

  final InventoryManagementStatus status;
  final List<InventoryItem> items;
  final InventoryFilter selectedFilter;
  final String selectedWarehouse;
  final String searchQuery;
  final StockAdjustmentType adjustmentType;
  final String adjustmentQuantity;
  final String adjustmentNote;
  final int reportedSkuCount;
  final int reportedLowStockCount;
  final int reportedOutOfStockCount;
  final int reportedTotalValue;
  final String? adjustmentItemId;
  final String? adjustmentError;
  final String? errorMessage;

  int get totalUnits => items.fold(0, (sum, item) => sum + item.quantity);
  List<InventoryItem> get warehouseItems =>
      selectedWarehouse == 'All warehouses'
      ? items
      : items.where((item) => item.warehouse == selectedWarehouse).toList();

  int get totalValue => reportedTotalValue > 0
      ? reportedTotalValue
      : warehouseItems.fold(
          0,
          (sum, item) => sum + item.quantity * item.costPrice,
        );
  int get skuCount => reportedSkuCount > 0
      ? reportedSkuCount
      : warehouseItems
            .map((item) => item.effectiveStockGroupKey)
            .toSet()
            .length;
  int get lowStockCount => reportedLowStockCount > 0
      ? reportedLowStockCount
      : warehouseItems
            .where((item) => item.isLowStock)
            .map((item) => item.effectiveStockGroupKey)
            .toSet()
            .length;
  int get outOfStockCount => reportedOutOfStockCount > 0
      ? reportedOutOfStockCount
      : warehouseItems
            .where((item) => item.stockGroupAvailableQuantity == 0)
            .map((item) => item.effectiveStockGroupKey)
            .toSet()
            .length;

  List<InventoryItem> get visibleItems {
    final query = searchQuery.trim().toLowerCase();
    return items
        .where((item) {
          final matchesWarehouse =
              selectedWarehouse == 'All warehouses' ||
              item.warehouse == selectedWarehouse;
          final matchesFilter = switch (selectedFilter) {
            InventoryFilter.all => true,
            InventoryFilter.inStock =>
              item.stockGroupAvailableQuantity > item.minimumStock,
            InventoryFilter.lowStock => item.isLowStock,
            InventoryFilter.outOfStock => item.stockGroupAvailableQuantity == 0,
          };
          final matchesSearch =
              query.isEmpty ||
              item.name.toLowerCase().contains(query) ||
              item.sku.toLowerCase().contains(query);
          return matchesWarehouse && matchesFilter && matchesSearch;
        })
        .toList(growable: false);
  }

  InventoryManagementState copyWith({
    InventoryManagementStatus? status,
    List<InventoryItem>? items,
    InventoryFilter? selectedFilter,
    String? selectedWarehouse,
    String? searchQuery,
    StockAdjustmentType? adjustmentType,
    String? adjustmentQuantity,
    String? adjustmentNote,
    int? reportedSkuCount,
    int? reportedLowStockCount,
    int? reportedOutOfStockCount,
    int? reportedTotalValue,
    String? adjustmentItemId,
    String? adjustmentError,
    String? errorMessage,
    bool clearAdjustmentItem = false,
    bool clearAdjustmentError = false,
    bool clearError = false,
  }) {
    return InventoryManagementState(
      status: status ?? this.status,
      items: items ?? this.items,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedWarehouse: selectedWarehouse ?? this.selectedWarehouse,
      searchQuery: searchQuery ?? this.searchQuery,
      adjustmentType: adjustmentType ?? this.adjustmentType,
      adjustmentQuantity: adjustmentQuantity ?? this.adjustmentQuantity,
      adjustmentNote: adjustmentNote ?? this.adjustmentNote,
      reportedSkuCount: reportedSkuCount ?? this.reportedSkuCount,
      reportedLowStockCount:
          reportedLowStockCount ?? this.reportedLowStockCount,
      reportedOutOfStockCount:
          reportedOutOfStockCount ?? this.reportedOutOfStockCount,
      reportedTotalValue: reportedTotalValue ?? this.reportedTotalValue,
      adjustmentItemId: clearAdjustmentItem
          ? null
          : adjustmentItemId ?? this.adjustmentItemId,
      adjustmentError: clearAdjustmentError
          ? null
          : adjustmentError ?? this.adjustmentError,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    selectedFilter,
    selectedWarehouse,
    searchQuery,
    adjustmentType,
    adjustmentQuantity,
    adjustmentNote,
    reportedSkuCount,
    reportedLowStockCount,
    reportedOutOfStockCount,
    reportedTotalValue,
    adjustmentItemId,
    adjustmentError,
    errorMessage,
  ];
}
