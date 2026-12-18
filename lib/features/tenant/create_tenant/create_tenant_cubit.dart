import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/body/tenant/create_tenant_body.dart';
import '../../../core/data/base/result.dart';
import '../../authentication/data/repository/authentication_repository.dart';
import 'create_tenant_state.dart';

class CreateTenantCubit extends Cubit<CreateTenantState> {
  CreateTenantCubit({
    required AuthenticationRepository authenticationRepository,
  }) : _authenticationRepository = authenticationRepository,
       super(const CreateTenantState());

  final AuthenticationRepository _authenticationRepository;

  void nameChanged(String value) => _update(name: value);
  void subdomainChanged(String value) =>
      _update(subdomain: value.toLowerCase());
  void phoneChanged(String value) => _update(phone: value);
  void emailChanged(String value) => _update(email: value);
  void addressChanged(String value) => _update(address: value);

  void _update({
    String? name,
    String? subdomain,
    String? phone,
    String? email,
    String? address,
  }) {
    emit(
      state.copyWith(
        name: name,
        subdomain: subdomain,
        phone: phone,
        email: email,
        address: address,
        status: CreateTenantStatus.initial,
        clearError: true,
      ),
    );
  }

  Future<void> submit() async {
    if (!state.isFormValid || state.status == CreateTenantStatus.submitting) {
      emit(
        state.copyWith(
          status: CreateTenantStatus.failure,
          errorMessage: _validationMessage(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: CreateTenantStatus.submitting, clearError: true),
    );
    final result = await _authenticationRepository.createTenant(
      body: CreateTenantBody(
        name: state.name.trim(),
        subdomain: state.subdomain.trim().toLowerCase(),
        phone: state.phone.trim(),
        email: state.email.trim().toLowerCase(),
        address: state.address.trim(),
      ),
    );

    switch (result) {
      case Success():
        emit(state.copyWith(status: CreateTenantStatus.success));
      case Failed(:final errorMessage):
        emit(
          state.copyWith(
            status: CreateTenantStatus.failure,
            errorMessage: errorMessage ?? 'Unable to create store.',
          ),
        );
    }
  }

  String _validationMessage() {
    if (!state.isNameValid) return 'Enter a store name (max 150 characters).';
    if (!state.isSubdomainValid) {
      return 'Subdomain must be 3–30 lowercase letters, numbers, or hyphens.';
    }
    if (!state.isPhoneValid) return 'Enter a valid phone number.';
    if (!state.isEmailValid) return 'Enter a valid store email.';
    if (state.address.trim().length > 255) {
      return 'Address must not exceed 255 characters.';
    }
    return 'The store details are invalid.';
  }
}
