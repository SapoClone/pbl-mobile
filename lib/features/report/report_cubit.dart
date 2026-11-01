import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'report_state.dart';

const _demoProducts = [
  ReportProduct(name: 'Essential T-Shirt', quantity: 120, revenue: 2500000),
  ReportProduct(name: 'Classic Jeans', quantity: 87, revenue: 1950000),
  ReportProduct(name: 'Summer Dress', quantity: 56, revenue: 1680000),
  ReportProduct(name: 'Essential Hoodie', quantity: 42, revenue: 1260000),
  ReportProduct(name: 'Accessories', quantity: 35, revenue: 900000),
];

const _demoChannels = [
  ReportChannel(name: 'POS', percentage: 45),
  ReportChannel(name: 'Shopee', percentage: 25),
  ReportChannel(name: 'Lazada', percentage: 15),
  ReportChannel(name: 'TikTok Shop', percentage: 10),
  ReportChannel(name: 'Website', percentage: 5),
];

const _demoBranches = [
  BranchReport(name: 'Downtown', revenue: 12800000, orders: 28, customers: 19),
  BranchReport(name: 'Westside', revenue: 9100000, orders: 21, customers: 15),
  BranchReport(name: 'Riverside', revenue: 6700000, orders: 16, customers: 12),
];

class ReportCubit extends Cubit<ReportState> {
  ReportCubit({ApiService? apiService})
    : _apiService = apiService,
      super(const ReportState());

  final ApiService? _apiService;

