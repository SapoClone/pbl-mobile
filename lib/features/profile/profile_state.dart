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
  ];
}
