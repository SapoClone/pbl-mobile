import 'package:equatable/equatable.dart';

class StocktakeWarehouse extends Equatable {
  const StocktakeWarehouse({
    required this.id,
    required this.name,
    this.branchId,
  });

  final String id;
  final String name;
  final String? branchId;

  @override
  List<Object?> get props => [id, name, branchId];
}

class StocktakeLine extends Equatable {
  const StocktakeLine({
    required this.skuId,
    required this.sku,
    required this.expected,
    required this.actual,
  });

  final String skuId;
  final String sku;
  final int expected;
  final int actual;

  int get difference => actual - expected;

  StocktakeLine copyWith({int? actual}) => StocktakeLine(
    skuId: skuId,
    sku: sku,
    expected: expected,
    actual: actual ?? this.actual,
  );

  @override
  List<Object> get props => [skuId, sku, expected, actual];
}

class StocktakeState extends Equatable {
  const StocktakeState({
    this.warehouse = '',
    this.warehouseId = '',
    this.warehouses = const [],
    this.barcode = '',
    this.note = '',
    this.documentId = '',
    this.lines = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.isSubmitted = false,
    this.errorMessage,
  });

  final String warehouse;
  final String warehouseId;
  final List<StocktakeWarehouse> warehouses;
  final String barcode;
  final String note;
  final String documentId;
  final List<StocktakeLine> lines;
  final bool isLoading;
  final bool isSubmitting;
  final bool isSubmitted;
  final String? errorMessage;

  int get discrepancyCount =>
      lines.where((line) => line.difference != 0).length;

  StocktakeState copyWith({
    String? warehouse,
    String? warehouseId,
    List<StocktakeWarehouse>? warehouses,
    String? barcode,
    String? note,
    String? documentId,
    List<StocktakeLine>? lines,
    bool? isLoading,
    bool? isSubmitting,
    bool? isSubmitted,
    String? errorMessage,
    bool clearError = false,
  }) => StocktakeState(
    warehouse: warehouse ?? this.warehouse,
    warehouseId: warehouseId ?? this.warehouseId,
    warehouses: warehouses ?? this.warehouses,
    barcode: barcode ?? this.barcode,
    note: note ?? this.note,
    documentId: documentId ?? this.documentId,
    lines: lines ?? this.lines,
    isLoading: isLoading ?? this.isLoading,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    isSubmitted: isSubmitted ?? this.isSubmitted,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    warehouse,
    warehouseId,
    warehouses,
    barcode,
    note,
    documentId,
    lines,
    isLoading,
    isSubmitting,
    isSubmitted,
    errorMessage,
  ];
}
