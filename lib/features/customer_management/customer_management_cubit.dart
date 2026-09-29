import 'package:flutter_bloc/flutter_bloc.dart';

import 'customer_management_state.dart';

class CustomerManagementCubit extends Cubit<CustomerManagementState> {
  CustomerManagementCubit() : super(const CustomerManagementState());

  Future<void> loadCustomers() async {
    emit(
      state.copyWith(
        status: CustomerManagementStatus.loading,
        clearError: true,
      ),
    );

    // TODO: Replace mock data with CustomerRepository.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    emit(
      state.copyWith(
        status: CustomerManagementStatus.success,
        customers: const [
          CustomerItem(
            id: 'KH001',
            name: 'Nguyễn Văn A',
            phone: '090xxxxxxx',
            email: 'abc@gmail.com',
            tier: CustomerTier.vip,
            totalSpent: 12500000,
            orderCount: 24,
            points: 1250,
          ),
          CustomerItem(
            id: 'KH002',
            name: 'Trần Thị B',
            phone: '098xxxxxxx',
            email: 'tranb@gmail.com',
            tier: CustomerTier.member,
            totalSpent: 4800000,
            orderCount: 11,
            points: 480,
          ),
          CustomerItem(
            id: 'KH003',
            name: 'Lê Văn C',
            phone: '097xxxxxxx',
            email: 'levanc@gmail.com',
            tier: CustomerTier.retail,
            totalSpent: 950000,
            orderCount: 3,
            points: 95,
          ),
          CustomerItem(
            id: 'KH004',
            name: 'Phạm Thị D',
            phone: '096xxxxxxx',
            email: 'phamthid@gmail.com',
            tier: CustomerTier.vip,
            totalSpent: 9800000,
            orderCount: 18,
            points: 980,
          ),
          CustomerItem(
            id: 'KH005',
            name: 'Hoàng Minh E',
            phone: '093xxxxxxx',
            email: 'minhe@gmail.com',
            tier: CustomerTier.member,
            totalSpent: 3200000,
            orderCount: 8,
            points: 320,
          ),
        ],
      ),
    );
  }

  void searchChanged(String value) => emit(state.copyWith(searchQuery: value));

  void filterChanged(CustomerFilter value) =>
      emit(state.copyWith(selectedFilter: value));
}
