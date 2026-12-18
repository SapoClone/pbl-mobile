import 'package:equatable/equatable.dart';

enum OrderManagementStatus { initial, loading, success, failure }

enum OrderFilter { all, newOrder, processing, completed, cancelled }

enum OrderStatus { pending, processing, completed, cancelled }

class OrderSummary extends Equatable {
  const OrderSummary({
    required this.code,
    this.id,
    this.version = 1,
    required this.channel,
    required this.amount,
    required this.status,
    required this.branch,
  });

  final String code;
  final String? id;
  final int version;
  final String channel;
  final int amount;
  final OrderStatus status;
  final String branch;

  @override
  List<Object?> get props => [
    code,
    id,
    version,
    channel,
    amount,
    status,
    branch,
  ];
}

class TopSellingProduct extends Equatable {
  const TopSellingProduct({required this.name, required this.quantity});

  final String name;
  final int quantity;

  @override
  List<Object> get props => [name, quantity];
}

class OrderManagementState extends Equatable {
  const OrderManagementState({
    this.status = OrderManagementStatus.initial,
    this.orders = const [],
    this.topSellingProducts = const [],
    this.selectedFilter = OrderFilter.all,
    this.searchQuery = '',
    this.lowStockCount = 0,
    this.todayOrderCount = 0,
    this.fixedBranch,
    this.errorMessage,
  });

  final OrderManagementStatus status;
  final List<OrderSummary> orders;
  final List<TopSellingProduct> topSellingProducts;
  final OrderFilter selectedFilter;
  final String searchQuery;
  final int lowStockCount;
  final int todayOrderCount;
  final String? fixedBranch;
  final String? errorMessage;

  List<OrderSummary> get visibleOrders {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return orders
        .where((order) {
          final matchesFilter = switch (selectedFilter) {
            OrderFilter.all => true,
            OrderFilter.newOrder => order.status == OrderStatus.pending,
            OrderFilter.processing => order.status == OrderStatus.processing,
            OrderFilter.completed => order.status == OrderStatus.completed,
            OrderFilter.cancelled => order.status == OrderStatus.cancelled,
          };
          final matchesSearch =
              normalizedQuery.isEmpty ||
              order.code.toLowerCase().contains(normalizedQuery) ||
              order.channel.toLowerCase().contains(normalizedQuery);
          // Branch authorization/filtering is enforced by the Sales API using
          // the active branch ID. A local name-vs-ID comparison can hide valid
          // rows because the list contract returns branchId, not branchName.
          return matchesFilter && matchesSearch;
        })
        .toList(growable: false);
  }

  OrderManagementState copyWith({
    OrderManagementStatus? status,
    List<OrderSummary>? orders,
    List<TopSellingProduct>? topSellingProducts,
    OrderFilter? selectedFilter,
    String? searchQuery,
    int? lowStockCount,
    int? todayOrderCount,
    String? fixedBranch,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrderManagementState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      topSellingProducts: topSellingProducts ?? this.topSellingProducts,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      lowStockCount: lowStockCount ?? this.lowStockCount,
      todayOrderCount: todayOrderCount ?? this.todayOrderCount,
      fixedBranch: fixedBranch ?? this.fixedBranch,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    orders,
    topSellingProducts,
    selectedFilter,
    searchQuery,
    lowStockCount,
    todayOrderCount,
    fixedBranch,
    errorMessage,
  ];
}
