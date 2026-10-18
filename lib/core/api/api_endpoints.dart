abstract final class ApiEndpoints {
  static const signIn = '/api/v1/auth/email/login';
  static const register = '/api/v1/auth/email/register';
  static const logout = '/api/v1/auth/logout';
  static const switchTenant = '/api/v1/auth/switch-tenant';
  static const account = '/api/v1/accounts/me';
  static const currentTenant = '/api/v1/tenants/current';
  static const branches = '/api/v1/branches';
}
