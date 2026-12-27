import 'package:equatable/equatable.dart';

import '../../common/utils/hidden_demo_content.dart';

enum OrderManagementStatus { initial, loading, success, failure }

enum OrderFilter { all, newOrder, processing, completed, cancelled }

enum OrderStatus { pending, processing, completed, cancelled }

enum OrderChannelFilter { all, pos, shopee, lazada, website, tiktokShop }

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
    this.selectedChannels = const {OrderChannelFilter.all},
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
  final Set<OrderChannelFilter> selectedChannels;
  final String searchQuery;
  final int lowStockCount;
  final int todayOrderCount;
  final String? fixedBranch;
  final String? errorMessage;

  List<OrderSummary> get visibleOrders {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return orders
        .where((order) {
          if (isHiddenDemoContentName(order.code)) return false;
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
          final normalizedChannel = order.channel.toLowerCase();
          final matchesChannel =
              selectedChannels.contains(OrderChannelFilter.all) ||
              (selectedChannels.contains(OrderChannelFilter.pos) &&
                  normalizedChannel == 'pos') ||
              (selectedChannels.contains(OrderChannelFilter.shopee) &&
                  normalizedChannel == 'shopee') ||
              (selectedChannels.contains(OrderChannelFilter.lazada) &&
                  normalizedChannel == 'lazada') ||
              (selectedChannels.contains(OrderChannelFilter.website) &&
                  normalizedChannel == 'website') ||
              (selectedChannels.contains(OrderChannelFilter.tiktokShop) &&
                  (normalizedChannel == 'tiktok shop' ||
                      normalizedChannel == 'tiktok_shop'));
          return matchesFilter && matchesSearch && matchesChannel;
        })
        .toList(growable: false);
  }

  OrderManagementState copyWith({
    OrderManagementStatus? status,
    List<OrderSummary>? orders,
    List<TopSellingProduct>? topSellingProducts,
    OrderFilter? selectedFilter,
    Set<OrderChannelFilter>? selectedChannels,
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
      selectedChannels: selectedChannels ?? this.selectedChannels,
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
    selectedChannels,
    searchQuery,
    lowStockCount,
    todayOrderCount,
    fixedBranch,
    errorMessage,
  ];
}
