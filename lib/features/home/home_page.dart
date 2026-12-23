import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../common/resources/app_colors.dart';
import '../../common/resources/app_theme.dart';
import '../../common/widgets/app_bottom_navigation.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'home_cubit.dart';
import 'home_state.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;
const _tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        authenticationRepository: getIt<AuthenticationRepository>(),
        apiService: getIt<ApiService>(),
      )..loadDashboard(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _HomeHero(
                  branchName: state.branchName,
                  revenue: state.periodRevenue,
                  growth: state.revenueGrowth,
                  chartValues: state.weeklyRevenue,
                  onLogout: () async {
                    await context.read<HomeCubit>().logout();
                    if (context.mounted) {
                      context.goNamed(AppRouteName.signIn);
                    }
                  },
                ),
                Expanded(
                  child:
                      state.status == HomeStatus.loading &&
                          state.weeklyRevenue.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: _blue),
                        )
                      : state.status == HomeStatus.failure
                      ? RefreshIndicator(
                          color: _blue,
                          onRefresh: context.read<HomeCubit>().loadDashboard,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: 220,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      state.errorMessage ??
                                          'Could not load dashboard data. Pull down to retry.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: _textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: _blue,
                          onRefresh: context.read<HomeCubit>().loadDashboard,
                          child: _DashboardContent(state: state),
                        ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _HomeNavigationBar(
            selectedIndex: state.selectedNavigationIndex,
            onSelected: (index) {
              if (index == 1) {
                context.goNamed(AppRouteName.orderManagement);
                return;
              }
              if (index == 4) {
                context.goNamed(AppRouteName.more);
                return;
              }
              if (index == 3) {
                context.goNamed(AppRouteName.reports);
                return;
              }
              if (index == 2) {
                context.pushNamed(AppRouteName.productScan);
                return;
              }
              context.read<HomeCubit>().navigationChanged(index);
            },
          ),
        );
      },
    );
  }
}

