import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keyAccessToken = 'KEY_ACCESS_TOKEN';
const _keyRefreshToken = 'KEY_REFRESH_TOKEN';
const _keyActiveBranchId = 'KEY_ACTIVE_BRANCH_ID';
const _keyRememberedEmail = 'KEY_REMEMBERED_EMAIL';
const _keyRememberedPassword = 'KEY_REMEMBERED_PASSWORD';

abstract class StorageRepository {
  Future<String?> get accessToken;

  Future<String?> get refreshToken;

  Future<String?> get activeBranchId;

  Future<String?> get rememberedEmail;

  Future<String?> get rememberedPassword;

  Future<void> storeAccessToken(String accessToken);

  Future<void> storeRefreshToken(String refreshToken);

  Future<void> storeActiveBranchId(String branchId);

  Future<void> storeRememberedEmail(String email);

  Future<void> storeRememberedPassword(String password);

  Future<void> clearRememberedCredentials();

  Future<void> clearSession();

  Future<void> clearAllStorage();
}

@Singleton(as: StorageRepository)
class StorageRepositoryImpl extends StorageRepository {
  StorageRepositoryImpl({
    required FlutterSecureStorage storage,
    required SharedPreferences pref,
  }) : _pref = pref,
       _storage = storage {
    _validateFirstInstall();
  }

  final FlutterSecureStorage _storage;
  final SharedPreferences _pref;

  Future<void> _validateFirstInstall() async {
    if (_pref.getBool('first_run') ?? true) {
      await clearAllStorage();
      _pref.setBool('first_run', false);
    }
  }

  @override
  Future<String?> get accessToken => _storage.read(key: _keyAccessToken);

  @override
  Future<String?> get refreshToken => _storage.read(key: _keyRefreshToken);

  @override
  Future<String?> get activeBranchId async =>
      _pref.getString(_keyActiveBranchId);

  @override
  Future<String?> get rememberedEmail async =>
      _pref.getString(_keyRememberedEmail);

  @override
  Future<String?> get rememberedPassword =>
      _storage.read(key: _keyRememberedPassword);

  @override
  Future<void> storeAccessToken(String accessToken) {
    return _storage.write(key: _keyAccessToken, value: accessToken);
  }

  @override
  Future<void> storeRefreshToken(String refreshToken) {
    return _storage.write(key: _keyRefreshToken, value: refreshToken);
  }

  @override
  Future<void> storeActiveBranchId(String branchId) async {
    await _pref.setString(_keyActiveBranchId, branchId);
  }

  @override
  Future<void> storeRememberedEmail(String email) async {
    await _pref.setString(_keyRememberedEmail, email);
  }

  @override
  Future<void> storeRememberedPassword(String password) {
    return _storage.write(key: _keyRememberedPassword, value: password);
  }

  @override
  Future<void> clearRememberedCredentials() async {
    await _pref.remove(_keyRememberedEmail);
    await _storage.delete(key: _keyRememberedPassword);
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _pref.remove(_keyActiveBranchId);
  }

  @override
  Future<void> clearAllStorage() async {
    await _storage.deleteAll();
    await _pref.remove(_keyActiveBranchId);
    await _pref.remove(_keyRememberedEmail);
  }
}
