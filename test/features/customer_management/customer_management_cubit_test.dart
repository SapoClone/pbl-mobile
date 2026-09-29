import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/customer_management/customer_management_cubit.dart';
import 'package:flutter_template/features/customer_management/customer_management_state.dart';

void main() {
  test('searches and filters customers', () async {
    final cubit = CustomerManagementCubit();
    addTearDown(cubit.close);

    await cubit.loadCustomers();
    cubit
      ..filterChanged(CustomerFilter.vip)
      ..searchChanged('Nguyễn');

    expect(cubit.state.visibleCustomers, hasLength(1));
    expect(cubit.state.visibleCustomers.single.id, 'KH001');
  });
}
