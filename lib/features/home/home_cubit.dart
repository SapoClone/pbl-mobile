import 'package:flutter_bloc/flutter_bloc.dart';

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

  final AuthenticationRepository _authenticationRepository;
  final ApiService? _apiService;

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
    final today = _dateOnly(now);
    final weekStart = _dateOnly(now.subtract(const Duration(days: 6)));
    final bestSellerStart = _dateOnly(now.subtract(const Duration(days: 29)));
    final activeBranchId = _authenticationRepository.activeBranchId;

    try {
      final responses = await Future.wait([
        api.getDashboardOverview(
          from: today,
          to: today,
          branchId: activeBranchId,
        ),
        api.getDashboardRevenueTrend(
          from: weekStart,
          to: today,
          granularity: 'DAY',
          branchId: activeBranchId,
        ),
        api.getDashboardTopProducts(
          from: bestSellerStart,
          to: today,
          limit: 5,
          sortBy: 'UNITS',
          branchId: activeBranchId,
        ),
        api.getCustomerKpis(),
      ]);

      final overview = apiMap(responses[0]['data'] ?? responses[0]);
      final metrics = apiMap(overview['metrics']);
      final inventory = apiMap(overview['inventory']);
      final revenue = apiMap(metrics['netSalesRevenue']);
      final orders = apiMap(metrics['orderCount']);
      final trendRows = apiItems(responses[1]);
      final productRows = apiItems(responses[2]);
      final customerSummary = apiMap(responses[3]['data'] ?? responses[3]);
      var lowStockCount = apiNumber(inventory, [
        'lowStockSkuCount',
        'lowStockCount',
      ]).toInt();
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
          branchName: normalizeApiText(
            _authenticationRepository.activeBranchName.isEmpty
                ? 'All branches'
                : _authenticationRepository.activeBranchName,
          ),
          todayRevenue: apiNumber(revenue, ['current']).toInt(),
          revenueGrowth: apiNumber(revenue, ['growthPct']).toDouble(),
          orderCount: apiNumber(orders, ['current']).toInt(),
          customerCount: apiNumber(customerSummary, ['total']).toInt(),
          weeklyRevenue: trendRows
              .map(
                (row) => apiNumber(row, [
                  'netSalesRevenue',
                  'revenue',
                  'gmv',
                ]).toDouble(),
              )
              .toList(growable: false),
          bestSellingProducts: productRows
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
