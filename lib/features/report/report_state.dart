import 'package:equatable/equatable.dart';

enum ReportStatus { initial, loading, success, failure }

enum ReportPeriod { today, sevenDays, thirtyDays, custom }

enum ReportDetailType { sales, products, branches }

class ReportProduct extends Equatable {
  const ReportProduct({
    required this.name,
    required this.quantity,
    required this.revenue,
  });

  final String name;
  final int quantity;
  final int revenue;

  @override
  List<Object> get props => [name, quantity, revenue];
}

class ReportChannel extends Equatable {
  const ReportChannel({required this.name, required this.percentage});

  final String name;
  final double percentage;

  @override
  List<Object> get props => [name, percentage];
}

class BranchReport extends Equatable {
  const BranchReport({
    required this.name,
    required this.revenue,
    required this.orders,
    required this.customers,
  });

  final String name;
  final int revenue;
  final int orders;
  final int customers;

  @override
  List<Object> get props => [name, revenue, orders, customers];
}

class ReportState extends Equatable {
  const ReportState({
    this.status = ReportStatus.initial,
    this.period = ReportPeriod.sevenDays,
    this.revenue = 0,
    this.revenueGrowth = 0,
    this.orderCount = 0,
    this.orderGrowth = 0,
    this.chartValues = const [],
    this.chartLabels = const [],
    this.customStartDate,
    this.customEndDate,
    this.products = const [],
    this.channels = const [],
    this.branches = const [],
    this.errorMessage,
  });

  final ReportStatus status;
  final ReportPeriod period;
  final int revenue;
  final double revenueGrowth;
  final int orderCount;
  final double orderGrowth;
  final List<double> chartValues;
  final List<String> chartLabels;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final List<ReportProduct> products;
  final List<ReportChannel> channels;
  final List<BranchReport> branches;
  final String? errorMessage;

  ReportState copyWith({
    ReportStatus? status,
    ReportPeriod? period,
    int? revenue,
    double? revenueGrowth,
    int? orderCount,
    double? orderGrowth,
    List<double>? chartValues,
    List<String>? chartLabels,
    DateTime? customStartDate,
    DateTime? customEndDate,
    List<ReportProduct>? products,
    List<ReportChannel>? channels,
    List<BranchReport>? branches,
    String? errorMessage,
  }) {
    return ReportState(
      status: status ?? this.status,
      period: period ?? this.period,
      revenue: revenue ?? this.revenue,
      revenueGrowth: revenueGrowth ?? this.revenueGrowth,
      orderCount: orderCount ?? this.orderCount,
      orderGrowth: orderGrowth ?? this.orderGrowth,
      chartValues: chartValues ?? this.chartValues,
      chartLabels: chartLabels ?? this.chartLabels,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
      products: products ?? this.products,
      channels: channels ?? this.channels,
      branches: branches ?? this.branches,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    period,
    revenue,
    revenueGrowth,
    orderCount,
    orderGrowth,
    chartValues,
    chartLabels,
    customStartDate,
    customEndDate,
    products,
    channels,
    branches,
    errorMessage,
  ];
}
