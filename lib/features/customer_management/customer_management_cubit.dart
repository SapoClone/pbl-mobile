import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'customer_management_state.dart';

class CustomerManagementCubit extends Cubit<CustomerManagementState> {
  CustomerManagementCubit({ApiService? apiService})
    : _apiService = apiService,
      super(const CustomerManagementState());

  final ApiService? _apiService;

  Future<void> loadCustomers() async {
    emit(
      state.copyWith(
        status: CustomerManagementStatus.loading,
        clearError: true,
      ),
    );

    if (_apiService != null) {
      try {
        var membershipTiers = <Map<String, dynamic>>[];
        try {
          membershipTiers = apiItems({
            'data': await _apiService.getMembershipTiers(),
          })
              .where(
                (tier) =>
                    apiString(tier, ['status'], 'ACTIVE').toUpperCase() ==
                    'ACTIVE',
              )
              .toList()
            ..sort(
              (left, right) => apiNumber(
                left,
                ['minPoints'],
              ).compareTo(apiNumber(right, ['minPoints'])),
            );
        } catch (_) {
          // Customer profiles can still be shown if CRM tier settings are unavailable.
        }
        final rawCustomers = <Map<String, dynamic>>[];
        const pageSize = 100;
        var page = 1;
        var response = await _apiService.getCustomers(
          page: page,
          limit: pageSize,
        );
        while (true) {
          final pageRows = apiItems(response);
          rawCustomers.addAll(pageRows);
          final pagination = _pagination(response);
          final totalPages = apiNumber(pagination, ['totalPages']).toInt();
          final nextPage = apiNumber(pagination, ['nextPage']).toInt();
          final totalRecords = apiNumber(pagination, [
            'totalRecords',
            'total',
          ]).toInt();
          final hasMore = totalPages > page
              ? true
              : nextPage > page
              ? true
              : totalRecords > rawCustomers.length
              ? true
              : totalPages == 0 &&
                    totalRecords == 0 &&
                    pageRows.length == pageSize;
          if (!hasMore || pageRows.isEmpty) break;
          page = nextPage > page ? nextPage : page + 1;
          response = await _apiService.getCustomers(
            page: page,
            limit: pageSize,
          );
        }

        final customers = rawCustomers
            .map((raw) {
              final membershipTier = apiMap(
                raw['membershipTier'] ?? raw['tier'],
              );
              final tierId = apiString(raw, ['membershipTierId']);
              final points = apiNumber(
                apiMap(raw['loyalty']),
                ['availablePoints'],
                apiNumber(raw, ['pointsBalance', 'loyaltyPoints', 'points']),
              ).toInt();
              final explicitTier = membershipTiers.where(
                (tier) => apiString(tier, ['id']) == tierId,
              );
              final earnedTier = membershipTiers
                  .where((tier) => points >= apiNumber(tier, ['minPoints']))
                  .toList(growable: false);
              final resolvedTier = explicitTier.isNotEmpty
                  ? explicitTier.first
                  : earnedTier.isNotEmpty
                  ? earnedTier.last
                  : membershipTiers.isEmpty
                  ? null
                  : membershipTiers.first;
              final tierName = apiString(
                resolvedTier ?? membershipTier,
                ['name', 'code'],
                apiString(raw, ['membershipTierName', 'tierName']),
              ).toLowerCase();
              final isTopTier =
                  resolvedTier != null &&
                  membershipTiers.length > 1 &&
                  apiString(resolvedTier, ['id']) ==
                      apiString(membershipTiers.last, ['id']);
              final tier = tierName.contains('vip') || isTopTier
                  ? CustomerTier.vip
                  : points > 0 || tierName.contains('member')
                  ? CustomerTier.member
                  : CustomerTier.retail;
              return CustomerItem(
                id: apiString(raw, ['id', 'code']),
                name: apiString(raw, ['fullName', 'name'], 'Unknown customer'),
                phone: apiString(raw, ['phone', 'phoneMasked']),
                email: apiString(raw, ['email']),
                tier: tier,
                totalSpent: apiNumber(raw, [
                  'totalSpent',
                  'lifetimeValue',
                ]).toInt(),
                orderCount: apiNumber(raw, [
                  'orderCount',
                  'totalOrders',
                ]).toInt(),
                points: points,
              );
            })
            .toList(growable: false);
        emit(
          state.copyWith(
            status: CustomerManagementStatus.success,
            customers: customers,
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            status: CustomerManagementStatus.failure,
            errorMessage: apiError(error),
          ),
        );
      }
      return;
    }

    emit(
      state.copyWith(
        status: CustomerManagementStatus.failure,
        errorMessage: 'Customer API is not configured.',
      ),
    );
  }

  Map<String, dynamic> _pagination(Map<String, dynamic> response) {
    final pagination = apiMap(response['pagination']);
    if (pagination.isNotEmpty) return pagination;
    final data = apiMap(response['data']);
    return apiMap(data['pagination']);
  }

  void searchChanged(String value) => emit(state.copyWith(searchQuery: value));

  void filterChanged(CustomerFilter value) =>
      emit(state.copyWith(selectedFilter: value));
}
