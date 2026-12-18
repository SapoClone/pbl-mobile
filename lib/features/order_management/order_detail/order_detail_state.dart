import 'package:equatable/equatable.dart';

import '../order_management_state.dart';

enum OrderDetailStatus { initial, loading, success, failure }

class OrderCustomer extends Equatable {
  const OrderCustomer({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  List<Object> get props => [name, phone];
}

class OrderProductLine extends Equatable {
  const OrderProductLine({
    required this.name,
    required this.variant,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final String variant;
  final int quantity;
  final int unitPrice;

  int get total => quantity * unitPrice;

  @override
  List<Object> get props => [name, variant, quantity, unitPrice];
}

class OrderTimelineStep extends Equatable {
  const OrderTimelineStep({
    required this.title,
    required this.isCompleted,
    this.isCurrent = false,
  });

  final String title;
  final bool isCompleted;
  final bool isCurrent;

  @override
  List<Object> get props => [title, isCompleted, isCurrent];
}

class OrderDetailState extends Equatable {
  const OrderDetailState({
    required this.orderCode,
    this.status = OrderDetailStatus.initial,
    this.orderStatus = OrderStatus.pending,
    this.fulfillmentStatus = 'unfulfilled',
    this.channel = 'Shopee',
    this.channelType = '',
    this.customer = const OrderCustomer(name: '', phone: ''),
    this.products = const [],
    this.subtotalAmount,
    this.shippingFee = 30000,
    this.taxAmount = 0,
    this.discount = 0,
    this.totalAmount,
    this.timeline = const [],
    this.errorMessage,
  });

  final String orderCode;
  final OrderDetailStatus status;
  final OrderStatus orderStatus;
  final String fulfillmentStatus;
  final String channel;
  final String channelType;
  final OrderCustomer customer;
  final List<OrderProductLine> products;
  final int? subtotalAmount;
  final int shippingFee;
  final int taxAmount;
  final int discount;
  final int? totalAmount;
  final List<OrderTimelineStep> timeline;
  final String? errorMessage;

  String get nextActionLabel {
    if (orderStatus == OrderStatus.completed) return 'Order completed';
    if (orderStatus == OrderStatus.cancelled) return 'Order cancelled';
    switch (fulfillmentStatus.toLowerCase()) {
      case 'delivered':
        return 'Delivered; awaiting payment';
      case 'returned':
        return 'Order returned';
      case 'packing':
        return 'Mark as shipping';
      case 'shipping':
        return 'Mark as delivered';
      case 'unfulfilled':
        if (orderStatus == OrderStatus.pending) return 'Confirm order';
        return (channelType.toLowerCase() == 'pos' ||
                channel.toLowerCase() == 'pos')
            ? 'Complete order'
            : 'Start packing';
      default:
        return 'Update order';
    }
  }

  bool get canUpdate =>
      orderStatus != OrderStatus.completed &&
      orderStatus != OrderStatus.cancelled &&
      fulfillmentStatus.toLowerCase() != 'delivered' &&
      fulfillmentStatus.toLowerCase() != 'returned';

  int get subtotal =>
      subtotalAmount ?? products.fold(0, (sum, item) => sum + item.total);

  int get total => totalAmount ?? subtotal + shippingFee + taxAmount - discount;

  OrderDetailState copyWith({
    String? orderCode,
    OrderDetailStatus? status,
    OrderStatus? orderStatus,
    String? fulfillmentStatus,
    String? channel,
    String? channelType,
    OrderCustomer? customer,
    List<OrderProductLine>? products,
    int? subtotalAmount,
    int? shippingFee,
    int? taxAmount,
    int? discount,
    int? totalAmount,
    List<OrderTimelineStep>? timeline,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrderDetailState(
      orderCode: orderCode ?? this.orderCode,
      status: status ?? this.status,
      orderStatus: orderStatus ?? this.orderStatus,
      fulfillmentStatus: fulfillmentStatus ?? this.fulfillmentStatus,
      channel: channel ?? this.channel,
      channelType: channelType ?? this.channelType,
      customer: customer ?? this.customer,
      products: products ?? this.products,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      shippingFee: shippingFee ?? this.shippingFee,
      taxAmount: taxAmount ?? this.taxAmount,
      discount: discount ?? this.discount,
      totalAmount: totalAmount ?? this.totalAmount,
      timeline: timeline ?? this.timeline,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    orderCode,
    status,
    orderStatus,
    fulfillmentStatus,
    channel,
    channelType,
    customer,
    products,
    subtotalAmount,
    shippingFee,
    taxAmount,
    discount,
    totalAmount,
    timeline,
    errorMessage,
  ];
}
