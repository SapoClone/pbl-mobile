import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../common/resources/app_theme.dart';
import '../../common/widgets/app_bottom_navigation.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'report_cubit.dart';
import 'report_state.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _fontFamily = AppTheme.fontFamily;

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => ReportCubit(
        branchId: auth.activeBranchId,
        apiService: getIt<ApiService>(),
      )..load(),
      child: const _ReportView(),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportCubit, ReportState>(
      builder: (context, state) {
        final canManageMultipleBranches =
            getIt<AuthenticationRepository>().canManageMultipleBranches;
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 78,
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reports',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Business overview',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          body: RefreshIndicator(
            color: _blue,
            onRefresh: context.read<ReportCubit>().load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                _PeriodSelector(state: state),
                const SizedBox(height: 14),
                if (state.status == ReportStatus.failure)
                  _ReportErrorMessage(
                    message: state.errorMessage,
                    onRetry: context.read<ReportCubit>().load,
                  )
                else if (state.status == ReportStatus.loading &&
                    state.chartValues.isEmpty)
                  const SizedBox(
                    height: 360,
                    child: Center(
                      child: CircularProgressIndicator(color: _blue),
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          label: 'Doanh thu',
                          value: _money(state.revenue),
                          growth: state.revenueGrowth,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          label: 'Orders',
                          value: '${state.orderCount}',
                          growth: state.orderGrowth,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_chartTitle(state), style: _titleStyle),
                        const SizedBox(height: 16),
                        _InteractiveBarChart(
                          values: state.chartValues,
                          labels: state.chartLabels,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ReportLink(
                    icon: Icons.show_chart_rounded,
                    title: 'Sales report',
                    subtitle: 'Revenue and sales channels',
                    onTap: () => context.pushNamed(
                      AppRouteName.reportDetail,
                      extra: ReportDetailType.sales,
                    ),
                  ),
                  _ReportLink(
                    icon: Icons.inventory_2_outlined,
                    title: 'Product report',
                    subtitle: 'Best-selling products',
                    onTap: () => context.pushNamed(
                      AppRouteName.reportDetail,
                      extra: ReportDetailType.products,
                    ),
                  ),
                  if (canManageMultipleBranches)
                    _ReportLink(
                      icon: Icons.store_outlined,
                      title: 'Branch report',
                      subtitle: 'Performance by store',
                      onTap: () => context.pushNamed(
                        AppRouteName.reportDetail,
                        extra: ReportDetailType.branches,
                      ),
                    ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: _ReportNavigationBar(
            onSelected: (index) {
              if (index == 0) context.goNamed(AppRouteName.home);
              if (index == 1) context.goNamed(AppRouteName.orderManagement);
              if (index == 2) context.pushNamed(AppRouteName.productScan);
              if (index == 4) context.goNamed(AppRouteName.more);
            },
          ),
        );
      },
    );
  }
}

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({super.key, required this.type});

  final ReportDetailType type;

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => ReportCubit(
        branchId: auth.activeBranchId,
        apiService: getIt<ApiService>(),
      )..load(),
      child: BlocBuilder<ReportCubit, ReportState>(
        builder: (context, state) {
          final title = switch (type) {
            ReportDetailType.sales => 'Sales report',
            ReportDetailType.products => 'Product report',
            ReportDetailType.branches => 'Branch report',
          };
          return Scaffold(
            backgroundColor: _background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  fontFamily: _fontFamily,
                  color: _textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            body:
                state.status == ReportStatus.loading &&
                    state.chartValues.isEmpty
                ? const Center(child: CircularProgressIndicator(color: _blue))
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      _PeriodSelector(state: state),
                      const SizedBox(height: 14),
                      if (state.status == ReportStatus.failure)
                        _ReportErrorMessage(
                          message: state.errorMessage,
                          onRetry: context.read<ReportCubit>().load,
                        )
                      else ...[
                        if (type == ReportDetailType.sales)
                          _SalesReport(state: state),
                        if (type == ReportDetailType.products)
                          _ProductReport(products: state.products),
                        if (type == ReportDetailType.branches)
                          _BranchReportList(branches: state.branches),
                      ],
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ReportErrorMessage extends StatelessWidget {
  const _ReportErrorMessage({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message ?? 'Could not load report data from the server.'),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    ),
  );
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.state});
  final ReportState state;

  @override
  Widget build(BuildContext context) {
    const items = [
      (ReportPeriod.today, 'Today'),
      (ReportPeriod.sevenDays, '7 days'),
      (ReportPeriod.thirtyDays, '30 days'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            items.map((item) {
              final active = state.period == item.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(item.$2),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: _blue,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: active ? _blue : _border),
                  labelStyle: TextStyle(
                    fontFamily: _fontFamily,
                    color: active ? Colors.white : _textSecondary,
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) =>
                      context.read<ReportCubit>().load(period: item.$1),
                ),
              );
            }).toList()..add(
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_customPeriodLabel(state)),
                  avatar: state.period == ReportPeriod.custom
                      ? null
                      : const Icon(Icons.calendar_month_outlined, size: 15),
                  selected: state.period == ReportPeriod.custom,
                  showCheckmark: false,
                  selectedColor: _blue,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: state.period == ReportPeriod.custom
                        ? _blue
                        : _border,
                  ),
                  labelStyle: TextStyle(
                    fontFamily: _fontFamily,
                    color: state.period == ReportPeriod.custom
                        ? Colors.white
                        : _textSecondary,
                    fontSize: 11,
                    fontWeight: state.period == ReportPeriod.custom
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  onSelected: (_) => _selectCustomPeriod(context, state),
                ),
              ),
            ),
      ),
    );
  }
}

