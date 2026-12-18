import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_service.dart';
import '../../../core/api/api_parsing.dart';

import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({required ApiService apiService, String email = ''})
    : _apiService = apiService,
      super(ForgotPasswordState(email: email));

  final ApiService _apiService;

  void emailChanged(String value) {
    emit(
      state.copyWith(
        email: value,
        status: ForgotPasswordStatus.initial,
        clearError: true,
      ),
    );
  }

  Future<void> submit() async {
    if (state.status == ForgotPasswordStatus.submitting) return;
    if (!state.isEmailValid) {
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'Enter a valid email address.',
        ),
      );
      return;
    }
    emit(
      state.copyWith(status: ForgotPasswordStatus.submitting, clearError: true),
    );
    try {
      await _apiService.forgotPassword(body: {'email': state.email.trim()});
      emit(state.copyWith(status: ForgotPasswordStatus.success));
    } catch (error) {
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }
}
