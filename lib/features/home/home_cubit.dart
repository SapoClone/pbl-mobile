import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/utils/hidden_demo_content.dart';
import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required AuthenticationRepository authenticationRepository,
    ApiService? apiService,
  }) : _apiService = apiService,
       _authenticationRepository = authenticationRepository,
      super(const HomeState());

  final ApiService? _apiService;
  final AuthenticationRepository _authenticationRepository;

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: HomeStatus.loading, clearError: true));

    final api = _apiService;
    if (api == null) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: 'Dashboard API is not configured.',
        ),
      );
      return;
    }

    final now = DateTime.now();
    final weekStart = _dateOnly(now.subtract(const Duration(days: 6)));
    final bestSellerStart = _dateOnly(now.subtract(const Duration(days: 29)));
    final previousWeekStart = _dateOnly(now.subtract(const Duration(days: 13)));
    final previousWeekEnd = _dateOnly(now.subtract(const Duration(days: 7)));
    final activeBranchId = _authenticationRepository.activeBranchId;
    try {
      final responses = await Future.wait([
        api.getDailySalesSummary(
          from: weekStart,
          to: _dateOnly(now),
          branchId: activeBranchId,
        ),
        api.getDashboardTopProducts(
          from: bestSellerStart,
          to: _dateOnly(now),
          limit: 5,
          sortBy: 'UNITS',
          branchId: activeBranchId,
        ),
        api.getStockSummary(branchId: activeBranchId),
        api.getCustomerKpis(),
        api.getDailySalesSummary(
          from: previousWeekStart,
          to: previousWeekEnd,
          branchId: activeBranchId,
        ),
      ]);

      final salesSummary = apiMap(responses[0]['data'] ?? responses[0]);
      final trendRows = apiItems(salesSummary);
      final productRows = apiItems(responses[1]);
      final stockSummary = apiMap(responses[2]['data'] ?? responses[2]);
      final customerSummary = apiMap(responses[3]['data'] ?? responses[3]);
      final currentRevenue = apiNumber(
        apiMap(salesSummary['totals']),
        ['revenue'],
      );
      final previousRevenue = apiNumber(
        apiMap(apiMap(responses[4]['data'] ?? responses[4])['totals']),
        ['revenue'],
      );
      final orderCount = apiNumber(
        apiMap(salesSummary['totals']),
        ['orderCount'],
      ).toInt();
      final weeklyRevenue = trendRows
          .map(
            (row) => apiNumber(row, [
              'revenue',
              'netSalesRevenue',
              'gmv',
            ]).toDouble(),
          )
          .toList(growable: false);
      final hasSalesData = currentRevenue > 0 ||
          orderCount > 0 ||
          weeklyRevenue.any((revenue) => revenue > 0);
      final displayedWeeklyRevenue = hasSalesData
          ? weeklyRevenue
          : homeDemoWeeklyRevenue;
      final displayedRevenue = hasSalesData
          ? currentRevenue
          : homeDemoWeeklyRevenue.fold<double>(0, (sum, value) => sum + value);
      final displayedOrderCount = hasSalesData
          ? orderCount
          : homeDemoOrderCount;
      final displayedGrowth = hasSalesData
          ? (previousRevenue <= 0
                ? 0.0
                : ((currentRevenue - previousRevenue) / previousRevenue) * 100)
          : ((displayedRevenue - homeDemoPreviousWeekRevenue) /
                homeDemoPreviousWeekRevenue) *
                100;
      var lowStockCount =
          apiNumber(stockSummary, ['belowMinCount']).toInt() +
          apiNumber(stockSummary, ['outOfStockCount']).toInt();
      try {
        final firstStockPage = await api.getStockLevels(
          page: 1,
          limit: 100,
          level: 'below_min',
          branchId: activeBranchId,
        );
        final lowStockRows = <Map<String, dynamic>>[
          ...apiItems(firstStockPage),
        ];
        final pagination = apiMap(firstStockPage['pagination']);
        final totalPages = apiNumber(pagination, ['totalPages'], 1).toInt();
        for (var page = 2; page <= totalPages; page++) {
          lowStockRows.addAll(
            apiItems(
              await api.getStockLevels(
                page: page,
                limit: 100,
                level: 'below_min',
                branchId: activeBranchId,
              ),
            ),
          );
        }
        lowStockCount = lowStockRows.length;
      } catch (_) {
        // Keep dashboard metrics visible if the live alert query is unavailable.
      }

      emit(
        state.copyWith(
          status: HomeStatus.success,
          branchName: _authenticationRepository.activeBranchName,
          periodRevenue: displayedRevenue.toInt(),
          revenueGrowth: displayedGrowth,
          orderCount: displayedOrderCount,
          customerCount: apiNumber(customerSummary, ['total']).toInt(),
          weeklyRevenue: displayedWeeklyRevenue,
          bestSellingProducts: productRows
              .where(
                (row) => !isHiddenDemoContentName(
                  apiString(row, ['productName', 'name', 'skuCode']),
                ),
              )
              .map(
                (row) => BestSellingProduct(
                  name: apiString(row, ['productName', 'name', 'skuCode']),
                  quantity: apiNumber(row, ['unitsSold', 'quantity']).toInt(),
                ),
              )
              .toList(growable: false),
          lowStockCount: lowStockCount,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  void navigationChanged(int index) {
    emit(state.copyWith(selectedNavigationIndex: index));
  }

  Future<void> logout() async {
    await _authenticationRepository.logout();
  }
}