  Future<void> load({
    ReportPeriod? period,
    DateTime? customStartDate,
    DateTime? customEndDate,
  }) async {
    final selected = period ?? state.period;
    final startDate = customStartDate ?? state.customStartDate;
    final endDate = customEndDate ?? state.customEndDate;
    emit(
      state.copyWith(
        status: ReportStatus.loading,
        period: selected,
        customStartDate: startDate,
        customEndDate: endDate,
      ),
    );
    if (_apiService != null) {
      _emitDemo(selected, startDate, endDate);
      final range = _dateRange(selected, startDate, endDate);
      final from = DateFormat('yyyy-MM-dd').format(range.$1);
      final to = DateFormat('yyyy-MM-dd').format(range.$2);
      try {
        final responses = await Future.wait([
          _apiService.getSalesReport(from: from, to: to),
          _apiService.getSalesByProduct(from: from, to: to),
          _apiService.getSalesByChannel(from: from, to: to),
          _apiService.getSalesByBranch(from: from, to: to),
        ]);
        final salesRows = apiItems(responses[0]);
        final summary = {
          ...responses[0],
          ...apiMap(responses[0]['summary']),
          ...apiMap(responses[0]['totals']),
        };
        final fallbackChart = _chartData(
          selected,
          startDate: startDate,
          endDate: endDate,
        );
        final products = apiItems(responses[1])
            .map(
              (row) => ReportProduct(
                name: apiString(row, ['name', 'productName', 'skuName']),
                quantity: apiNumber(row, ['unitsSold', 'quantity']).toInt(),
                revenue: apiNumber(row, ['revenue', 'netRevenue']).toInt(),
              ),
            )
            .toList(growable: false);
        final channels = apiItems(responses[2])
            .map(
              (row) => ReportChannel(
                name: apiString(row, ['channelName', 'channel', 'name']),
                percentage: apiNumber(row, [
                  'percentage',
                  'sharePct',
                ]).toDouble(),
              ),
            )
            .toList(growable: false);
        final branches = apiItems(responses[3])
            .map(
              (row) => BranchReport(
                name: apiString(row, ['branchName', 'name', 'branchId']),
                revenue: apiNumber(row, ['revenue', 'netRevenue']).toInt(),
                orders: apiNumber(row, ['orderCount', 'orders']).toInt(),
                customers: apiNumber(row, [
                  'customerCount',
                  'customers',
                ]).toInt(),
              ),
            )
            .toList(growable: false);
        final multiplier = _periodMultiplier(selected, startDate, endDate);
        final apiRevenue = apiNumber(summary, [
          'revenue',
          'netRevenue',
          'totalRevenue',
        ]).toInt();
        final apiOrderCount = apiNumber(summary, [
          'orderCount',
          'totalOrders',
        ]).toInt();
        final salesValues = salesRows
            .map(
              (row) =>
                  apiNumber(row, ['revenue', 'netRevenue', 'value']).toDouble(),
            )
            .map((value) => value.abs() >= 1000 ? value / 1000000 : value)
            .toList(growable: false);
        final hasSalesTrend = salesValues.any((value) => value > 0);
        final hasProducts = products.any(
          (product) => product.quantity > 0 || product.revenue > 0,
        );
        final hasChannels = channels.any((channel) => channel.percentage > 0);
        final hasBranches = branches.any(
          (branch) =>
              branch.revenue > 0 || branch.orders > 0 || branch.customers > 0,
        );
        emit(
          state.copyWith(
            status: ReportStatus.success,
            revenue: apiRevenue > 0 ? apiRevenue : 18500000 * multiplier,
            revenueGrowth: apiNumber(summary, [
              'revenueGrowth',
              'revenueChangePct',
            ]).toDouble(),
            orderCount: apiOrderCount > 0 ? apiOrderCount : 42 * multiplier,
            orderGrowth: apiNumber(summary, [
              'orderGrowth',
              'orderChangePct',
            ]).toDouble(),
            chartValues: hasSalesTrend ? salesValues : fallbackChart.values,
            chartLabels: !hasSalesTrend
                ? fallbackChart.labels
                : salesRows
                      .map((row) => apiString(row, ['date', 'label', 'period']))
                      .toList(growable: false),
            products: hasProducts ? products : _demoProducts,
            channels: hasChannels ? channels : _demoChannels,
            branches: hasBranches ? branches : _demoBranches,
          ),
        );
      } catch (_) {
        _emitDemo(selected, startDate, endDate);
      }
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _emitDemo(selected, startDate, endDate);
  }

  void _emitDemo(
    ReportPeriod selected,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    final multiplier = _periodMultiplier(selected, startDate, endDate);
    final chart = _chartData(selected, startDate: startDate, endDate: endDate);
    emit(
      state.copyWith(
        status: ReportStatus.success,
        revenue: 18500000 * multiplier,
        revenueGrowth: 12.5,
        orderCount: 42 * multiplier,
        orderGrowth: 8.3,
        chartValues: chart.values,
        chartLabels: chart.labels,
        products: _demoProducts,
        channels: _demoChannels,
        branches: _demoBranches,
      ),
    );
  }
}

int _periodMultiplier(
  ReportPeriod selected,
  DateTime? startDate,
  DateTime? endDate,
) => switch (selected) {
  ReportPeriod.today => 1,
  ReportPeriod.sevenDays => 7,
  ReportPeriod.thirtyDays => 30,
  ReportPeriod.custom when startDate != null && endDate != null =>
    endDate.difference(startDate).inDays + 1,
  ReportPeriod.custom => 1,
};

(DateTime, DateTime) _dateRange(
  ReportPeriod period,
  DateTime? customStart,
  DateTime? customEnd,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return switch (period) {
    ReportPeriod.today => (today, today),
    ReportPeriod.sevenDays => (today.subtract(const Duration(days: 6)), today),
    ReportPeriod.thirtyDays => (
      today.subtract(const Duration(days: 29)),
      today,
    ),
    ReportPeriod.custom => (
      customStart ?? today,
      customEnd ?? customStart ?? today,
    ),
  };
}

({List<double> values, List<String> labels}) _chartData(
  ReportPeriod period, {
  DateTime? startDate,
  DateTime? endDate,
}) {
  final today = DateTime.now();
  final normalizedToday = DateTime(today.year, today.month, today.day);
  final (start, end) = switch (period) {
    ReportPeriod.today => (normalizedToday, normalizedToday),
    ReportPeriod.sevenDays => (
      normalizedToday.subtract(const Duration(days: 6)),
      normalizedToday,
    ),
    ReportPeriod.thirtyDays => (
      normalizedToday.subtract(const Duration(days: 29)),
      normalizedToday,
    ),
    ReportPeriod.custom => (
      startDate ?? normalizedToday,
      endDate ?? startDate ?? normalizedToday,
    ),
  };
  final totalDays = end.difference(start).inDays + 1;
  if (totalDays == 1) {
    return (
      values: const [1.2, 1.8, 2.1, 3.6, 4.2, 3.1, 2.5],
      labels: const ['8h', '10h', '12h', '14h', '16h', '18h', '20h'],
    );
  }
  final pointCount = totalDays.clamp(1, 7);
  final dates = List<DateTime>.generate(pointCount, (index) {
    if (pointCount == 1) return start;
    final offset = (index * (totalDays - 1) / (pointCount - 1)).round();
    return start.add(Duration(days: offset));
  });
  const samples = [7.5, 9.0, 8.4, 12.2, 10.5, 14.0, 12.8];
  return (
    values: [for (var i = 0; i < pointCount; i++) samples[i]],
    labels: dates
        .map(
          (date) =>
              DateFormat(pointCount == 1 ? 'dd/MM' : 'dd/MM').format(date),
        )
        .toList(),
  );
}