enum _CustomPeriodMode { singleDay, dateRange }

Future<void> _selectCustomPeriod(
  BuildContext context,
  ReportState state,
) async {
  final mode = await showModalBottomSheet<_CustomPeriodMode>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select report period', style: _titleStyle),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.today_outlined, color: _blue),
              title: const Text('Specific date'),
              subtitle: const Text('View a report for one day'),
              onTap: () =>
                  Navigator.pop(sheetContext, _CustomPeriodMode.singleDay),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range_outlined, color: _blue),
              title: const Text('Date range'),
              subtitle: const Text('Select a start and end date'),
              onTap: () =>
                  Navigator.pop(sheetContext, _CustomPeriodMode.dateRange),
            ),
          ],
        ),
      ),
    ),
  );
  if (mode == null || !context.mounted) return;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final firstDate = DateTime(2000);
  if (mode == _CustomPeriodMode.singleDay) {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: state.customStartDate ?? today,
      firstDate: firstDate,
      lastDate: today,
      helpText: 'SELECT REPORT DATE',
      cancelText: 'CANCEL',
      confirmText: 'SELECT',
      builder: _buildDatePickerTheme,
    );
    if (selectedDate == null || !context.mounted) return;
    await context.read<ReportCubit>().load(
      period: ReportPeriod.custom,
      customStartDate: selectedDate,
      customEndDate: selectedDate,
    );
    return;
  }

  final initialStart = state.customStartDate ?? today;
  final initialEnd = state.customEndDate ?? initialStart;
  final selectedRange = await showDateRangePicker(
    context: context,
    firstDate: firstDate,
    lastDate: today,
    initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
    helpText: 'SELECT REPORT DATE RANGE',
    cancelText: 'CANCEL',
    confirmText: 'SELECT',
    saveText: 'SELECT',
    builder: _buildDatePickerTheme,
  );
  if (selectedRange == null || !context.mounted) return;
  await context.read<ReportCubit>().load(
    period: ReportPeriod.custom,
    customStartDate: selectedRange.start,
    customEndDate: selectedRange.end,
  );
}

