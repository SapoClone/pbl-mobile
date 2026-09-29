import 'package:flutter_bloc/flutter_bloc.dart';

import '../customer_management_state.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(CustomerItem customer)
    : super(CustomerDetailState(customer: customer));

  void noteChanged(String value) =>
      emit(state.copyWith(note: value, clearNoteError: true));

  bool saveNote() {
    final note = state.note.trim();
    if (note.isEmpty) {
      emit(state.copyWith(noteError: 'Vui lòng nhập nội dung ghi chú.'));
      return false;
    }
    emit(state.copyWith(note: '', savedNote: note, clearNoteError: true));
    return true;
  }
}
