import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  ReportCubit() : super(const ReportState());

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
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final multiplier = switch (selected) {
      ReportPeriod.today => 1,
      ReportPeriod.sevenDays => 7,
      ReportPeriod.thirtyDays => 30,
      ReportPeriod.custom when startDate != null && endDate != null =>
        endDate.difference(startDate).inDays + 1,
      ReportPeriod.custom => 1,
    };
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
        products: const [
          ReportProduct(name: 'Áo thun', quantity: 120, revenue: 2500000),
          ReportProduct(name: 'Quần jean', quantity: 87, revenue: 1950000),
          ReportProduct(name: 'Váy nữ', quantity: 56, revenue: 1680000),
          ReportProduct(name: 'Áo hoodie', quantity: 42, revenue: 1260000),
          ReportProduct(name: 'Phụ kiện', quantity: 35, revenue: 900000),
        ],
        channels: const [
          ReportChannel(name: 'POS', percentage: 45),
          ReportChannel(name: 'Shopee', percentage: 25),
          ReportChannel(name: 'Lazada', percentage: 15),
          ReportChannel(name: 'TikTok Shop', percentage: 10),
          ReportChannel(name: 'Website', percentage: 5),
        ],
        branches: const [
          BranchReport(
            name: 'Hải Châu',
            revenue: 12800000,
            orders: 28,
            customers: 19,
          ),
          BranchReport(
            name: 'Thanh Khê',
            revenue: 9100000,
            orders: 21,
            customers: 15,
          ),
          BranchReport(
            name: 'Sơn Trà',
            revenue: 6700000,
            orders: 16,
            customers: 12,
          ),
        ],
      ),
    );
  }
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
