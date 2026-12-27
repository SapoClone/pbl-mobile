import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/storage_repository.dart';
import '../../../core/api/body/authentication/sign_in/sign_in_body.dart';
import '../../../core/data/base/result.dart';
import '../data/repository/authentication_repository.dart';
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit({
    required AuthenticationRepository authenticationRepository,
    required StorageRepository storageRepository,
  }) : _authenticationRepository = authenticationRepository,
       _storageRepository = storageRepository,
       super(const SignInState());

  final AuthenticationRepository _authenticationRepository;
  final StorageRepository _storageRepository;
  bool _rememberMeTouched = false;

  Future<void> loadRememberedCredentials() async {
    final email = await _storageRepository.rememberedEmail;
    final password = await _storageRepository.rememberedPassword;
    if ((email != null || password != null) &&
        state.email.isEmpty &&
        state.password.isEmpty &&
        !_rememberMeTouched &&
        !isClosed) {
      emit(
        state.copyWith(
          email: email ?? '',
          password: password ?? '',
          rememberMe: true,
        ),
      );
    }
  }

  void emailChanged(String value) {
    emit(
      state.copyWith(
        email: value,
        status: SignInStatus.initial,
        clearError: true,
      ),
    );
  }

  void passwordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        status: SignInStatus.initial,
        clearError: true,
      ),
    );
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void rememberMeChanged(bool value) {
    _rememberMeTouched = true;
    emit(state.copyWith(rememberMe: value));
    if (!value) unawaited(_clearRememberedSession());
  }

  Future<void> _clearRememberedSession() async {
    try {
      await _storageRepository.clearRememberedCredentials();
    } catch (_) {
      // Keep the sign-in form responsive if local preferences are unavailable.
    }
  }

  Future<void> submit() async {
    if (!state.isFormValid || state.status == SignInStatus.submitting) {
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: 'Enter a valid email and a password of 6+ characters.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SignInStatus.submitting, clearError: true));

    final result = await _authenticationRepository.signIn(
      body: SignInBody(email: state.email.trim(), password: state.password),
    );

    switch (result) {
      case Success(:final value):
        try {
          if (state.rememberMe) {
            await _storageRepository.storeRememberedEmail(state.email.trim());
            await _storageRepository.storeRememberedPassword(state.password);
          } else {
            await _storageRepository.clearRememberedCredentials();
          }
        } catch (_) {
          // A preferences write must not turn a successful API login into a failure.
        }
        emit(
          state.copyWith(
            status: SignInStatus.success,
            needsTenantSetup: value.tenantId == null && value.tenants.isEmpty,
          ),
        );
      case Failed(:final exception):
        emit(
          state.copyWith(
            status: SignInStatus.failure,
            errorMessage:
                exception.actualException is UnsupportedMobileRoleException
                ? UnsupportedMobileRoleException.message
                : 'Incorrect email or password.',
          ),
        );
    }
  }
}
