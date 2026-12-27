import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_parsing.dart';
import '../../../../core/api/body/authentication/register/register_body.dart';
import '../../../../core/api/body/authentication/sign_in/sign_in_body.dart';
import '../../../../core/api/body/tenant/create_tenant_body.dart';
import '../../../../core/api/response/authentication/sign_in/sign_in_response.dart';
import '../../../../core/data/base/result.dart';
import '../../../../core/storage/storage_repository.dart';

// Use the deployed API for authentication.
const _useLocalAuthentication = false;

enum LocalUserRole { storeOwner, branchManager }

class UnsupportedMobileRoleException implements Exception {
  const UnsupportedMobileRoleException();

  static const message =
      'This app is for store owners and branch managers. Please use the web app with your account.';

  @override
  String toString() => message;
}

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

extension ActiveBranchScope on AuthenticationRepository {
  BranchInfo? get activeBranchInfo {
    for (final branch in branches) {
      if (branch.name == activeBranch) return branch;
    }
    return branches.isEmpty ? null : branches.first;
  }

  String? get activeBranchId => activeBranchInfo?.id;

  String get activeBranchName => activeBranchInfo?.name ?? activeBranch;
}

abstract class AuthenticationRepository {
  LocalAccount? get currentAccount;
  bool hasPermission(String permission);
  bool get canManageMultipleBranches;
  String get activeBranch;
  String get storeName;
  List<BranchInfo> get branches;

  Future<Result<SignInResponse>> signIn({required SignInBody body});
  Future<Result<void>> register({required RegisterBody body});
  Future<Result<void>> createTenant({required CreateTenantBody body});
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
  Set<String> _permissions = const {};
  Set<String> _allowedBranchIds = const {};
  String _storeName = '';
  List<BranchInfo> _branches = const [];
  int _branchSelectionVersion = 0;

  @override
  LocalAccount? get currentAccount => _currentAccount;

  @override
  bool hasPermission(String permission) =>
      _permissions.contains('*') || _permissions.contains(permission);

  @override
  bool get canManageMultipleBranches =>
      _currentAccount?.role == LocalUserRole.storeOwner && _branches.length > 1;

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
    if (_useLocalAuthentication) {
      final login = body.email.trim().toLowerCase();
      final email = switch (login) {
        'test1' => 'test1@gmail.com',
        'test2' => 'test2@gmail.com',
        _ => login,
      };

      if (body.password != '123456' ||
          (email != 'test1@gmail.com' && email != 'test2@gmail.com')) {
        return Result.failed(
          UseCaseException(Exception('Invalid local credentials')),
        );
      }

      _setLocalProfile(email);
      return Result.success(
        SignInResponse(
          userId: email == 'test1@gmail.com' ? 'local-owner' : 'local-manager',
          accessToken: 'local-access-token',
          refreshToken: 'local-refresh-token',
          tokenExpires: 0,
          tenantId: 'local-store',
          tenants: const [],
        ),
      );
    }

