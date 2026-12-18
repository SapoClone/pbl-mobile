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
        final rawCustomers = <Map<String, dynamic>>[];
        var page = 1;
        var totalPages = 1;
        do {
          final response = await _apiService.getCustomers(
            page: page,
            limit: 100,
          );
          rawCustomers.addAll(apiItems(response));
          final pagination = apiMap(response['pagination']);
          totalPages = apiNumber(pagination, ['totalPages'], page).toInt();
          page++;
        } while (page <= totalPages);

        final customers = rawCustomers
            .map((raw) {
              final group = apiMap(raw['group'] ?? raw['customerGroup']);
              final tierText = apiString(raw, [
                'membershipTier',
                'tier',
                'groupName',
              ], apiString(group, ['code', 'name'])).toLowerCase();
              final tier = tierText.contains('vip')
                  ? CustomerTier.vip
                  : tierText.contains('member')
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
                points: apiNumber(raw, ['points', 'loyaltyPoints']).toInt(),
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

  void searchChanged(String value) => emit(state.copyWith(searchQuery: value));

  void filterChanged(CustomerFilter value) =>
      emit(state.copyWith(selectedFilter: value));
}
