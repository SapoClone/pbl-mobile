import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';
import '../customer_management_state.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(CustomerItem customer, {ApiService? apiService})
    : _apiService = apiService,
      super(CustomerDetailState(customer: customer));

  final ApiService? _apiService;

  Future<void> load() async {
    if (_apiService == null) return;
    emit(
      state.copyWith(status: CustomerDetailStatus.loading, clearError: true),
    );
    try {
      final responses = await Future.wait([
        _apiService!.getCustomerSummary(state.customer.id),
        _apiService!.getOrders(
          customerId: state.customer.id,
          page: 1,
          limit: 25,
        ),
      ]);
      final summary = apiMap(responses[0]['data'] ?? responses[0]);
      final rawCustomer = apiMap(
        summary['profile'] ?? summary['customer'] ?? summary,
      );
      final purchase = apiMap(summary['purchaseSummary']);
      final loyalty = apiMap(summary['loyalty'] ?? rawCustomer['loyalty']);
      final group = apiMap(
        rawCustomer['group'] ?? rawCustomer['customerGroup'],
      );
      final tierText = apiString(rawCustomer, [
        'membershipTierName',
        'tierName',
      ], apiString(apiMap(rawCustomer['membershipTier']), [
        'name',
        'code',
      ], apiString(loyalty, ['tierName'], apiString(group, ['name'])))).toLowerCase();
      final tier = tierText.contains('vip')
          ? CustomerTier.vip
          : tierText.contains('member')
          ? CustomerTier.member
          : CustomerTier.retail;
      final customer = CustomerItem(
        id: apiString(rawCustomer, ['id'], state.customer.id),
        name: apiString(rawCustomer, ['name', 'fullName'], state.customer.name),
        phone: apiString(rawCustomer, ['phone'], state.customer.phone),
        email: apiString(rawCustomer, ['email'], state.customer.email),
        tier: tier,
        totalSpent: apiNumber(purchase, [
          'totalSpent',
          'lifetimeValue',
          'totalAmount',
        ], state.customer.totalSpent).toInt(),
        orderCount: apiNumber(purchase, [
          'orderCount',
          'totalOrders',
        ], state.customer.orderCount).toInt(),
        points: apiNumber(loyalty, [
          'availablePoints',
          'pointsBalance',
          'postedPointsBalance',
        ], state.customer.points).toInt(),
      );
      final orders = apiItems(responses[1])
          .map(
            (item) => CustomerOrderHistory(
              code: apiString(item, ['code', 'orderCode', 'id']),
              amount: apiNumber(item, [
                'grandTotal',
                'totalAmount',
                'amount',
              ]).toInt(),
              date: apiString(item, ['createdAt', 'orderDate', 'date']),
            ),
          )
          .toList(growable: false);
      emit(
        state.copyWith(
          status: CustomerDetailStatus.success,
          customer: customer,
          orders: orders,
          savedNote: rawCustomer['note']?.toString(),
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CustomerDetailStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  void noteChanged(String value) =>
      emit(state.copyWith(note: value, clearNoteError: true));

  bool saveNote() {
    final note = state.note.trim();
    if (note.isEmpty) {
      emit(state.copyWith(noteError: 'Please enter a note.'));
      return false;
    }
    emit(state.copyWith(note: '', savedNote: note, clearNoteError: true));
    return true;
  }

  Future<bool> saveNoteRemotely() async {
    final note = state.note.trim();
    if (note.isEmpty) {
      emit(state.copyWith(noteError: 'Please enter a note.'));
      return false;
    }
    if (_apiService == null) return saveNote();
    try {
      await _apiService!.updateCustomer(
        state.customer.id,
        body: {'note': note},
      );
      emit(state.copyWith(note: '', savedNote: note, clearNoteError: true));
      return true;
    } catch (error) {
      emit(state.copyWith(noteError: apiError(error)));
      return false;
    }
  }
}
