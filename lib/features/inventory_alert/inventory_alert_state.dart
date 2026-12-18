import 'package:equatable/equatable.dart';

enum InventoryAlertStatus { initial, loading, success, failure }

class LowStockAlertItem extends Equatable {
  const LowStockAlertItem({
    required this.id,
    required this.name,
    required this.variant,
    required this.sku,
    required this.currentStock,
    required this.threshold,
    required this.warehouse,
    this.onHand = 0,
    this.reserved = 0,
    this.warehouseId,
    this.barcode = '',
  });

  final String id;
  final String name;
  final String variant;
  final String sku;
  final int currentStock;
  final int threshold;
  final String warehouse;
  final int onHand;
  final int reserved;
  final String? warehouseId;
  final String barcode;

  @override
  List<Object?> get props => [
    id,
    name,
    variant,
    sku,
    currentStock,
    threshold,
    warehouse,
    onHand,
    reserved,
    warehouseId,
    barcode,
  ];
}

class InventoryAlertState extends Equatable {
  const InventoryAlertState({
    this.status = InventoryAlertStatus.initial,
    this.alerts = const [],
    this.errorMessage,
  });

  final InventoryAlertStatus status;
  final List<LowStockAlertItem> alerts;
  final String? errorMessage;

  InventoryAlertState copyWith({
    InventoryAlertStatus? status,
    List<LowStockAlertItem>? alerts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InventoryAlertState(
      status: status ?? this.status,
      alerts: alerts ?? this.alerts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, alerts, errorMessage];
}
