import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'customer_management_state.dart';

const _demoCustomers = [
  CustomerItem(
    id: 'CUS001',
    name: 'Alex Morgan',
    phone: '+1 202 555 0101',
    email: 'alex.morgan@example.com',
    tier: CustomerTier.vip,
    totalSpent: 12500000,
    orderCount: 24,
    points: 1250,
  ),
  CustomerItem(
    id: 'CUS002',
    name: 'Emma Wilson',
    phone: '+1 202 555 0102',
    email: 'emma.wilson@example.com',
    tier: CustomerTier.member,
    totalSpent: 4800000,
    orderCount: 11,
    points: 480,
  ),
  CustomerItem(
    id: 'CUS003',
    name: 'Noah Brown',
    phone: '+1 202 555 0103',
    email: 'noah.brown@example.com',
    tier: CustomerTier.retail,
    totalSpent: 950000,
    orderCount: 3,
    points: 95,
  ),
  CustomerItem(
    id: 'CUS004',
    name: 'Olivia Davis',
    phone: '+1 202 555 0104',
    email: 'olivia.davis@example.com',
    tier: CustomerTier.vip,
    totalSpent: 9800000,
    orderCount: 18,
    points: 980,
  ),
  CustomerItem(
    id: 'CUS005',
    name: 'Liam Taylor',
    phone: '+1 202 555 0105',
    email: 'liam.taylor@example.com',
    tier: CustomerTier.member,
    totalSpent: 3200000,
    orderCount: 8,
    points: 320,
  ),
];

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
      emit(
        state.copyWith(
          status: CustomerManagementStatus.success,
          customers: _demoCustomers,
          clearError: true,
        ),
      );
      try {
        final response = await _apiService.getCustomers();
        final customers = apiItems(response)
            .map((raw) {
              final tierText = apiString(raw, [
                'membershipTier',
                'tier',
                'groupName',
              ]).toLowerCase();
              final tier = tierText.contains('vip')
                  ? CustomerTier.vip
                  : tierText.contains('member')
                  ? CustomerTier.member
                  : CustomerTier.retail;
              return CustomerItem(
                id: apiString(raw, ['id', 'code']),
                name: apiString(raw, ['fullName', 'name']),
                phone: apiString(raw, ['phone']),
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
        final mergedCustomers = customers.length >= _demoCustomers.length
            ? customers
            : [
                ...customers,
                ..._demoCustomers.where(
                  (demo) =>
                      customers.every((customer) => customer.id != demo.id),
                ),
              ];
        emit(
          state.copyWith(
            status: CustomerManagementStatus.success,
            customers: mergedCustomers,
          ),
        );
      } catch (_) {
        emit(
          state.copyWith(
            status: CustomerManagementStatus.success,
            customers: _demoCustomers,
            clearError: true,
          ),
        );
      }
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));
    emit(
      state.copyWith(
        status: CustomerManagementStatus.success,
        customers: _demoCustomers,
      ),
    );
  }

  void searchChanged(String value) => emit(state.copyWith(searchQuery: value));

  void filterChanged(CustomerFilter value) =>
      emit(state.copyWith(selectedFilter: value));
}
