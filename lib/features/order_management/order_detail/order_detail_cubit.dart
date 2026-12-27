import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/utils/hidden_demo_content.dart';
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
      final responses = await Future.wait([
        _apiService.getOrder(_orderId),
        _apiService.getOrderHistory(_orderId),
      ]);
      _applyDetails(
        apiMap(responses[0]['data'] ?? responses[0]),
        apiItems(responses[1]),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  void _applyDetails(
    Map<String, dynamic> raw,
    List<Map<String, dynamic>> history,
  ) {
    _version = apiNumber(raw, ['version'], _version).toInt();
    final rawStatus = apiString(raw, ['orderStatus', 'status']).toLowerCase();
    final orderStatus = switch (rawStatus) {
      'completed' => OrderStatus.completed,
      'confirmed' => OrderStatus.processing,
      'cancelled' || 'canceled' => OrderStatus.cancelled,
      _ => OrderStatus.pending,
    };
    final fulfillmentStatus = apiString(raw, [
      'fulfillmentStatus',
    ], 'unfulfilled').toLowerCase();
    final channel = apiMap(raw['channel']);
    final items = apiItems({'data': raw['items']})
        .where(
          (item) => !isHiddenDemoContentName(
            apiString(item, ['productName', 'name', 'skuName']),
          ),
        )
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
    final timeline = history
        .map((item) {
          final status = apiString(item, ['to', 'toStatus', 'status']);
          final type = apiString(item, ['statusType']);
          return OrderTimelineStep(
            title: _timelineLabel(type, status),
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
        fulfillmentStatus: fulfillmentStatus,
        channel: apiString(channel, [
          'name',
          'type',
        ], apiString(raw, ['channelName', 'channelType'], 'POS')),
        channelType: apiString(channel, ['type']),
        customer: OrderCustomer(
          name: apiString(apiMap(raw['customer']), [
            'name',
            'fullName',
          ], apiString(raw, ['customerName', 'customerFullName'], 'Customer')),
          phone: apiString(apiMap(raw['customer']), [
            'phone',
            'phoneMasked',
          ], apiString(raw, ['customerPhone', 'phone'])),
        ),
        products: items,
        subtotalAmount: raw.containsKey('subtotal')
            ? apiNumber(raw, ['subtotal']).toInt()
            : null,
        shippingFee: apiNumber(raw, ['shippingFee']).toInt(),
        taxAmount: apiNumber(raw, ['taxAmount']).toInt(),
        discount: apiNumber(
          raw,
          ['discountAmount', 'discount'],
          apiNumber(raw, ['itemDiscountTotal']) +
              apiNumber(raw, ['orderDiscountTotal']) +
              apiNumber(raw, ['promotionDiscountTotal']),
        ).toInt(),
        totalAmount: raw.containsKey('totalAmount')
            ? apiNumber(raw, ['totalAmount']).toInt()
            : null,
        timeline: timeline,
        clearError: true,
      ),
    );
  }

  String _timelineLabel(String type, String status) {
    final normalized = status.toLowerCase();
    final label = switch (normalized) {
      'new' || 'pending' => 'Pending order',
      'confirmed' => 'Confirmed',
      'packing' => 'Packing',
      'shipping' => 'Shipping',
      'delivered' || 'completed' => 'Completed',
      'cancelled' || 'canceled' => 'Cancelled',
      'paid' => 'Payment received',
      'partially_paid' => 'Partially paid',
      'refunded' => 'Refunded',
      'unfulfilled' => 'Awaiting fulfillment',
      _ => status,
    };
    if (label.isNotEmpty) return label;
    return type.isEmpty ? 'Order updated' : type;
  }

  Future<void> updateOrder() async {
    if (!state.canUpdate || _orderId.isEmpty) return;
    emit(state.copyWith(status: OrderDetailStatus.loading, clearError: true));
    try {
      if (state.orderStatus == OrderStatus.pending) {
        await _apiService.confirmOrder(_orderId, body: {'version': _version});
      } else {
        switch (state.fulfillmentStatus.toLowerCase()) {
          case 'unfulfilled':
            if (state.channelType.toLowerCase() == 'pos' ||
                state.channel.toLowerCase() == 'pos') {
              await _apiService.completeOrder(
                _orderId,
                body: {'version': _version},
              );
              break;
            } else {
              await _apiService.packOrder(
                _orderId,
                body: {'version': _version},
              );
              break;
            }
          case 'packing':
            await _apiService.shipOrder(
              _orderId,
              body: {'version': _version},
            );
            break;
          case 'shipping':
            await _apiService.completeOrder(
              _orderId,
              body: {'version': _version},
            );
            break;
          default:
            return;
        }
      }
      await loadOrder();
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