Widget _buildDatePickerTheme(BuildContext context, Widget? child) {
  final baseTheme = ThemeData.light(useMaterial3: true);
  return Theme(
    data: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(fontFamily: _fontFamily),
      primaryTextTheme: baseTheme.primaryTextTheme.apply(
        fontFamily: _fontFamily,
      ),
      scaffoldBackgroundColor: Colors.white,
      canvasColor: Colors.white,
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: _blue,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: _textPrimary,
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: Colors.white,
        headerForegroundColor: _textPrimary,
        rangePickerBackgroundColor: Colors.white,
        rangePickerSurfaceTintColor: Colors.transparent,
        rangePickerHeaderBackgroundColor: Colors.white,
        rangePickerHeaderForegroundColor: _textPrimary,
      ),
    ),
    child: child ?? const SizedBox.shrink(),
  );
}

String _customPeriodLabel(ReportState state) {
  if (state.period != ReportPeriod.custom || state.customStartDate == null) {
    return 'Custom';
  }
  final dateFormat = DateFormat('dd/MM/yyyy');
  final start = dateFormat.format(state.customStartDate!);
  final endDate = state.customEndDate ?? state.customStartDate!;
  if (DateUtils.isSameDay(state.customStartDate, endDate)) return start;
  return '$start - ${dateFormat.format(endDate)}';
}

