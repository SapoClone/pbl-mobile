import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

import 'api_endpoints.dart';
import 'body/authentication/register/register_body.dart';
import 'body/authentication/sign_in/sign_in_body.dart';
import 'body/tenant/create_tenant_body.dart';
import 'response/authentication/sign_in/sign_in_response.dart';
import '../dio/auth_interceptor.dart';

part 'api_service.g.dart';

@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  // Add future endpoints here using Retrofit's @GET, @POST, @PUT, @PATCH,
  // or @DELETE annotation. build_runner generates the Dio implementation.
  @Extra({requiresAuthKey: false})
  @POST(ApiEndpoints.signIn)
  Future<SignInResponse> signIn({@Body() required SignInBody body});

  @Extra({requiresAuthKey: false})
  @POST(ApiEndpoints.register)
  Future<void> register({@Body() required RegisterBody body});

  @Extra({requiresAuthKey: false})
  @POST(ApiEndpoints.forgotPassword)
  Future<Map<String, dynamic>> forgotPassword({
    @Body() required Map<String, dynamic> body,
  });

  @Extra({requiresAuthKey: false})
  @POST(ApiEndpoints.resetPassword)
  Future<Map<String, dynamic>> resetPassword({
    @Body() required Map<String, dynamic> body,
  });

  @POST(ApiEndpoints.changePassword)
  Future<void> changePassword({@Body() required Map<String, dynamic> body});

  @POST(ApiEndpoints.logout)
  Future<void> logout();

  @POST(ApiEndpoints.switchTenant)
  Future<SignInResponse> switchTenant(@Body() Map<String, dynamic> body);

  @POST(ApiEndpoints.tenants)
  Future<Map<String, dynamic>> createTenant({
    @Body() required CreateTenantBody body,
  });

  @GET(ApiEndpoints.account)
  Future<Map<String, dynamic>> getAccount();

  @GET(ApiEndpoints.currentTenant)
  Future<Map<String, dynamic>> getCurrentTenant();

  @GET(ApiEndpoints.branches)
  Future<Map<String, dynamic>> getBranches({
    @Query('limit') int limit = 100,
    @Query('page') int page = 1,
    @Query('status') String status = 'active',
  });

  @GET(ApiEndpoints.products)
  Future<Map<String, dynamic>> getProducts({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
  });

  @GET(ApiEndpoints.variants)
  Future<Map<String, dynamic>> getProductVariants({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('q') String? query,
    @Query('status') String? status,
  });

  @GET(ApiEndpoints.skuMappings)
  Future<List<dynamic>> getSkuMappings();

  @GET('${ApiEndpoints.products}/{id}')
  Future<Map<String, dynamic>> getProduct(@Path('id') String id);

  @POST(ApiEndpoints.products)
  Future<Map<String, dynamic>> createProduct({
    @Body() required Map<String, dynamic> body,
  });

  @PATCH('${ApiEndpoints.products}/{id}')
  Future<Map<String, dynamic>> updateProduct(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('${ApiEndpoints.products}/{id}')
  Future<void> deleteProduct(@Path('id') String id);

  @PATCH('${ApiEndpoints.products}/{id}/status')
  Future<Map<String, dynamic>> updateProductStatus(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @PATCH('${ApiEndpoints.productVariants}/{id}')
  Future<Map<String, dynamic>> updateVariant(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @PATCH('${ApiEndpoints.productVariants}/{id}/status')
  Future<Map<String, dynamic>> updateVariantStatus(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @GET('${ApiEndpoints.productAttributes}/{id}/attributes')
  Future<Map<String, dynamic>> getProductAttributes(@Path('id') String id);

  @GET(ApiEndpoints.stockLevels)
  Future<Map<String, dynamic>> getStockLevels({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('level') String? level,
    @Query('branchId') String? branchId,
  });

  @GET('/inventory/api/v1/stocks')
  Future<Map<String, dynamic>> getWarehouseStocks({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('warehouseId') required String warehouseId,
  });

  @GET(ApiEndpoints.stockThresholds)
  Future<List<dynamic>> getWarehouseStockThresholds({
    @Query('warehouseId') required String warehouseId,
  });

  @GET(ApiEndpoints.stockLots)
  Future<Map<String, dynamic>> getStockLots({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.stockLookup)
  Future<Map<String, dynamic>> lookupStock({
    @Query('branchId') required String branchId,
    @Query('code') required String code,
  });

  @GET(ApiEndpoints.stockSummary)
  Future<Map<String, dynamic>> getStockSummary({
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.stockThresholds)
  Future<Map<String, dynamic>> getStockThresholds({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('warehouseId') String? warehouseId,
  });

  @POST(ApiEndpoints.stocktakes)
  Future<Map<String, dynamic>> createStocktake({
    @Body() required Map<String, dynamic> body,
  });

  @GET(ApiEndpoints.warehouses)
  Future<List<dynamic>> getWarehouses({@Query('branchId') String? branchId});

  @POST(ApiEndpoints.stockReceipts)
  Future<Map<String, dynamic>> createStockReceipt({
    @Header('Idempotency-Key') required String idempotencyKey,
    @Body() required Map<String, dynamic> body,
  });

  @POST(ApiEndpoints.stockIssues)
  Future<Map<String, dynamic>> createStockIssue({
    @Header('Idempotency-Key') required String idempotencyKey,
    @Body() required Map<String, dynamic> body,
  });

  @POST('${ApiEndpoints.stocktakes}/{id}/counts')
  Future<Map<String, dynamic>> recordStocktakeCounts(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @POST('${ApiEndpoints.stocktakes}/{id}/approve')
  Future<Map<String, dynamic>> approveStocktake(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @GET(ApiEndpoints.orders)
  Future<Map<String, dynamic>> getOrders({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('sort') String sort = 'createdAt',
    @Query('order') String order = 'desc',
    @Query('branchId') String? branchId,
    @Query('customerId') String? customerId,
  });

  @GET('${ApiEndpoints.orders}/{id}')
  Future<Map<String, dynamic>> getOrder(@Path('id') String id);

  @GET('${ApiEndpoints.orders}/{id}/history')
  Future<Map<String, dynamic>> getOrderHistory(
    @Path('id') String id, {
    @Query('view') String view = 'timeline',
  });

  @GET('${ApiEndpoints.orders}/{id}/details')
  Future<Map<String, dynamic>> getOrderDetails(@Path('id') String id);

  @POST('${ApiEndpoints.orders}/{id}/complete')
  Future<Map<String, dynamic>> completeOrder(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @POST('${ApiEndpoints.orders}/{id}/confirm')
  Future<Map<String, dynamic>> confirmOrder(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @POST('${ApiEndpoints.orders}/{id}/pack')
  Future<Map<String, dynamic>> packOrder(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @POST('${ApiEndpoints.orders}/{id}/ship')
  Future<Map<String, dynamic>> shipOrder(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @GET(ApiEndpoints.orderSummary)
  Future<Map<String, dynamic>> getOrderSummary({
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.customers)
  Future<Map<String, dynamic>> getCustomers({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
  });

  @GET(ApiEndpoints.customerSummary)
  Future<Map<String, dynamic>> getCustomerKpis();

  @GET('/customer/api/v1/membership-tiers')
  Future<List<dynamic>> getMembershipTiers();

  @GET('${ApiEndpoints.customers}/{id}')
  Future<Map<String, dynamic>> getCustomer(@Path('id') String id);

  @PATCH('${ApiEndpoints.customers}/{id}')
  Future<Map<String, dynamic>> updateCustomer(
    @Path('id') String id, {
    @Body() required Map<String, dynamic> body,
  });

  @GET('${ApiEndpoints.customers}/{id}/summary')
  Future<Map<String, dynamic>> getCustomerSummary(@Path('id') String id);

  @GET('${ApiEndpoints.customers}/{id}/orders')
  Future<Map<String, dynamic>> getCustomerOrders(@Path('id') String id);

  @GET(ApiEndpoints.notifications)
  Future<Map<String, dynamic>> getNotifications({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
  });

  @POST('${ApiEndpoints.notifications}/{id}/read')
  Future<void> markNotificationRead(@Path('id') String id);

  @POST('${ApiEndpoints.notifications}/read-all')
  Future<void> markAllNotificationsRead();

  @GET(ApiEndpoints.dashboardOverview)
  Future<Map<String, dynamic>> getDashboardOverview({
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.dashboardRevenueTrend)
  Future<Map<String, dynamic>> getDashboardRevenueTrend({
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('granularity') String? granularity,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.hourlySalesSummary)
  Future<Map<String, dynamic>> getHourlySalesSummary({
    @Query('date') required String date,
    @Query('compareDate') String? compareDate,
    @Query('branchId') String? branchId,
  });

  @GET('/insight/api/v1/sales-summary/daily')
  Future<Map<String, dynamic>> getDailySalesSummary({
    @Query('from') required String from,
    @Query('to') required String to,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.dashboardTopProducts)
  Future<Map<String, dynamic>> getDashboardTopProducts({
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('branchId') String? branchId,
    @Query('limit') int limit = 5,
    @Query('sortBy') String? sortBy,
  });

  @GET(ApiEndpoints.salesReport)
  Future<Map<String, dynamic>> getSalesReport({
    @Query('from') required String from,
    @Query('to') required String to,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.salesByProduct)
  Future<Map<String, dynamic>> getSalesByProduct({
    @Query('from') required String from,
    @Query('to') required String to,
    @Query('limit') int limit = 5,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.salesByChannel)
  Future<Map<String, dynamic>> getSalesByChannel({
    @Query('from') required String from,
    @Query('to') required String to,
    @Query('branchId') String? branchId,
  });

  @GET(ApiEndpoints.salesByBranch)
  Future<Map<String, dynamic>> getSalesByBranch({
    @Query('from') required String from,
    @Query('to') required String to,
  });
}
