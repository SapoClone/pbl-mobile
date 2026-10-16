import 'package:injectable/injectable.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/body/authentication/register/register_body.dart';
import '../../../../core/api/body/authentication/sign_in/sign_in_body.dart';
import '../../../../core/api/response/authentication/sign_in/sign_in_response.dart';
import '../../../../core/data/base/result.dart';
import '../../../../core/storage/storage_repository.dart';

// Temporary fallback while the authentication API is unavailable.
// Set this to false when the backend is ready again.
const _useLocalAuthentication = true;

enum LocalUserRole { storeOwner, branchManager }

class LocalAccount {
  const LocalAccount({
    required this.email,
    required this.name,
    required this.role,
    required this.branch,
  });

  final String email;
  final String name;
  final LocalUserRole role;
  final String branch;

  bool get canManageMultipleBranches => role == LocalUserRole.storeOwner;
  String get roleLabel => switch (role) {
    LocalUserRole.storeOwner => 'Chủ cửa hàng',
    LocalUserRole.branchManager => 'Quản lý chi nhánh',
  };

  LocalAccount copyWith({String? branch}) => LocalAccount(
    email: email,
    name: name,
    role: role,
    branch: branch ?? this.branch,
  );
}

/// TODO: This repository is for template purpose
///
abstract class AuthenticationRepository {
  LocalAccount? get currentAccount;

  bool get canManageMultipleBranches;

  String get activeBranch;

  Future<Result<SignInResponse>> signIn({required SignInBody body});

  Future<Result<void>> register({required RegisterBody body});

  Future<Result<void>> logout();

  void changeActiveBranch(String branch);
}

@Singleton(as: AuthenticationRepository)
class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required ApiService apiService,
    required StorageRepository storageRepository,
  }) : _apiService = apiService,
       _storageRepository = storageRepository;

  final ApiService _apiService;
  final StorageRepository _storageRepository;
  LocalAccount? _currentAccount;

  @override
  LocalAccount? get currentAccount => _currentAccount;

  @override
  bool get canManageMultipleBranches =>
      _currentAccount?.canManageMultipleBranches ?? false;

  @override
  String get activeBranch => _currentAccount?.branch ?? 'Hải Châu';

  @override
  Future<Result<SignInResponse>> signIn({required SignInBody body}) async {
    if (_useLocalAuthentication) {
      final email = body.email.trim().toLowerCase();
      if (body.password != '123456' ||
          (email != 'test1@gmail.com' && email != 'test2@gmail.com')) {
        return Result.failed(
          UseCaseException(Exception('Invalid local credentials')),
        );
      }

      _currentAccount = email == 'test1@gmail.com'
          ? const LocalAccount(
              email: 'test1@gmail.com',
              name: 'Nguyễn Văn A',
              role: LocalUserRole.storeOwner,
              branch: 'Hải Châu',
            )
          : const LocalAccount(
              email: 'test2@gmail.com',
              name: 'Trần Thị B',
              role: LocalUserRole.branchManager,
              branch: 'Hải Châu',
            );

      final localResponse = SignInResponse(
        userId: email == 'test1@gmail.com' ? 'local-owner' : 'local-manager',
        accessToken: 'local-access-token',
        refreshToken: 'local-refresh-token',
        tokenExpires: 0,
      );
      return Result.success(localResponse);
    }

    try {
      final result = await _apiService.signIn(body: body);
      await Future.wait([
        _storageRepository.storeAccessToken(result.accessToken),
        _storageRepository.storeRefreshToken(result.refreshToken),
      ]);
      return Result.success(result);
    } catch (e) {
      return Result.failed(UseCaseException(e));
    }
  }

  @override
  Future<Result<void>> register({required RegisterBody body}) async {
    if (_useLocalAuthentication) {
      return Result<void>.success(null);
    }

    try {
      await _apiService.register(body: body);
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    if (_useLocalAuthentication) {
      _currentAccount = null;
      await _storageRepository.clearAllStorage();
      return Result<void>.success(null);
    }
    try {
      await _apiService.logout();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    } finally {
      _currentAccount = null;
      await _storageRepository.clearAllStorage();
    }
  }

  @override
  void changeActiveBranch(String branch) {
    final account = _currentAccount;
    if (account == null || !account.canManageMultipleBranches) return;
    _currentAccount = account.copyWith(branch: branch);
  }
}
