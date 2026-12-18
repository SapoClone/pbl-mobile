import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/report/report_cubit.dart';
import 'package:flutter_template/features/report/report_state.dart';

void main() {
  group('ReportCubit custom period', () {
    test('loads a single selected day', () async {
      final cubit = ReportCubit();
      addTearDown(cubit.close);
      final date = DateTime(2026, 10, 10);

      await cubit.load(
        period: ReportPeriod.custom,
        customStartDate: date,
        customEndDate: date,
      );

      expect(cubit.state.period, ReportPeriod.custom);
      expect(cubit.state.customStartDate, date);
      expect(cubit.state.customEndDate, date);
      expect(cubit.state.chartLabels, [
        '8h',
        '10h',
        '12h',
        '14h',
        '16h',
        '18h',
        '20h',
      ]);
      expect(cubit.state.chartValues, hasLength(7));
      expect(cubit.state.orderCount, 42);
    });

    test('uses an inclusive custom date range', () async {
      final cubit = ReportCubit();
      addTearDown(cubit.close);

      await cubit.load(
        period: ReportPeriod.custom,
        customStartDate: DateTime(2026, 10, 10),
        customEndDate: DateTime(2026, 10, 12),
      );

      expect(cubit.state.chartLabels, ['10/10', '11/10', '12/10']);
      expect(cubit.state.chartValues, hasLength(3));
      expect(cubit.state.orderCount, 42 * 3);
    });

    test('samples long ranges into seven readable chart columns', () async {
      final cubit = ReportCubit();
      addTearDown(cubit.close);

      await cubit.load(
        period: ReportPeriod.custom,
        customStartDate: DateTime(2026, 9, 1),
        customEndDate: DateTime(2026, 9, 30),
      );

      expect(cubit.state.chartLabels, hasLength(7));
      expect(cubit.state.chartLabels.first, '01/09');
      expect(cubit.state.chartLabels.last, '30/09');
      expect(cubit.state.orderCount, 42 * 30);
    });
  });
}
