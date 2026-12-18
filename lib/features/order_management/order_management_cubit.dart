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
          _apiService.getOrderSummary(branchId: _branchId),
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
                channel: apiString(
                  apiMap(raw['channel']),
                  ['name', 'type'],
                  apiString(raw, [
                    'channelName',
                    'channelType',
                    'paymentMethod',
                  ], 'POS'),
                ),
                amount: apiNumber(raw, ['totalAmount', 'grandTotal']).toInt(),
                status: _orderStatus(
                  apiString(raw, ['orderStatus', 'status']),
                ),
                branch:
                    state.fixedBranch ??
                    apiString(raw, ['branchName', 'branchId']),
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
        final orderSummary = apiMap(responses[3]['data'] ?? responses[3]);
        final todaySummary = apiMap(orderSummary['today']);
        emit(
          state.copyWith(
            status: OrderManagementStatus.success,
            orders: orders,
            topSellingProducts: products,
            todayOrderCount: apiNumber(todaySummary, ['total']).toInt(),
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

    emit(
      state.copyWith(
        status: OrderManagementStatus.failure,
        errorMessage: 'Order API is not configured.',
      ),
    );
  }

  OrderStatus _orderStatus(String orderStatus) {
    final order = orderStatus.toUpperCase();
    if (order == 'CANCELLED' || order == 'CANCELED') {
      return OrderStatus.cancelled;
    }
    if (order == 'COMPLETED') {
      return OrderStatus.completed;
    }
    if (order == 'CONFIRMED') {
      return OrderStatus.processing;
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
