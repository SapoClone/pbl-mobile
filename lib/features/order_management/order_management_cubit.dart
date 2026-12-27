import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/utils/hidden_demo_content.dart';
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
        // Match the web order table's page size. The API may cap larger
        // requests, so requesting 100 can make its pagination metadata drift.
        const pageSize = 25;
        final firstPage = await _apiService.getOrders(
          page: 1,
          limit: pageSize,
        );
        final orderRows = <Map<String, dynamic>>[];
        var pageResponse = firstPage;
        var page = 1;
        while (true) {
          final pageRows = apiItems(pageResponse);
          orderRows.addAll(pageRows);
          final pagination = _pagination(pageResponse);
          final totalPages = apiNumber(pagination, ['totalPages']).toInt();
          final nextPage = apiNumber(pagination, ['nextPage']).toInt();
          final totalRecords = apiNumber(pagination, [
            'totalRecords',
            'total',
          ]).toInt();
          final hasMore = totalPages > page
              ? true
              : nextPage > page
              ? true
              : totalRecords > orderRows.length
              ? true
              : totalPages == 0 && pageRows.length == pageSize;
          if (!hasMore || pageRows.isEmpty) break;
          page = nextPage > page ? nextPage : page + 1;
          pageResponse = await _apiService.getOrders(
            page: page,
            limit: pageSize,
          );
        }

        // Dashboard summaries are secondary to the order list. A failure in
        // any of these endpoints must not hide orders that loaded successfully.
        final topProductsResponse = await _loadOptional(
          () => _apiService.getDashboardTopProducts(limit: 3),
        );
        final stockSummaryResponse = await _loadOptional(
          () => _apiService.getStockSummary(branchId: _branchId),
        );
        final orderSummaryResponse = await _loadOptional(
          () => _apiService.getOrderSummary(),
        );
        final branchesResponse = await _loadOptional(
          () => _apiService.getBranches(),
        );
        final orders = orderRows
            .where((raw) {
              final orderName = apiString(raw, [
                'name',
                'orderName',
                'code',
                'id',
              ]);
              if (isHiddenDemoContentName(orderName)) return false;
              final items = apiItems({
                'data': raw['items'] ?? raw['lines'],
              });
              return !items.any(
                (item) =>
                    isHiddenDemoContentName(
                      apiString(item, ['productName', 'name', 'skuName']),
                    ),
              );
            })
            .map((raw) {
              return OrderSummary(
                code: apiString(raw, ['code', 'id']),
                id: apiString(raw, ['id']),
                version: apiNumber(raw, ['version'], 1).toInt(),
                channel: _orderChannel(raw),
                amount: apiNumber(raw, ['totalAmount', 'grandTotal']).toInt(),
                status: _orderStatus(apiString(raw, ['orderStatus', 'status'])),
                branch: _branchName(raw, branchesResponse),
              );
            })
            .toList(growable: false);
        final products = apiItems(topProductsResponse)
            .where(
              (raw) => !isHiddenDemoContentName(
                apiString(raw, ['name', 'productName', 'skuName']),
              ),
            )
            .map((raw) {
              return TopSellingProduct(
                name: apiString(raw, ['name', 'productName', 'skuName']),
                quantity: apiNumber(raw, ['unitsSold', 'quantity']).toInt(),
              );
            })
            .toList(growable: false);
        final orderSummary = apiMap(
          orderSummaryResponse['data'] ?? orderSummaryResponse,
        );
        final todaySummary = apiMap(orderSummary['today']);
        emit(
          state.copyWith(
            status: OrderManagementStatus.success,
            orders: orders,
            topSellingProducts: products,
            todayOrderCount: apiNumber(todaySummary, ['total']).toInt(),
            lowStockCount: apiNumber(stockSummaryResponse, [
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

  Map<String, dynamic> _pagination(Map<String, dynamic> response) {
    final pagination = apiMap(response['pagination']);
    if (pagination.isNotEmpty) return pagination;
    final data = apiMap(response['data']);
    final nestedPagination = apiMap(data['pagination']);
    if (nestedPagination.isNotEmpty) return nestedPagination;
    if (response.containsKey('totalPages') ||
        response.containsKey('totalRecords') ||
        response.containsKey('nextPage')) {
      return response;
    }
    return data;
  }

  Future<Map<String, dynamic>> _loadOptional(
    Future<Map<String, dynamic>> Function() load,
  ) async {
    try {
      return await load();
    } catch (_) {
      return const {};
    }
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

  String _orderChannel(Map<String, dynamic> order) {
    final channel = apiMap(order['channel']);
    final type = apiString(channel, ['type']).toUpperCase();
    final knownChannel = switch (type) {
      'POS' => 'POS',
      'WEBSITE' || 'WEB' => 'Website',
      'LAZADA' => 'Lazada',
      'SHOPEE' => 'Shopee',
      'TIKTOK_SHOP' => 'TikTok Shop',
      _ => '',
    };
    return knownChannel.isNotEmpty
        ? knownChannel
        : apiString(
            channel,
            ['name', 'type'],
            apiString(order, ['channelName', 'channelType'], 'POS'),
          );
  }

  String _branchName(
    Map<String, dynamic> order,
    Map<String, dynamic> branchResponse,
  ) {
    final branchId = apiString(order, ['branchId']);
    for (final branch in apiItems(branchResponse)) {
      if (apiString(branch, ['id']) == branchId) {
        return apiString(branch, ['name', 'code'], branchId);
      }
    }
    return apiString(order, ['branchName', 'branchId']);
  }

  void filterChanged(
    OrderFilter filter, {
    Set<OrderChannelFilter>? channels,
  }) {
    emit(
      state.copyWith(
        selectedFilter: filter,
        selectedChannels: channels,
      ),
    );
  }

  void searchChanged(String query) {
    emit(state.copyWith(searchQuery: query));
  }
}
