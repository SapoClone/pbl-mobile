import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'home_state.dart';

const _demoWeeklyRevenue = [8.2, 9.1, 11.8, 9.7, 12.4, 10.8, 14.6];
const _demoBestSellingProducts = [
  BestSellingProduct(name: 'Essential T-Shirt', quantity: 120),
  BestSellingProduct(name: 'Classic Jeans', quantity: 87),
  BestSellingProduct(name: 'Summer Dress', quantity: 56),
];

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

    if (_apiService != null) {
      _emitDemoDashboard();
      try {
        final responses = await Future.wait([
          _apiService.getDashboardOverview(),
          _apiService.getDashboardRevenueTrend(),
          _apiService.getDashboardTopProducts(limit: 5),
        ]);
        final overview = {
          ...responses[0],
          ...apiMap(responses[0]['kpis']),
          ...apiMap(responses[0]['data']),
        };
        final trendRows = apiItems(responses[1]);
        final productRows = apiItems(responses[2]);
        final apiRevenue = apiNumber(overview, [
          'revenue',
          'netRevenue',
          'totalRevenue',
        ]).toInt();
        final apiOrderCount = apiNumber(overview, [
          'orderCount',
          'totalOrders',
        ]).toInt();
        final apiCustomerCount = apiNumber(overview, [
          'customerCount',
          'totalCustomers',
        ]).toInt();
        final trend = trendRows
            .map(
              (row) =>
                  apiNumber(row, ['revenue', 'netRevenue', 'value']).toDouble(),
            )
            .toList(growable: false);
        final products = productRows
            .map(
              (row) => BestSellingProduct(
                name: apiString(row, ['name', 'productName', 'skuName']),
                quantity: apiNumber(row, ['unitsSold', 'quantity']).toInt(),
              ),
            )
            .toList(growable: false);
        final hasDashboardData =
            apiRevenue > 0 ||
            apiOrderCount > 0 ||
            apiCustomerCount > 0 ||
            trend.any((value) => value > 0);
        if (!hasDashboardData) {
          _emitDemoDashboard();
          return;
        }
        emit(
          state.copyWith(
            status: HomeStatus.success,
            branchName: normalizeApiText(
              _authenticationRepository.activeBranch,
            ),
            todayRevenue: apiRevenue > 0 ? apiRevenue : 18500000,
            revenueGrowth: apiNumber(overview, [
              'revenueGrowth',
              'revenueChangePct',
            ]).toDouble(),
            orderCount: apiOrderCount > 0 ? apiOrderCount : 42,
            customerCount: apiCustomerCount > 0 ? apiCustomerCount : 12,
            weeklyRevenue: trend.any((value) => value > 0)
                ? trend
                : _demoWeeklyRevenue,
            bestSellingProducts: products.isEmpty
                ? _demoBestSellingProducts
                : products,
            lowStockCount: apiNumber(overview, [
              'lowStockCount',
              'belowMinCount',
            ]).toInt(),
          ),
        );
      } catch (_) {
        _emitDemoDashboard();
      }
      return;
    }

    // TODO: Replace fake data with data from DashboardRepository.
    await Future<void>.delayed(const Duration(milliseconds: 450));

    _emitDemoDashboard();
  }

  void _emitDemoDashboard() {
    emit(
      state.copyWith(
        status: HomeStatus.success,
        branchName: normalizeApiText(
          _authenticationRepository.activeBranch.isEmpty
              ? 'Main branch'
              : _authenticationRepository.activeBranch,
        ),
        todayRevenue: 18500000,
        revenueGrowth: 12.5,
        orderCount: 42,
        customerCount: 12,
        weeklyRevenue: _demoWeeklyRevenue,
        bestSellingProducts: _demoBestSellingProducts,
        lowStockCount: 8,
      ),
    );
  }

  void navigationChanged(int index) {
    emit(state.copyWith(selectedNavigationIndex: index));
  }

  Future<void> logout() async {
    await _authenticationRepository.logout();
  }
}
