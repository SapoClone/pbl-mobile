import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/data/base/result.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required AuthenticationRepository authenticationRepository})
    : _authenticationRepository = authenticationRepository,
      super(
        ProfileState(
          name: authenticationRepository.currentAccount?.name ?? '',
          role:
              authenticationRepository.currentAccount?.roleLabel ??
              'Store owner',
          branch: authenticationRepository.activeBranch,
          storeName: authenticationRepository.storeName,
          branches: authenticationRepository.branches
              .map((item) => item.name)
              .toList(growable: false),
        ),
      );

  final AuthenticationRepository _authenticationRepository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _authenticationRepository.loadProfile();
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            isLoading: false,
            name: _authenticationRepository.currentAccount?.name ?? '',
            role:
                _authenticationRepository.currentAccount?.roleLabel ??
                'Store owner',
            storeName: _authenticationRepository.storeName,
            branch: _authenticationRepository.activeBranch,
            branches: _authenticationRepository.branches
                .map((item) => item.name)
                .toList(growable: false),
          ),
        );
      case Failed(:final errorMessage):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: errorMessage ?? 'Unable to load account information.',
          ),
        );
    }
  }

  void notificationsChanged(bool value) =>
      emit(state.copyWith(notificationsEnabled: value));
  bool get canManageMultipleBranches =>
      _authenticationRepository.canManageMultipleBranches;

  void branchChanged(String value) {
    if (!canManageMultipleBranches) return;
    emit(state.copyWith(branch: value));
  }

  void confirmBranch() {
    if (!canManageMultipleBranches) return;
    final value = state.branch;
    _authenticationRepository.changeActiveBranch(value);
    emit(state.copyWith(branch: _authenticationRepository.activeBranch));
  }

  void currentPasswordChanged(String value) => emit(
    state.copyWith(
      currentPassword: value,
      clearPasswordError: true,
      passwordChanged: false,
    ),
  );
  void newPasswordChanged(String value) => emit(
    state.copyWith(
      newPassword: value,
      clearPasswordError: true,
      passwordChanged: false,
    ),
  );
  void confirmPasswordChanged(String value) => emit(
    state.copyWith(
      confirmPassword: value,
      clearPasswordError: true,
      passwordChanged: false,
    ),
  );

  bool changePassword() {
    if (state.currentPassword.isEmpty ||
        state.newPassword.isEmpty ||
        state.confirmPassword.isEmpty) {
      emit(state.copyWith(passwordError: 'Please complete all fields.'));
      return false;
    }
    if (state.currentPassword != '123456') {
      emit(state.copyWith(passwordError: 'The current password is incorrect.'));
      return false;
    }
    if (state.newPassword.length < 6) {
      emit(
        state.copyWith(
          passwordError: 'The new password must be at least 6 characters.',
        ),
      );
      return false;
    }
    if (state.newPassword != state.confirmPassword) {
      emit(state.copyWith(passwordError: 'The passwords do not match.'));
      return false;
    }
    emit(
      state.copyWith(
        currentPassword: '',
        newPassword: '',
        confirmPassword: '',
        clearPasswordError: true,
        passwordChanged: true,
      ),
    );
    return true;
  }

  Future<void> logout() async => _authenticationRepository.logout();
}