// Kept as a compact fallback for narrow embedded layouts.
// ignore: unused_element
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.branchName, required this.onLogout});

  final String branchName;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          PopupMenuButton<String>(
            tooltip: 'Account',
            onSelected: (value) async {
              if (value == 'profile') {
                await context.pushNamed(AppRouteName.profile);
                if (context.mounted) {
                  await context.read<HomeCubit>().loadDashboard();
                }
              }
              if (value == 'logout') onLogout();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  '$branchName branch',
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, color: _blue, size: 20),
                    SizedBox(width: 10),
                    Text('Account', style: TextStyle(fontFamily: _fontFamily)),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, color: _red, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Sign out',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: _red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: _blueLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: _blue,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  branchName,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: _textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
          const Spacer(),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => context.pushNamed(AppRouteName.notifications),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: _textPrimary,
                  size: 25,
                ),
              ),
              Positioned(
                right: 9,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _red,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.branchName,
    required this.revenue,
    required this.growth,
    required this.chartValues,
    required this.onLogout,
  });

  final String branchName;
  final int revenue;
  final double growth;
  final List<double> chartValues;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      height: 178,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF078A67), Color(0xFF10A97D)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26078A67),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PopupMenuButton<String>(
                color: Colors.white,
                tooltip: 'Store and account',
                onSelected: (value) async {
                  if (value == 'profile') {
                    await context.pushNamed(AppRouteName.profile);
                    if (context.mounted) {
                      await context.read<HomeCubit>().loadDashboard();
                    }
                  }
                  if (value == 'logout') await onLogout();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'profile', child: Text('Account')),
                  PopupMenuItem(value: 'logout', child: Text('Sign out')),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Store',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: Color(0xCCFFFFFF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      branchName,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Material(
                color: const Color(0x22FFFFFF),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Notifications',
                  onPressed: () =>
                      context.pushNamed(AppRouteName.notifications),
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const Text(
            'Revenue (7 days)',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: Color(0xCCFFFFFF),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'VND ${_formatCurrency(revenue)}',
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      fontFeatures: _tabularFigures,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '+${growth.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: _blue,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Expanded(
            child: CustomPaint(
              painter: _HeroSparklinePainter(chartValues),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSparklinePainter extends CustomPainter {
  const _HeroSparklinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final points = values.isEmpty
        ? const [2.0, 3.5, 3.0, 5.0, 4.5, 6.5, 6.0]
        : values;
    final minValue = points.reduce(math.min);
    final maxValue = points.reduce(math.max);
    final range = math.max(1.0, maxValue - minValue);
    final path = Path();
    for (var index = 0; index < points.length; index++) {
      final x = points.length == 1
          ? 0.0
          : size.width * index / (points.length - 1);
      final y =
          size.height -
          ((points[index] - minValue) / range * (size.height - 5)) -
          2;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xE6FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroSparklinePainter oldDelegate) =>
      oldDelegate.values != values;
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = (MediaQuery.sizeOf(context).width * 0.04).clamp(
      14.0,
      22.0,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        16,
        horizontalPadding,
        24,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.shopping_bag_outlined,
                value: state.orderCount.toString(),
                label: 'Orders',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                icon: Icons.people_outline_rounded,
                value: state.customerCount.toString(),
                label: 'Customers',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _WeeklyRevenueCard(values: state.weeklyRevenue),
        const SizedBox(height: 12),
        _BestSellingCard(products: state.bestSellingProducts),
        const SizedBox(height: 12),
        _LowStockAlert(
          count: state.lowStockCount,
          onTap: () => context.pushNamed(AppRouteName.lowStockAlerts),
        ),
      ],
    );
  }
}

// ignore: unused_element
class _RevenueCard extends StatelessWidget {
  const _RevenueCard({required this.revenue, required this.growth});

  final int revenue;
  final double growth;

  @override
  Widget build(BuildContext context) {
    return _DashboardCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Revenue (7 days)',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_formatCurrency(revenue)} VND',
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: _textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      fontFeatures: _tabularFigures,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+${growth.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontFamily: _fontFamily,
                color: _green,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: _tabularFigures,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _DashboardCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _blueLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _blue, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFeatures: _tabularFigures,
                    letterSpacing: 0,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyRevenueCard extends StatelessWidget {
  const _WeeklyRevenueCard({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue in the last 7 days',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 132,
            child: CustomPaint(
              painter: _RevenueChartPainter(values),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map(
                  (label) => Text(
                    label,
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: _textSecondary,
                      fontSize: 11,
                      fontFeatures: _tabularFigures,
                      letterSpacing: 0,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _BestSellingCard extends StatelessWidget {
  const _BestSellingCard({required this.products});

  final List<BestSellingProduct> products;

  @override
  Widget build(BuildContext context) {
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Best sellers · last 30 days',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (products.isEmpty)
            const Text(
              'No sales in the last 30 days.',
              style: TextStyle(color: _textSecondary, fontSize: 12),
            ),
          ...products.indexed.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: entry.$1 == 0 ? _blueLight : _background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.$1 + 1}',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: entry.$1 == 0 ? _blue : _textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFeatures: _tabularFigures,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.$2.name,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    '${entry.$2.quantity}',
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: _textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFeatures: _tabularFigures,
                      letterSpacing: 0,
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
}

class _LowStockAlert extends StatelessWidget {
  const _LowStockAlert({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF1F1),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: _red, size: 23),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$count low-stock items',
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _red,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFeatures: _tabularFigures,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _red),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A17233C),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _HomeNavigationBar extends StatelessWidget {
  const _HomeNavigationBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppBottomNavigation(
      selectedIndex: selectedIndex,
      onSelected: onSelected,
    );
  }
}

class _RevenueChartPainter extends CustomPainter {
  const _RevenueChartPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final y = size.height * index / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(maxValue - minValue, 1);
    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = size.width * index / (values.length - 1);
      final normalized = (values[index] - minValue) / range;
      final y = size.height - (normalized * (size.height - 14)) - 7;
      points.add(Offset(x, y));
    }

    final areaPath = Path()
      ..moveTo(points.first.dx, size.height)
      ..lineTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      areaPath.lineTo(point.dx, point.dy);
    }
    areaPath
      ..lineTo(points.last.dx, size.height)
      ..close();
    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x33008F6B), Color(0x00008F6B)],
        ).createShader(Offset.zero & size),
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = _blue
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final pointPaint = Paint()..color = _blue;
    for (final point in points) {
      canvas
        ..drawCircle(point, 3, pointPaint)
        ..drawCircle(point, 1.4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

String _formatCurrency(int value) {
  return NumberFormat.decimalPattern('en_US').format(value);
}