String _chartTitle(ReportState state) {
  if (state.period != ReportPeriod.custom) {
    return switch (state.period) {
      ReportPeriod.today => "Today's revenue",
      ReportPeriod.sevenDays => '7-day revenue',
      ReportPeriod.thirtyDays => '30-day revenue',
      ReportPeriod.custom => 'Doanh thu',
    };
  }
  return 'Doanh thu ${_customPeriodLabel(state)}';
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.growth,
  });
  final String label;
  final String value;
  final double growth;

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '+${growth.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _green,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _SalesReport extends StatelessWidget {
  const _SalesReport({required this.state});
  final ReportState state;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _SummaryCard(
        label: 'Doanh thu',
        value: _money(state.revenue),
        growth: state.revenueGrowth,
      ),
      const SizedBox(height: 12),
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Revenue chart', style: _titleStyle),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: CustomPaint(
                painter: ReportLinePainter(state.chartValues),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sales channels', style: _titleStyle),
            const SizedBox(height: 12),
            ...state.channels.map(
              (channel) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: Text(
                        channel.name,
                        style: const TextStyle(
                          fontFamily: _fontFamily,
                          color: _textPrimary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: channel.percentage / 100,
                        color: _blue,
                        backgroundColor: _blueLight,
                        borderRadius: BorderRadius.circular(8),
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${channel.percentage.toInt()}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: _fontFamily,
                          color: _textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ProductReport extends StatelessWidget {
  const _ProductReport({required this.products});
  final List<ReportProduct> products;

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Top products', style: _titleStyle),
        const SizedBox(height: 8),
        ...products.indexed.map(
          (entry) => Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: entry.$1 == products.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: _border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _blueLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.checkroom_rounded,
                    color: _blue,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(child: Text(entry.$2.name, style: _titleStyle)),
                Text(
                  '${entry.$2.quantity}',
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 18),
                SizedBox(
                  width: 84,
                  child: Text(
                    _money(entry.$2.revenue),
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: _textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _BranchReportList extends StatelessWidget {
  const _BranchReportList({required this.branches});
  final List<BranchReport> branches;

  @override
  Widget build(BuildContext context) => Column(
    children: branches
        .map(
          (branch) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storefront_rounded, color: _blue),
                      const SizedBox(width: 9),
                      Expanded(child: Text(branch.name, style: _titleStyle)),
                      Text(
                        _money(branch.revenue),
                        style: const TextStyle(
                          fontFamily: _fontFamily,
                          color: _blue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _SmallMetric(
                          label: 'Orders',
                          value: '${branch.orders}',
                        ),
                      ),
                      Expanded(
                        child: _SmallMetric(
                          label: 'Customers',
                          value: '${branch.customers}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _SmallMetric extends StatelessWidget {
  const _SmallMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: _textSecondary,
          fontSize: 10,
        ),
      ),
      const SizedBox(height: 3),
      Text(value, style: _titleStyle),
    ],
  );
}

class _ReportLink extends StatelessWidget {
  const _ReportLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _blueLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: _blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _titleStyle),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _textSecondary),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      border: Border.all(color: _border),
    ),
    child: child,
  );
}

class _ReportNavigationBar extends StatelessWidget {
  const _ReportNavigationBar({required this.onSelected});
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) =>
      AppBottomNavigation(selectedIndex: 3, onSelected: onSelected);
}

class _InteractiveBarChart extends StatefulWidget {
  const _InteractiveBarChart({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  @override
  State<_InteractiveBarChart> createState() => _InteractiveBarChartState();
}

class _InteractiveBarChartState extends State<_InteractiveBarChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant _InteractiveBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values != widget.values ||
        oldWidget.labels != widget.labels) {
      _selectedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.isEmpty) return const SizedBox(height: 178);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const chartHeight = 150.0;
        const tooltipWidth = 116.0;
        final slot = width / widget.values.length;
        final maxValue = math.max(widget.values.reduce(math.max), 1.0);
        final selected = _selectedIndex;
        final tooltipLeft = selected == null
            ? 0.0
            : (selected * slot + slot / 2 - tooltipWidth / 2)
                  .clamp(0.0, math.max(0.0, width - tooltipWidth))
                  .toDouble();
        final tooltipTop = selected == null
            ? 0.0
            : math.max(
                0.0,
                chartHeight -
                    (widget.values[selected] / maxValue) * (chartHeight - 8) -
                    47,
              );
        return Semantics(
          label: 'Revenue chart. Tap a bar to view its value.',
          child: SizedBox(
            height: 178,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: chartHeight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      final index = (details.localPosition.dx / slot)
                          .floor()
                          .clamp(0, widget.values.length - 1);
                      setState(() => _selectedIndex = index);
                    },
                    child: CustomPaint(
                      painter: ReportBarPainter(widget.values),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                for (var index = 0; index < widget.values.length; index++)
                  Positioned(
                    top: 158,
                    left: index * slot,
                    width: slot,
                    child: Text(
                      index < widget.labels.length
                          ? widget.labels[index]
                          : '${index + 1}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                if (selected != null)
                  Positioned(
                    top: tooltipTop,
                    left: tooltipLeft,
                    width: tooltipWidth,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _textPrimary,
                          borderRadius: BorderRadius.circular(7),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x24000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Text(
                            '${selected < widget.labels.length ? widget.labels[selected] : ''}\n'
                            '${_money((widget.values[selected] * 1000000).round())}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: _fontFamily,
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ReportBarPainter extends CustomPainter {
  const ReportBarPainter(this.values);
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = math.max(values.reduce(math.max), 1.0);
    final slot = size.width / values.length;
    final paint = Paint()..color = _blue;
    for (var i = 0; i < values.length; i++) {
      final height = (values[i] / maxValue) * (size.height - 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * slot + slot * .22,
            size.height - height,
            slot * .56,
            height,
          ),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ReportBarPainter oldDelegate) =>
      oldDelegate.values != values;
}

class ReportLinePainter extends CustomPainter {
  const ReportLinePainter(this.values);
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxValue = values.reduce(math.max);
    final minValue = values.reduce(math.min);
    final range = math.max(maxValue - minValue, 1);
    final points = values.indexed
        .map(
          (entry) => Offset(
            size.width * entry.$1 / (values.length - 1),
            size.height -
                8 -
                ((entry.$2 - minValue) / range) * (size.height - 16),
          ),
        )
        .toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _blue
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = _blue);
    }
  }

  @override
  bool shouldRepaint(covariant ReportLinePainter oldDelegate) =>
      oldDelegate.values != values;
}

const _titleStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 13,
  fontWeight: FontWeight.w700,
);
String _money(int value) =>
    'VND ${NumberFormat.decimalPattern('en').format(value)}';