    try {
      var response = await _apiService.signIn(body: body);

      if (response.tenantId == null && response.tenants.isNotEmpty) {
        final permittedTenants = response.tenants
            .where((tenant) => _isSupportedRole(tenant['role']?.toString()))
            .toList(growable: false);
        if (permittedTenants.isEmpty) {
          throw const UnsupportedMobileRoleException();
        }
        // switchTenant is authenticated and needs the account token from the
        // initial login response before it can issue the store-scoped token.
        await _storeTokens(response);
        response = await _apiService.switchTenant({
          'tenantId': permittedTenants.first['id'],
        });
      }

      // A selected store may belong to a staff-only role. The API is shared
      // with web, so keep this product-specific restriction in the mobile app.
      if (response.tenantId != null &&
          !_hasSupportedRole(_decodeTokenClaims(response.accessToken))) {
        throw const UnsupportedMobileRoleException();
      }

      await _storeTokens(response);

      await _hydrateProfile();
      return Result.success(response);
    } catch (e) {
      await _storageRepository.clearSession();
      _clearProfile();
      return Result.failed(UseCaseException(e));
    }
  }

  void _clearProfile() {
    _currentAccount = null;
    _permissions = const {};
    _allowedBranchIds = const {};
    _storeName = '';
    _branches = const [];
  }

  Future<void> _storeTokens(SignInResponse response) => Future.wait([
    _storageRepository.storeAccessToken(response.accessToken),
    _storageRepository.storeRefreshToken(response.refreshToken),
  ]);

  Future<void> _hydrateProfile() async {
    final selectionVersion = _branchSelectionVersion;
    final selectedBranch = _currentAccount?.branch;
    final selectedBranchId = await _storageRepository.activeBranchId;
    final account = await _apiService.getAccount();
    final claims = _decodeTokenClaims(await _storageRepository.accessToken);
    final roleCodes = _stringClaimList(claims['roles']);
    if (claims['tid'] != null && !_hasSupportedRole(claims)) {
      throw const UnsupportedMobileRoleException();
    }
    final permissionCodes = _stringClaimList(claims['perms']);
    final branchCodes = _stringClaimList(claims['branches']);
    _allowedBranchIds = branchCodes.toSet();
    _permissions = permissionCodes.isNotEmpty
        ? permissionCodes.toSet()
        : roleCodes.contains('owner')
        ? const {'*'}
        : const {};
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
    final loadedBranches = rawBranches is List
        ? rawBranches
              .whereType<Map<String, dynamic>>()
              .map(
                (item) => BranchInfo(
                  id: item['id']?.toString() ?? '',
                  name: normalizeApiText(item['name']?.toString() ?? ''),
                ),
              )
              .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
              .toList(growable: false)
        : const <BranchInfo>[];
    _branches =
        roleCodes.contains('owner') ||
            branchCodes.isEmpty ||
            branchCodes.contains('*')
        ? loadedBranches
        : loadedBranches
              .where((item) => _allowedBranchIds.contains(item.id))
              .toList(growable: false);
    _storeName = normalizeApiText(tenant['name']?.toString() ?? '');
    final latestBranch = _currentAccount?.branch;
    final branchNameToPreserve = _branchSelectionVersion != selectionVersion
        ? latestBranch
        : selectedBranch;
    final isOwner = roleCodes.contains('owner');
    final persistedBranch = isOwner
        ? _branches.where(
            (item) =>
                _branchSelectionVersion == selectionVersion &&
                item.id == selectedBranchId,
          )
        : const <BranchInfo>[];
    final currentBranch = isOwner
        ? _branches.where((item) => item.name == branchNameToPreserve)
        : const <BranchInfo>[];
    final assignedBranches = _branches.where(
      (item) => branchCodes.contains(item.id),
    );
    final BranchInfo? selectedBranchInfo;
    if (!isOwner) {
      selectedBranchInfo = branchCodes.isNotEmpty && !branchCodes.contains('*')
          ? assignedBranches.isEmpty
                ? null
                : assignedBranches.first
          : _branches.isEmpty
          ? null
          : _branches.first;
    } else if (persistedBranch.isNotEmpty) {
      selectedBranchInfo = persistedBranch.first;
    } else if (currentBranch.isNotEmpty) {
      selectedBranchInfo = currentBranch.first;
    } else {
      selectedBranchInfo = _branches.isEmpty ? null : _branches.first;
    }
    final branch = selectedBranchInfo?.name ?? '';
    if (selectedBranchInfo != null) {
      await _storageRepository.storeActiveBranchId(selectedBranchInfo.id);
    }
    _currentAccount = LocalAccount(
      email: account['email']?.toString() ?? '',
      name: normalizeApiText(account['name']?.toString() ?? ''),
      role: roleCodes.contains('owner')
          ? LocalUserRole.storeOwner
          : LocalUserRole.branchManager,
      branch: branch,
    );
  }

  Map<String, dynamic> _decodeTokenClaims(String? token) {
    if (token == null) return const {};
    final parts = token.split('.');
    if (parts.length < 2) return const {};
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  List<String> _stringClaimList(Object? value) => value is List
      ? value.whereType<String>().toList(growable: false)
      : const [];

  bool _hasSupportedRole(Map<String, dynamic> claims) =>
      _stringClaimList(claims['roles']).any(_isSupportedRole);

  bool _isSupportedRole(String? role) =>
      role == 'owner' || role == 'branch_manager';

  void _setLocalProfile(String email) {
    _permissions = const {'*'};
    if (email == 'test1@gmail.com') {
      _storeName = 'OmniRetail Store';
      _branches = const [
        BranchInfo(id: 'local-hai-chau', name: 'Downtown'),
        BranchInfo(id: 'local-thanh-khe', name: 'Westside'),
        BranchInfo(id: 'local-son-tra', name: 'Riverside'),
      ];
      _currentAccount = const LocalAccount(
        email: 'test1@gmail.com',
        name: 'Alex Morgan',
        role: LocalUserRole.storeOwner,
        branch: 'Downtown',
      );
      _allowedBranchIds = _branches.map((branch) => branch.id).toSet();
      return;
    }

    _storeName = 'OmniRetail Store';
    _branches = const [BranchInfo(id: 'local-hai-chau', name: 'Downtown')];
    _currentAccount = const LocalAccount(
      email: 'test2@gmail.com',
      name: 'Emma Wilson',
      role: LocalUserRole.branchManager,
      branch: 'Downtown',
    );
    _allowedBranchIds = const {'local-hai-chau'};
  }

  @override
  Future<Result<void>> loadProfile() async {
    if (_useLocalAuthentication) {
      return Result<void>.success(null);
    }

    try {
      await _hydrateProfile();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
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
  Future<Result<void>> createTenant({required CreateTenantBody body}) async {
    if (_useLocalAuthentication) {
      _storeName = body.name;
      _branches = const [
        BranchInfo(id: 'local-main-branch', name: 'Main branch'),
      ];
      final account = _currentAccount;
      if (account != null) {
        _currentAccount = account.copyWith(branch: _branches.first.name);
      }
      return Result<void>.success(null);
    }

    try {
      final response = await _apiService.createTenant(body: body);
      final rawAuth = response['auth'];
      if (rawAuth is! Map) {
        throw const FormatException('Create tenant response has no auth data.');
      }
      final auth = SignInResponse.fromJson(Map<String, dynamic>.from(rawAuth));
      await _storeTokens(auth);
      await _hydrateProfile();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    if (_useLocalAuthentication) {
      _currentAccount = null;
      _permissions = const {};
      _allowedBranchIds = const {};
      _storeName = '';
      _branches = const [];
      await _storageRepository.clearSession();
      return Result<void>.success(null);
    }

    try {
      await _apiService.logout();
      return Result<void>.success(null);
    } catch (e) {
      return Result<void>.failed(UseCaseException(e));
    } finally {
      _currentAccount = null;
      _permissions = const {};
      _allowedBranchIds = const {};
      _storeName = '';
      _branches = const [];
      await _storageRepository.clearSession();
    }
  }

  @override
  void changeActiveBranch(String branch) {
    final account = _currentAccount;
    if (!canManageMultipleBranches ||
        account == null ||
        !_branches.any((item) => item.name == branch)) {
      return;
    }
    _currentAccount = account.copyWith(branch: branch);
    _branchSelectionVersion++;
    final selected = _branches.firstWhere((item) => item.name == branch);
    unawaited(_storageRepository.storeActiveBranchId(selected.id));
  }
}
