import 'package:equatable/equatable.dart';

enum CreateTenantStatus { initial, submitting, success, failure }

class CreateTenantState extends Equatable {
  const CreateTenantState({
    this.name = '',
    this.subdomain = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.status = CreateTenantStatus.initial,
    this.errorMessage,
  });

  static const reservedSubdomains = {
    'www',
    'api',
    'admin',
    'app',
    'static',
    'platform',
    'catalog',
    'commerce',
    'finance',
    'insight',
    'integration',
  };

  final String name;
  final String subdomain;
  final String phone;
  final String email;
  final String address;
  final CreateTenantStatus status;
  final String? errorMessage;

  bool get isNameValid {
    final value = name.trim();
    return value.isNotEmpty && value.length <= 150;
  }

  bool get isSubdomainValid {
    final value = subdomain.trim().toLowerCase();
    return RegExp(r'^[a-z0-9](?:[a-z0-9-]{1,28}[a-z0-9])$').hasMatch(value) &&
        !reservedSubdomains.contains(value);
  }

  bool get isPhoneValid {
    final value = phone.trim();
    return value.isEmpty || RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value);
  }

  bool get isEmailValid {
    final value = email.trim();
    return value.isEmpty ||
        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
  }

  bool get isFormValid =>
      isNameValid &&
      isSubdomainValid &&
      isPhoneValid &&
      isEmailValid &&
      address.trim().length <= 255;

  CreateTenantState copyWith({
    String? name,
    String? subdomain,
    String? phone,
    String? email,
    String? address,
    CreateTenantStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreateTenantState(
      name: name ?? this.name,
      subdomain: subdomain ?? this.subdomain,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    name,
    subdomain,
    phone,
    email,
    address,
    status,
    errorMessage,
  ];
}
