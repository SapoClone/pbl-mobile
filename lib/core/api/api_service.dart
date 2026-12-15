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

  @GET('${ApiEndpoints.products}/{id}')
  Future<Map<String, dynamic>> getProduct(@Path('id') String id);

  @GET('${ApiEndpoints.productAttributes}/{id}/attributes')
  Future<Map<String, dynamic>> getProductAttributes(@Path('id') String id);

  @GET(ApiEndpoints.stockLevels)
  Future<Map<String, dynamic>> getStockLevels({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('level') String? level,
    @Query('branchId') String? branchId,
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

  @GET(ApiEndpoints.orders)
  Future<Map<String, dynamic>> getOrders({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('branchId') String? branchId,
  });

  @GET('${ApiEndpoints.orders}/{id}')
  Future<Map<String, dynamic>> getOrder(@Path('id') String id);

  @GET(ApiEndpoints.customers)
  Future<Map<String, dynamic>> getCustomers({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
  });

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

  @GET(ApiEndpoints.dashboardTopProducts)
  Future<Map<String, dynamic>> getDashboardTopProducts({
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('branchId') String? branchId,
    @Query('limit') int limit = 5,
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
  });

  @GET(ApiEndpoints.salesByChannel)
  Future<Map<String, dynamic>> getSalesByChannel({
    @Query('from') required String from,
    @Query('to') required String to,
  });

  @GET(ApiEndpoints.salesByBranch)
  Future<Map<String, dynamic>> getSalesByBranch({
    @Query('from') required String from,
    @Query('to') required String to,
  });
}
