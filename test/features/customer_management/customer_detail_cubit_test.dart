import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/customer_management/customer_detail/customer_detail_cubit.dart';
import 'package:flutter_template/features/customer_management/customer_management_state.dart';

void main() {
  const customer = CustomerItem(
    id: 'KH001',
    name: 'Nguyễn Văn A',
    phone: '090xxxxxxx',
    email: 'abc@gmail.com',
    tier: CustomerTier.vip,
    totalSpent: 12500000,
    orderCount: 24,
    points: 1250,
  );

  test('does not save a blank note', () {
    final cubit = CustomerDetailCubit(customer);
    addTearDown(cubit.close);

    expect(cubit.saveNote(), isFalse);
    expect(cubit.state.savedNote, isNull);
    expect(cubit.state.noteError, isNotNull);
  });

  test('trims and saves customer note', () {
    final cubit = CustomerDetailCubit(customer);
    addTearDown(cubit.close);

    cubit.noteChanged('  Khách ưu tiên giao buổi tối  ');

    expect(cubit.saveNote(), isTrue);
    expect(cubit.state.savedNote, 'Khách ưu tiên giao buổi tối');
  });
}
