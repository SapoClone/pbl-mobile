import 'package:equatable/equatable.dart';

import '../customer_management_state.dart';

class CustomerOrderHistory extends Equatable {
  const CustomerOrderHistory({
    required this.code,
    required this.amount,
    required this.date,
  });

  final String code;
  final int amount;
  final String date;

  @override
  List<Object> get props => [code, amount, date];
}

class CustomerDetailState extends Equatable {
  const CustomerDetailState({
    required this.customer,
    this.orders = const [
      CustomerOrderHistory(code: '#HD001', amount: 500000, date: '12/05/2025'),
      CustomerOrderHistory(code: '#HD016', amount: 850000, date: '28/04/2025'),
    ],
    this.note = '',
    this.savedNote,
    this.noteError,
  });

  final CustomerItem customer;
  final List<CustomerOrderHistory> orders;
  final String note;
  final String? savedNote;
  final String? noteError;

  CustomerDetailState copyWith({
    String? note,
    String? savedNote,
    String? noteError,
    bool clearNoteError = false,
  }) {
    return CustomerDetailState(
      customer: customer,
      orders: orders,
      note: note ?? this.note,
      savedNote: savedNote ?? this.savedNote,
      noteError: clearNoteError ? null : noteError ?? this.noteError,
    );
  }

  @override
  List<Object?> get props => [customer, orders, note, savedNote, noteError];
}
