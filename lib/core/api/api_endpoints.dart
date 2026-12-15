abstract final class ApiEndpoints {
  static const _platformV1 = '/platform/api/v1';

  static const signIn = '$_platformV1/auth/email/login';
  static const register = '$_platformV1/auth/email/register';
  static const logout = '$_platformV1/auth/logout';
  static const switchTenant = '$_platformV1/auth/switch-tenant';
  static const account = '$_platformV1/accounts/me';
  static const tenants = '$_platformV1/tenants';
  static const currentTenant = '$_platformV1/tenants/current';
  static const branches = '$_platformV1/branches';

  static const products = '/catalog/api/v1/products';
  static const variants = '/catalog/api/v1/variants';
  static const productAttributes = '/catalog/api/v1/products';
  static const productSummary = '/catalog/api/v1/products/summary';
  static const stockLevels = '/inventory/api/v1/stock-levels';
  static const stockSummary = '/inventory/api/v1/stock/summary';
  static const stockThresholds = '/inventory/api/v1/stock-thresholds';
  static const orders = '/sales/api/v1/orders';
  static const orderSummary = '/sales/api/v1/orders/summary';
  static const customers = '/customer/api/v1/customers';
  static const customerSummary = '/customer/api/v1/customers/summary';
  static const notifications = '/insight/api/v1/notifications';
  static const dashboardOverview = '/insight/api/v1/insight/dashboard/overview';
  static const dashboardRevenueTrend =
      '/insight/api/v1/insight/dashboard/revenue-trend';
  static const hourlySalesSummary = '/insight/api/v1/sales-summary/hourly';
  static const dashboardTopProducts =
      '/insight/api/v1/insight/dashboard/top-products';
  static const dashboardChannelBreakdown =
      '/insight/api/v1/insight/dashboard/channel-breakdown';
  static const salesReport = '/insight/api/v1/insight/reports/sales';
  static const salesByProduct =
      '/insight/api/v1/insight/reports/sales/by-product';
  static const salesByChannel =
      '/insight/api/v1/insight/reports/sales/by-channel';
  static const salesByBranch =
      '/insight/api/v1/insight/reports/sales/by-branch';
}
