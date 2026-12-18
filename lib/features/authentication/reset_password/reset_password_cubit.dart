import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';

import 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit({required this.token, required ApiService apiService})
    : _apiService = apiService,
      super(ResetPasswordState(token: token));

  final String token;
  final ApiService _apiService;

  void tokenChanged(String value) => emit(
    state.copyWith(
      token: value.trim(),
      status: ResetPasswordStatus.initial,
      clearError: true,
    ),
  );

  void passwordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        status: ResetPasswordStatus.initial,
        clearError: true,
      ),
    );
  }

  void confirmPasswordChanged(String value) {
    emit(
      state.copyWith(
        confirmPassword: value,
        status: ResetPasswordStatus.initial,
        clearError: true,
      ),
    );
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void toggleConfirmPasswordVisibility() {
    emit(state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword));
  }

  Future<void> submit() async {
    if (state.status == ResetPasswordStatus.submitting) return;

    final errorMessage = _validationMessage();
    if (errorMessage != null) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: errorMessage,
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ResetPasswordStatus.submitting, clearError: true),
    );

    if (state.token.isEmpty) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage:
              'The reset link is missing or invalid. Open the link from your email.',
        ),
      );
      return;
    }
    try {
      await _apiService.resetPassword(
        body: {'token': state.token, 'password': state.password},
      );
      emit(state.copyWith(status: ResetPasswordStatus.success));
    } catch (error) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: apiError(error),
        ),
      );
    }
  }

  String? _validationMessage() {
    if (state.password.length < 6) {
      return 'Password must contain at least 6 characters.';
    }
    if (state.password != state.confirmPassword) {
      return 'Password confirmation does not match.';
    }
    return null;
  }
}
