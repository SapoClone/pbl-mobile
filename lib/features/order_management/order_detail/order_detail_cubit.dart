import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';
import '../order_management_state.dart';
import 'order_detail_state.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit({
    required String orderId,
    required String orderCode,
    required ApiService apiService,
  }) : _orderId = orderId,
       _apiService = apiService,
       super(OrderDetailState(orderCode: orderCode));

  final String _orderId;
  final ApiService _apiService;
  int _version = 1;

  Future<void> loadOrder() async {
    emit(state.copyWith(status: OrderDetailStatus.loading, clearError: true));
    try {
      final response = await _apiService.getOrderDetails(_orderId);
      _applyDetails(apiMap(response['data'] ?? response));
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  void _applyDetails(Map<String, dynamic> raw) {
    _version = apiNumber(raw, ['version'], _version).toInt();
    final rawStatus = apiString(raw, ['orderStatus', 'status']).toUpperCase();
    final orderStatus = switch (rawStatus) {
      'COMPLETED' || 'FULFILLED' || 'DELIVERED' => OrderStatus.completed,
      'SHIPPING' ||
      'SHIPPED' ||
      'PACKED' ||
      'CONFIRMED' => OrderStatus.shipping,
      'CANCELLED' || 'CANCELED' => OrderStatus.cancelled,
      _ => OrderStatus.pending,
    };
    final items = apiItems({'data': raw['items']})
        .map((item) {
          return OrderProductLine(
            name: apiString(item, [
              'productName',
              'name',
              'skuName',
            ], 'Product'),
            variant: apiString(item, ['variantName', 'variantLabel', 'sku']),
            quantity: apiNumber(item, ['quantity', 'qty']).toInt(),
            unitPrice: apiNumber(item, ['unitPrice', 'price']).toInt(),
          );
        })
        .toList(growable: true);
    final history = apiItems({'data': raw['history']});
    final timeline = history
        .map((item) {
          final status = apiString(item, [
            'toStatus',
            'to',
            'status',
          ]).toLowerCase();
          return OrderTimelineStep(
            title: status.isEmpty ? 'Updated' : status,
            isCompleted: true,
            isCurrent: false,
          );
        })
        .toList(growable: true);
    if (timeline.isNotEmpty) {
      timeline[timeline.length - 1] = OrderTimelineStep(
        title: timeline.last.title,
        isCompleted: true,
        isCurrent: true,
      );
    }
    emit(
      state.copyWith(
        status: OrderDetailStatus.success,
        orderStatus: orderStatus,
        channel: apiString(raw, [
          'channelName',
          'channelType',
          'channel',
        ], 'POS'),
        customer: OrderCustomer(
          name: apiString(raw, [
            'customerName',
            'customerFullName',
          ], 'Customer'),
          phone: apiString(raw, ['customerPhone', 'phone']),
        ),
        products: items,
        shippingFee: apiNumber(raw, ['shippingFee']).toInt(),
        discount: apiNumber(raw, ['discountAmount', 'discount']).toInt(),
        timeline: timeline,
        clearError: true,
      ),
    );
  }

  Future<void> updateOrder() async {
    if (state.orderStatus == OrderStatus.completed || _orderId.isEmpty) return;
    emit(state.copyWith(status: OrderDetailStatus.loading, clearError: true));
    try {
      final response = await _apiService.completeOrder(
        _orderId,
        body: {'version': _version},
      );
      _applyDetails(apiMap(response['data'] ?? response));
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }
}
