import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/resources/app_config.dart';
import '../features/onboarding/onboarding_1_page.dart';
import '../features/onboarding/onboarding_2_page.dart';
import '../features/onboarding/onboarding_3_page.dart';
import '../features/authentication/forgot_password/forgot_password_page.dart';
import '../features/authentication/reset_password/reset_password_page.dart';
import '../features/authentication/sign_in/sign_in_page.dart';
import '../features/authentication/sign_up/sign_up_page.dart';
import '../features/tenant/create_tenant/create_tenant_page.dart';
import '../features/home/home_page.dart';
import '../features/customer_management/customer_detail/customer_detail_page.dart';
import '../features/customer_management/customer_management_page.dart';
import '../features/customer_management/customer_management_state.dart';
import '../features/inventory_alert/inventory_alert_page.dart';
import '../features/inventory_management/inventory_management_page.dart';
import '../features/inventory_management/inventory_detail_page.dart';
import '../features/inventory_management/inventory_list_page.dart';
import '../features/inventory_management/inventory_management_state.dart';
import '../features/inventory_management/stocktake/stocktake_confirmation_page.dart';
import '../features/inventory_management/stocktake/stocktake_cubit.dart';
import '../features/inventory_management/stocktake/stocktake_page.dart';
import '../features/more/more_page.dart';
import '../features/order_management/order_detail/order_detail_page.dart';
import '../features/order_management/order_management_state.dart';
import '../features/order_management/order_filter/order_filter_page.dart';
import '../features/order_management/order_management_page.dart';
import '../features/product_management/product_editor/product_editor_page.dart';
import '../features/product_management/product_detail/product_detail_page.dart';
import '../features/product_management/product_management_page.dart';
import '../features/product_management/product_management_state.dart';
import '../features/product_management/product_scan/product_scan_page.dart';
import '../features/report/report_page.dart';
import '../features/report/report_state.dart';
import '../features/notification/notification_page.dart';
import '../features/profile/profile_page.dart';
import '../core/di/di.dart';
import '../features/authentication/data/repository/authentication_repository.dart';
import 'route_const.dart';

String? _requirePermission(String permission) =>
    getIt<AuthenticationRepository>().hasPermission(permission)
    ? null
    : AppRoutePath.more;

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

