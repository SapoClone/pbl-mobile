abstract class AppRouteName {
  static const signIn = 'sign-in';
  static const signUp = 'sign-up';
  static const forgotPassword = 'forgot-password';
  static const resetPassword = 'reset-password';
  static const home = 'home';
  static const orderManagement = 'order-management';
  static const orderFilter = 'order-filter';
  static const orderDetail = 'order-detail';
  static const more = 'more';
  static const productManagement = 'product-management';
  static const productEditor = 'product-editor';
  static const productDetail = 'product-detail';
  static const productScan = 'product-scan';
  static const inventoryManagement = 'inventory-management';
  static const inventoryList = 'inventory-list';
  static const inventoryDetail = 'inventory-detail';
  static const stocktake = 'stocktake';
  static const stocktakeConfirmation = 'stocktake-confirmation';
  static const lowStockAlerts = 'low-stock-alerts';
  static const customerManagement = 'customer-management';
  static const customerDetail = 'customer-detail';
}

abstract class AppRoutePath {
  static const signIn = '/';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const home = '/home';
  static const orderManagement = '/orders';
  static const orderFilter = '/orders/filter';
  static const orderDetail = '/orders/detail';
  static const more = '/more';
  static const productManagement = '/products';
  static const productEditor = '/products/editor';
  static const productDetail = '/products/detail';
  static const productScan = '/products/scan';
  static const inventoryManagement = '/inventory';
  static const inventoryList = '/inventory/list';
  static const inventoryDetail = '/inventory/detail';
  static const stocktake = '/inventory/stocktake';
  static const stocktakeConfirmation = '/inventory/stocktake/confirmation';
  static const lowStockAlerts = '/inventory/alerts';
  static const customerManagement = '/customers';
  static const customerDetail = '/customers/detail';
}
