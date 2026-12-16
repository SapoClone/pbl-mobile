import 'package:equatable/equatable.dart';

import '../customer_management_state.dart';

enum CustomerDetailStatus { initial, loading, success, failure }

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
    this.orders = const [],
    this.status = CustomerDetailStatus.initial,
    this.errorMessage,
    this.note = '',
    this.savedNote,
    this.noteError,
  });

  final CustomerItem customer;
  final List<CustomerOrderHistory> orders;
  final CustomerDetailStatus status;
  final String? errorMessage;
  final String note;
  final String? savedNote;
  final String? noteError;

  CustomerDetailState copyWith({
    CustomerItem? customer,
    List<CustomerOrderHistory>? orders,
    CustomerDetailStatus? status,
    String? errorMessage,
    String? note,
    String? savedNote,
    String? noteError,
    bool clearNoteError = false,
    bool clearError = false,
  }) {
    return CustomerDetailState(
      customer: customer ?? this.customer,
      orders: orders ?? this.orders,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      note: note ?? this.note,
      savedNote: savedNote ?? this.savedNote,
      noteError: clearNoteError ? null : noteError ?? this.noteError,
    );
  }

  @override
  List<Object?> get props => [
    customer,
    orders,
    status,
    errorMessage,
    note,
    savedNote,
    noteError,
  ];
}
