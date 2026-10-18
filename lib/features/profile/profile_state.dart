import 'package:equatable/equatable.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.name = 'Nguyễn Văn A',
    this.role = 'Chủ cửa hàng',
    this.storeName = 'ABC Store',
    this.branch = 'Hải Châu',
    this.notificationsEnabled = true,
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.passwordError,
    this.passwordChanged = false,
    this.branches = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final String name;
  final String role;
  final String storeName;
  final String branch;
  final bool notificationsEnabled;
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;
  final String? passwordError;
  final bool passwordChanged;
  final List<String> branches;
  final bool isLoading;
  final String? errorMessage;

  ProfileState copyWith({
    String? name,
    String? role,
    String? storeName,
    String? branch,
    bool? notificationsEnabled,
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    String? passwordError,
    bool clearPasswordError = false,
    bool? passwordChanged,
    List<String>? branches,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => ProfileState(
    name: name ?? this.name,
    role: role ?? this.role,
    storeName: storeName ?? this.storeName,
    branch: branch ?? this.branch,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    currentPassword: currentPassword ?? this.currentPassword,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    passwordError: clearPasswordError
        ? null
        : passwordError ?? this.passwordError,
    passwordChanged: passwordChanged ?? this.passwordChanged,
    branches: branches ?? this.branches,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    name,
    role,
    storeName,
    branch,
    notificationsEnabled,
    currentPassword,
    newPassword,
    confirmPassword,
    passwordError,
    passwordChanged,
    branches,
    isLoading,
    errorMessage,
  ];
}
