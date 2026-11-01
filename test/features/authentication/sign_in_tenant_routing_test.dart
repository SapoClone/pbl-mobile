import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/core/api/body/authentication/register/register_body.dart';
import 'package:flutter_template/core/api/body/authentication/sign_in/sign_in_body.dart';
import 'package:flutter_template/core/api/body/tenant/create_tenant_body.dart';
import 'package:flutter_template/core/api/response/authentication/sign_in/sign_in_response.dart';
import 'package:flutter_template/core/data/base/result.dart';
import 'package:flutter_template/features/authentication/data/repository/authentication_repository.dart';
import 'package:flutter_template/features/authentication/sign_in/sign_in_cubit.dart';
import 'package:flutter_template/features/authentication/sign_in/sign_in_state.dart';

void main() {
  group('SignInCubit tenant routing', () {
    test('requires setup when the account has no tenant', () async {
      final cubit = SignInCubit(
        authenticationRepository: _AuthenticationRepositoryFake(
          _response(tenantId: null, tenants: const []),
        ),
      );
      await (cubit
            ..emailChanged('owner@example.com')
            ..passwordChanged('123456'))
          .submit();

      expect(cubit.state.status, SignInStatus.success);
      expect(cubit.state.needsTenantSetup, isTrue);
      await cubit.close();
    });

    test('skips setup when the account already has a tenant', () async {
      final cubit = SignInCubit(
        authenticationRepository: _AuthenticationRepositoryFake(
          _response(
            tenantId: 'tenant-1',
            tenants: const [
              {'id': 'tenant-1', 'name': 'Ki7', 'subdomain': 'ki7'},
            ],
          ),
        ),
      );
      await (cubit
            ..emailChanged('owner@example.com')
            ..passwordChanged('123456'))
          .submit();

      expect(cubit.state.status, SignInStatus.success);
      expect(cubit.state.needsTenantSetup, isFalse);
      await cubit.close();
    });
  });
}

SignInResponse _response({
  required String? tenantId,
  required List<Map<String, dynamic>> tenants,
}) {
  return SignInResponse(
    userId: 'user-1',
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    tokenExpires: 0,
    tenantId: tenantId,
    tenants: tenants,
  );
}

class _AuthenticationRepositoryFake implements AuthenticationRepository {
  _AuthenticationRepositoryFake(this.response);

  final SignInResponse response;

  @override
  Future<Result<SignInResponse>> signIn({required SignInBody body}) async {
    return Result.success(response);
  }

  @override
  String get activeBranch => '';

  @override
  List<BranchInfo> get branches => const [];

  @override
  bool get canManageMultipleBranches => false;

  @override
  LocalAccount? get currentAccount => null;

  @override
  String get storeName => '';

  @override
  void changeActiveBranch(String branch) {}

  @override
  Future<Result<void>> createTenant({required CreateTenantBody body}) async {
    return Result<void>.success(null);
  }

  @override
  Future<Result<void>> loadProfile() async => Result<void>.success(null);

  @override
  Future<Result<void>> logout() async => Result<void>.success(null);

  @override
  Future<Result<void>> register({required RegisterBody body}) async {
    return Result<void>.success(null);
  }
}
