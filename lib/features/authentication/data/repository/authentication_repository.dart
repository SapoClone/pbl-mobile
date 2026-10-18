import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/body/authentication/register/register_body.dart';
import '../../../../core/api/body/authentication/sign_in/sign_in_body.dart';
import '../../../../core/api/response/authentication/sign_in/sign_in_response.dart';
import '../../../../core/data/base/result.dart';
import '../../../../core/storage/storage_repository.dart';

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

class BranchInfo {
  const BranchInfo({required this.id, required this.name});

  final String id;
  final String name;
}

abstract class AuthenticationRepository {
  LocalAccount? get currentAccount;
  bool get canManageMultipleBranches;
  String get activeBranch;
  String get storeName;
  List<BranchInfo> get branches;

  Future<Result<SignInResponse>> signIn({required SignInBody body});
  Future<Result<void>> register({required RegisterBody body});
  Future<Result<void>> loadProfile();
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
  String _storeName = '';
  List<BranchInfo> _branches = const [];

  @override
  LocalAccount? get currentAccount => _currentAccount;

  @override
  bool get canManageMultipleBranches => _branches.length > 1;

  @override
  String get activeBranch =>
      _currentAccount?.branch ??
      (_branches.isEmpty ? '' : _branches.first.name);

  @override
  String get storeName => _storeName;

  @override
  List<BranchInfo> get branches => List.unmodifiable(_branches);

  @override
  Future<Result<SignInResponse>> signIn({required SignInBody body}) async {
    try {
      var response = await _apiService.signIn(body: body);
      await _storeTokens(response);

      if (response.tenantId == null && response.tenants.isNotEmpty) {
        response = await _apiService.switchTenant({
          'tenantId': response.tenants.first['id'],
        });
        await _storeTokens(response);
      }

      await _hydrateProfile();
      return Result.success(response);
    } catch (e) {
      await _storageRepository.clearAllStorage();
      return Result.failed(UseCaseException(e));
    }
  }

  Future<void> _storeTokens(SignInResponse response) => Future.wait([
    _storageRepository.storeAccessToken(response.accessToken),
    _storageRepository.storeRefreshToken(response.refreshToken),
  ]);

  Future<void> _hydrateProfile() async {
    final account = await _apiService.getAccount();
    var tenant = <String, dynamic>{};
    var branchResponse = <String, dynamic>{};
    try {
      tenant = await _apiService.getCurrentTenant();
      branchResponse = await _apiService.getBranches();
    } on DioException catch (error) {
      // A newly registered account can log in before it belongs to a store.
      // Account data is still valid; store-scoped endpoints correctly return
      // 403 until a store is selected or created.
      if (error.response?.statusCode != 403) {
        rethrow;
      }
    }
    final rawBranches = branchResponse['data'];
    _branches = rawBranches is List
        ? rawBranches
              .whereType<Map<String, dynamic>>()
              .map(
                (item) => BranchInfo(
                  id: item['id']?.toString() ?? '',
                  name: item['name']?.toString() ?? '',
                ),
              )
              .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
              .toList(growable: false)
        : const [];
    _storeName = tenant['name']?.toString() ?? '';
    _currentAccount = LocalAccount(
      email: account['email']?.toString() ?? '',
      name: account['name']?.toString() ?? '',
      role: LocalUserRole.storeOwner,
      branch: _branches.isEmpty ? '' : _branches.first.name,
    );
  }

  @override
  Future<Result<void>> loadProfile() async {
    try {
      await _hydrateProfile();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    }
  }

  @override
  Future<Result<void>> register({required RegisterBody body}) async {
    try {
      await _apiService.register(body: body);
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _apiService.logout();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    } finally {
      _currentAccount = null;
      _storeName = '';
      _branches = const [];
      await _storageRepository.clearAllStorage();
    }
  }

  @override
  void changeActiveBranch(String branch) {
    final account = _currentAccount;
    if (account == null || !_branches.any((item) => item.name == branch)) {
      return;
    }
    _currentAccount = account.copyWith(branch: branch);
  }
}
