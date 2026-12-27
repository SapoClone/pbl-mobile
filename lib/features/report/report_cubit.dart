import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'report_state.dart';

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
        revenue: 0,
        revenueGrowth: 0,
        orderCount: 0,
        orderGrowth: 0,
        chartValues: const [],
        chartLabels: const [],
        products: const [],
        channels: const [],
        branches: const [],
      ),
    );
    final apiService = _apiService;
    if (apiService == null) {
      _emitFailure();
      return;
    }
    final range = _dateRange(selected, startDate, endDate);
    final from = DateFormat('yyyy-MM-dd').format(range.$1);
    final to = DateFormat('yyyy-MM-dd').format(range.$2);
    try {
      final chartResponse = selected == ReportPeriod.today
          ? apiService.getHourlySalesSummary(date: from)
          : apiService.getDashboardRevenueTrend(
              from: from,
              to: to,
              granularity: 'DAY',
            );
      final responses = await Future.wait([
        apiService.getSalesReport(from: from, to: to),
        apiService.getSalesByProduct(from: from, to: to),
        apiService.getSalesByChannel(from: from, to: to),
        apiService.getSalesByBranch(from: from, to: to),
        chartResponse,
      ]);
      final summary = {
        ...responses[0],
        ...apiMap(responses[0]['summary']),
        ...apiMap(responses[0]['totals']),
      };
      final metrics = apiMap(responses[0]['metrics']);
      final netSalesMetric = apiMap(metrics['netSalesRevenue']);
      final orderCountMetric = apiMap(metrics['orderCount']);
      final products = apiItems(responses[1])
          .map(
            (row) => ReportProduct(
              name: apiString(row, ['name', 'productName', 'skuName']),
              quantity: apiNumber(row, ['unitsSold', 'quantity']).toInt(),
              revenue: apiNumber(row, [
                'netSalesRevenue',
                'revenue',
                'netRevenue',
                'grossSalesRevenue',
              ]).toInt(),
            ),
          )
          .toList(growable: false);
      final channels = apiItems(responses[2])
          .map(
            (row) => ReportChannel(
              name: apiString(row, [
                'channelName',
                'channelType',
                'channel',
                'name',
              ]),
              percentage: apiNumber(row, [
                'revenueSharePct',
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
              revenue: apiNumber(row, [
                'netSalesRevenue',
                'revenue',
                'netRevenue',
                'grossSalesRevenue',
              ]).toInt(),
              orders: apiNumber(row, ['orderCount', 'orders']).toInt(),
              customers: apiNumber(row, ['customerCount', 'customers']).toInt(),
            ),
          )
          .toList(growable: false);
      final chartRows = selected == ReportPeriod.today
          ? apiItems({'data': responses[4]['points']})
          : apiItems(responses[4]);
      final hourly = selected == ReportPeriod.today;
      final compare = apiMap(responses[4]['compare']);
      final compareRows = hourly
          ? apiItems({'data': compare['points']}).take(chartRows.length)
          : const <Map<String, dynamic>>[];
      final chartRevenue = _sumMetric(chartRows, [
        'netSalesRevenue',
        'revenue',
        'netRevenue',
        'grossSalesRevenue',
        'gmv',
        'value',
      ]);
      final chartOrders = _sumMetric(chartRows, [
        'orderCount',
        'orders',
        'totalOrders',
      ]);
      final compareRevenue = _sumMetric(compareRows, ['revenue']);
      final compareOrders = _sumMetric(compareRows, ['orderCount']);
      final metricRevenue = apiNumber(netSalesMetric, ['current']);
      final summaryRevenue = metricRevenue != 0
          ? metricRevenue
          : apiNumber(summary, [
              'totalNetSalesRevenue',
              'netSalesRevenue',
              'revenue',
              'netRevenue',
              'totalRevenue',
              'grossSalesRevenue',
            ]);
      final metricOrders = apiNumber(orderCountMetric, ['current']);
      final summaryOrders = metricOrders != 0
          ? metricOrders
          : apiNumber(summary, ['orderCount', 'totalOrders']);
      final salesValues = chartRows
          .map(
            (row) => apiNumber(row, [
              'netSalesRevenue',
              'revenue',
              'netRevenue',
              'grossSalesRevenue',
              'value',
            ]).toDouble(),
          )
          .map((value) => value.abs() >= 1000 ? value / 1000000 : value)
          .toList(growable: false);
      emit(
        state.copyWith(
          status: ReportStatus.success,
          revenue: (hourly || summaryRevenue == 0)
              ? chartRevenue.toInt()
              : summaryRevenue.toInt(),
          revenueGrowth: hourly
              ? _growthPercent(chartRevenue, compareRevenue)
              : apiNumber(
                  netSalesMetric,
                  ['growthPct'],
                  apiNumber(summary, ['revenueGrowth', 'revenueChangePct']),
                ).toDouble(),
          orderCount: (hourly || summaryOrders == 0)
              ? chartOrders.toInt()
              : summaryOrders.toInt(),
          orderGrowth: hourly
              ? _growthPercent(chartOrders, compareOrders)
              : apiNumber(
                  orderCountMetric,
                  ['growthPct'],
                  apiNumber(summary, ['orderGrowth', 'orderChangePct']),
                ).toDouble(),
          chartValues: salesValues,
          chartLabels: chartRows
              .map((row) => _chartLabel(row, selected == ReportPeriod.today))
              .toList(growable: false),
          products: products,
          channels: channels,
          branches: branches,
        ),
      );
    } catch (_) {
      _emitFailure();
    }
  }

  void _emitFailure() {
    emit(
      state.copyWith(
        status: ReportStatus.failure,
        revenue: 0,
        revenueGrowth: 0,
        orderCount: 0,
        orderGrowth: 0,
        chartValues: const [],
        chartLabels: const [],
        products: const [],
        channels: const [],
        branches: const [],
        errorMessage: 'Không tải được dữ liệu báo cáo từ máy chủ.',
      ),
    );
  }
}

String _chartLabel(Map<String, dynamic> row, bool hourly) {
  if (hourly) {
    final hour = apiNumber(row, ['hour']).toInt();
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  final value = apiString(row, ['date', 'label', 'period']);
  final date = DateTime.tryParse(value);
  return date == null ? value : DateFormat('dd/MM').format(date);
}

num _sumMetric(Iterable<Map<String, dynamic>> rows, List<String> keys) =>
    rows.fold<num>(0, (sum, row) => sum + apiNumber(row, keys));

double _growthPercent(num current, num previous) =>
    previous <= 0 ? 0 : ((current - previous) / previous) * 100;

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
