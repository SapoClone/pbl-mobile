import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'order_management_state.dart';

class OrderManagementCubit extends Cubit<OrderManagementState> {
  OrderManagementCubit({
    String? fixedBranch,
    String? branchId,
    ApiService? apiService,
  }) : _branchId = branchId,
       _apiService = apiService,
       super(OrderManagementState(fixedBranch: fixedBranch));

  final ApiService? _apiService;
  final String? _branchId;

  Future<void> loadOrders() async {
    emit(
      state.copyWith(status: OrderManagementStatus.loading, clearError: true),
    );

    if (_apiService != null) {
      try {
        final responses = await Future.wait([
          _apiService.getOrders(page: 1, limit: 100, branchId: _branchId),
          _apiService.getDashboardTopProducts(limit: 3, branchId: _branchId),
          _apiService.getStockSummary(branchId: _branchId),
        ]);
        final orderRows = [...apiItems(responses[0])];
        final orderPagination = apiMap(responses[0]['pagination']);
        final orderTotalPages = apiNumber(orderPagination, [
          'totalPages',
        ], 1).toInt();
        for (var page = 2; page <= orderTotalPages; page++) {
          orderRows.addAll(
            apiItems(
              await _apiService.getOrders(
                page: page,
                limit: 100,
                branchId: _branchId,
              ),
            ),
          );
        }
        final orders = orderRows
            .map((raw) {
              return OrderSummary(
                code: apiString(raw, ['code', 'id']),
                id: apiString(raw, ['id']),
                version: apiNumber(raw, ['version'], 1).toInt(),
                channel: apiString(raw, [
                  'channelName',
                  'channel',
                  'paymentMethod',
                ], 'POS'),
                amount: apiNumber(raw, ['totalAmount', 'grandTotal']).toInt(),
                status: _orderStatus(
                  apiString(raw, ['orderStatus', 'status']),
                  apiString(raw, ['fulfillmentStatus']),
                ),
                branch: apiString(raw, ['branchName', 'branchId']),
              );
            })
            .toList(growable: false);
        final products = apiItems(responses[1])
            .map((raw) {
              return TopSellingProduct(
                name: apiString(raw, ['name', 'productName', 'skuName']),
                quantity: apiNumber(raw, ['unitsSold', 'quantity']).toInt(),
              );
            })
            .toList(growable: false);
        emit(
          state.copyWith(
            status: OrderManagementStatus.success,
            orders: orders,
            topSellingProducts: products,
            lowStockCount: apiNumber(responses[2], [
              'belowMinCount',
              'lowStockCount',
            ]).toInt(),
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            status: OrderManagementStatus.failure,
            errorMessage: apiError(error),
          ),
        );
      }
      return;
    }

    // TODO: Replace fake data with data from OrderRepository.
    await Future<void>.delayed(const Duration(milliseconds: 400));

    emit(
      state.copyWith(
        status: OrderManagementStatus.success,
        orders: const [
          OrderSummary(
            code: '#OD20260901',
            channel: 'Shopee',
            amount: 350000,
            status: OrderStatus.pending,
            branch: 'Downtown',
          ),
          OrderSummary(
            code: '#OD20260800',
            channel: 'POS',
            amount: 520000,
            status: OrderStatus.completed,
            branch: 'Downtown',
          ),
          OrderSummary(
            code: '#OD20260899',
            channel: 'Website',
            amount: 780000,
            status: OrderStatus.shipping,
            branch: 'Westside',
          ),
          OrderSummary(
            code: '#OD20260898',
            channel: 'Lazada',
            amount: 1200000,
            status: OrderStatus.cancelled,
            branch: 'Riverside',
          ),
        ],
        topSellingProducts: const [
          TopSellingProduct(name: 'T-shirt', quantity: 120),
          TopSellingProduct(name: 'Jeans', quantity: 87),
          TopSellingProduct(name: 'Women dress', quantity: 56),
        ],
        lowStockCount: 8,
      ),
    );
  }

  OrderStatus _orderStatus(String orderStatus, String fulfillmentStatus) {
    final order = orderStatus.toUpperCase();
    final fulfillment = fulfillmentStatus.toUpperCase();
    if (order == 'CANCELLED' || order == 'CANCELED') {
      return OrderStatus.cancelled;
    }
    if (order == 'COMPLETED' || fulfillment == 'FULFILLED') {
      return OrderStatus.completed;
    }
    if (order == 'CONFIRMED' ||
        [
          'RESERVED',
          'PICKING',
          'PACKING',
          'SHIPPING',
          'SHIPPED',
        ].contains(fulfillment)) {
      return OrderStatus.shipping;
    }
    return OrderStatus.pending;
  }

  void filterChanged(OrderFilter filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  void searchChanged(String query) {
    emit(state.copyWith(searchQuery: query));
  }
}