final goRouterProvider = Provider((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppConfiguration.hasCompletedOnboarding
        ? AppRoutePath.signIn
        : AppRoutePath.onboarding,
    routes: [
      GoRoute(
        name: AppRouteName.onboarding,
        path: AppRoutePath.onboarding,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: Onboarding1Page()),
      ),
      GoRoute(
        name: AppRouteName.onboarding2,
        path: AppRoutePath.onboarding2,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: Onboarding2Page()),
      ),
      GoRoute(
        name: AppRouteName.onboarding3,
        path: AppRoutePath.onboarding3,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: Onboarding3Page()),
      ),
      GoRoute(
        name: AppRouteName.signIn,
        path: AppRoutePath.signIn,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: SignInPage()),
      ),
      GoRoute(
        name: AppRouteName.signUp,
        path: AppRoutePath.signUp,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: SignUpPage()),
      ),
      GoRoute(
        name: AppRouteName.forgotPassword,
        path: AppRoutePath.forgotPassword,
        pageBuilder: (context, state) => CupertinoPage(
          child: ForgotPasswordPage(initialEmail: state.extra as String? ?? ''),
        ),
      ),
      GoRoute(
        name: AppRouteName.resetPassword,
        path: AppRoutePath.resetPassword,
        pageBuilder: (context, state) => CupertinoPage(
          child: ResetPasswordPage(
            token:
                state.uri.queryParameters['token'] ??
                state.extra as String? ??
                '',
          ),
        ),
      ),
      GoRoute(
        name: AppRouteName.createTenant,
        path: AppRoutePath.createTenant,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: CreateTenantPage()),
      ),
      GoRoute(
        name: AppRouteName.home,
        path: AppRoutePath.home,
        redirect: (context, state) => _requirePermission('dashboard.view'),
        pageBuilder: (context, state) => const CupertinoPage(child: HomePage()),
      ),
      GoRoute(
        name: AppRouteName.orderManagement,
        path: AppRoutePath.orderManagement,
        redirect: (context, state) => _requirePermission('orders.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: OrderManagementPage()),
      ),
      GoRoute(
        name: AppRouteName.orderFilter,
        path: AppRoutePath.orderFilter,
        redirect: (context, state) => _requirePermission('orders.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: OrderFilterPage()),
      ),
      GoRoute(
        name: AppRouteName.orderDetail,
        path: AppRoutePath.orderDetail,
        redirect: (context, state) => _requirePermission('orders.view'),
        pageBuilder: (context, state) {
          final order = state.extra is OrderSummary
              ? state.extra as OrderSummary
              : null;
          return CupertinoPage(
            child: OrderDetailPage(
              orderCode: order?.code ?? '#OD20260901',
              orderId: order?.id ?? '',
            ),
          );
        },
      ),
      GoRoute(
        name: AppRouteName.more,
        path: AppRoutePath.more,
        pageBuilder: (context, state) => const CupertinoPage(child: MorePage()),
      ),
      GoRoute(
        name: AppRouteName.productManagement,
        path: AppRoutePath.productManagement,
        redirect: (context, state) => _requirePermission('products.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ProductManagementPage()),
      ),
      GoRoute(
        name: AppRouteName.productEditor,
        path: AppRoutePath.productEditor,
        redirect: (context, state) {
          final isEditing = state.extra is ProductItem;
          return _requirePermission(
            isEditing ? 'products.update' : 'products.create',
          );
        },
        pageBuilder: (context, state) => CupertinoPage(
          child: ProductEditorPage(product: state.extra as ProductItem?),
        ),
      ),
      GoRoute(
        name: AppRouteName.productDetail,
        path: AppRoutePath.productDetail,
        redirect: (context, state) => _requirePermission('products.view'),
        pageBuilder: (context, state) => CupertinoPage(
          child: ProductDetailPage(product: state.extra! as ProductItem),
        ),
      ),
      GoRoute(
        name: AppRouteName.productScan,
        path: AppRoutePath.productScan,
        redirect: (context, state) => _requirePermission('products.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ProductScanPage()),
      ),
      GoRoute(
        name: AppRouteName.inventoryManagement,
        path: AppRoutePath.inventoryManagement,
        redirect: (context, state) => _requirePermission('inventory.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: InventoryManagementPage()),
      ),
      GoRoute(
        name: AppRouteName.inventoryList,
        path: AppRoutePath.inventoryList,
        redirect: (context, state) => _requirePermission('inventory.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: InventoryListPage()),
      ),
      GoRoute(
        name: AppRouteName.inventoryDetail,
        path: AppRoutePath.inventoryDetail,
        redirect: (context, state) => _requirePermission('inventory.view'),
        pageBuilder: (context, state) => CupertinoPage(
          child: InventoryDetailPage(item: state.extra! as InventoryItem),
        ),
      ),
      GoRoute(
        name: AppRouteName.stocktake,
        path: AppRoutePath.stocktake,
        redirect: (context, state) => _requirePermission('inventory.create'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: StocktakePage()),
      ),
      GoRoute(
        name: AppRouteName.stocktakeConfirmation,
        path: AppRoutePath.stocktakeConfirmation,
        redirect: (context, state) => _requirePermission('inventory.create'),
        pageBuilder: (context, state) => CupertinoPage(
          child: BlocProvider.value(
            value: state.extra! as StocktakeCubit,
            child: const StocktakeConfirmationPage(),
          ),
        ),
      ),
      GoRoute(
        name: AppRouteName.lowStockAlerts,
        path: AppRoutePath.lowStockAlerts,
        redirect: (context, state) => _requirePermission('inventory.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: InventoryAlertPage()),
      ),
      GoRoute(
        name: AppRouteName.customerManagement,
        path: AppRoutePath.customerManagement,
        redirect: (context, state) => _requirePermission('customers.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: CustomerManagementPage()),
      ),
      GoRoute(
        name: AppRouteName.customerDetail,
        path: AppRoutePath.customerDetail,
        redirect: (context, state) => _requirePermission('customers.view'),
        pageBuilder: (context, state) => CupertinoPage(
          child: CustomerDetailPage(customer: state.extra! as CustomerItem),
        ),
      ),
      GoRoute(
        name: AppRouteName.reports,
        path: AppRoutePath.reports,
        redirect: (context, state) => _requirePermission('reports.view'),
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ReportPage()),
      ),
      GoRoute(
        name: AppRouteName.reportDetail,
        path: AppRoutePath.reportDetail,
        redirect: (context, state) {
          if (!getIt<AuthenticationRepository>().hasPermission(
            'reports.view',
          )) {
            return AppRoutePath.more;
          }
          final type = state.extra as ReportDetailType?;
          if (type == ReportDetailType.branches &&
              !getIt<AuthenticationRepository>().canManageMultipleBranches) {
            return AppRoutePath.reports;
          }
          return null;
        },
        pageBuilder: (context, state) => CupertinoPage(
          child: ReportDetailPage(
            type: state.extra as ReportDetailType? ?? ReportDetailType.sales,
          ),
        ),
      ),
      GoRoute(
        name: AppRouteName.notifications,
        path: AppRoutePath.notifications,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: NotificationPage()),
      ),
      GoRoute(
        name: AppRouteName.profile,
        path: AppRoutePath.profile,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ProfilePage()),
      ),
      GoRoute(
        name: AppRouteName.changeBranch,
        path: AppRoutePath.changeBranch,
        redirect: (context, state) =>
            getIt<AuthenticationRepository>().canManageMultipleBranches &&
                getIt<AuthenticationRepository>().hasPermission('settings.view')
            ? null
            : AppRoutePath.profile,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ChangeBranchPage()),
      ),
      GoRoute(
        name: AppRouteName.changePassword,
        path: AppRoutePath.changePassword,
        pageBuilder: (context, state) =>
            const CupertinoPage(child: ChangePasswordPage()),
      ),
    ],
  );
});
