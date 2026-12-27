# OmniRetail Mobile: cấu trúc và cách chạy

## Giới thiệu

OmniRetail Mobile là ứng dụng Flutter dùng chung API/backend với web. App hiện có các luồng đăng nhập, quản lí cửa hàng, sản phẩm, đơn hàng, khách hàng, tồn kho, báo cáo và hồ sơ.

## Cấu trúc mã nguồn

```text
lib/
├── main.dart, main_dev.dart, main_staging.dart  # Điểm chạy theo flavor
├── my_app.dart                                  # Widget gốc, theme, router
├── flavor_config.dart                           # Kiểu flavor
├── env.dart                                      # Đọc REST_API_ENDPOINT
├── navigation/                                   # Tên route và cấu hình GoRouter
├── features/                                     # Màn hình và logic theo tính năng
│   ├── authentication/                           # Đăng nhập, đăng ký, phiên, quyền
│   ├── tenant/                                   # Tạo cửa hàng
│   ├── home/                                     # Trang tổng quan
│   ├── product_management/                       # Sản phẩm và quét mã
│   ├── order_management/                         # Danh sách, lọc, chi tiết đơn
│   ├── customer_management/                      # Khách hàng và chi tiết
│   ├── inventory_management/                     # Tồn kho, điều chỉnh, kiểm kê
│   ├── inventory_alert/                          # Cảnh báo tồn thấp
│   ├── report/                                   # Báo cáo
│   ├── profile/                                  # Hồ sơ, đổi chi nhánh, đăng xuất
│   └── notification/, more/, onboarding/         # Thông báo và màn hình bổ trợ
├── core/
│   ├── api/                                      # Retrofit API, endpoint, DTO, parse
│   ├── dio/                                      # Dio và gắn access token
│   ├── di/                                       # GetIt/Injectable dependency injection
│   └── storage/                                  # Token và tuỳ chọn lưu cục bộ
├── common/                                       # Widget, theme, tiện ích dùng chung
├── generated/, gen/, l10n/                       # Mã và bản địa hoá được sinh
```

Các tính năng thường theo cấu trúc `*_page.dart` (UI), `*_cubit.dart` (logic/trạng thái) và `*_state.dart` (state/model). Không phải tính năng nào cũng có đủ cả ba loại file.

### File nên biết

| File | Vai trò |
| --- | --- |
| `lib/main_dev.dart`, `lib/main_staging.dart`, `lib/main.dart` | Khởi động app tương ứng dev, staging, production |
| `lib/my_app.dart` | Cấu hình app và gắn GoRouter |
| `lib/navigation/app_routes.dart` | Đăng kí route và kiểm tra permission trước khi mở màn |
| `lib/core/api/api_endpoints.dart` | Đường dẫn API theo service |
| `lib/core/api/api_service.dart` | Khai báo request Retrofit; file `.g.dart` là code sinh |
| `lib/core/dio/auth_interceptor.dart` | Thêm Bearer token cho request cần đăng nhập |
| `lib/core/di/di.dart` | Khởi tạo dependency injection |
| `lib/features/authentication/data/repository/authentication_repository.dart` | Đăng nhập, lưu phiên, nạp hồ sơ, quyền và chi nhánh hiện hành |
| `lib/core/storage/storage_repository.dart` | Lưu access/refresh token và chi nhánh đang chọn |
| `pubspec.yaml` | SDK và package Flutter |

## Yêu cầu môi trường

- Flutter `3.41.7` và Dart `3.11.5`.
- Khuyến nghị dùng [FVM](https://fvm.app/) để chọn đúng Flutter version.
- Backend/API gateway có thể truy cập từ thiết bị hoặc emulator.

## Cài đặt và chạy

Mở PowerShell tại thư mục repo:

```powershell
fvm install 3.41.7
fvm flutter pub get
```

Tạo file cấu hình dev nếu chưa có, rồi sửa `REST_API_ENDPOINT` cho đúng API gateway của môi trường:

```powershell
if (-not (Test-Path .env.dev)) { Copy-Item .env.sample .env.dev }
```

Chạy bản dev:

```powershell
fvm flutter run --flavor dev --target lib/main_dev.dart --dart-define-from-file=.env.dev
```

Nếu không truyền `REST_API_ENDPOINT`, app dùng mặc định trong `lib/env.dart`: Android emulator gọi `10.0.2.2:8080`; web/iOS gọi `localhost:8080`. Thiết bị thật cần địa chỉ máy/API có thể truy cập được.

### Staging và production

README hiện quy định các lệnh sau. Tạo và cấu hình `.env.staging` hoặc `.env` trước khi chạy; đừng commit các file môi trường này.

```powershell
fvm flutter run --flavor staging --target lib/main_staging.dart --dart-define-from-file=.env.staging
fvm flutter run --flavor production --target lib/main.dart --dart-define-from-file=.env
```

### Sinh lại code

Sau khi thay đổi Retrofit annotations, Injectable, JSON model hoặc generator inputs:

```powershell
fvm dart run build_runner build --delete-conflicting-outputs
```

Lệnh này cập nhật các file sinh như `api_service.g.dart` và `di.config.dart`. Các file sinh đang bị git ignore; sửa file Dart nguồn tương ứng thay vì chỉnh file sinh.

### Chạy test

```powershell
fvm flutter test
```

## Ghi chú khi phát triển

- API base URL được truyền qua `REST_API_ENDPOINT` và đọc tại `lib/env.dart`.
- Khai báo route ở `lib/navigation/app_routes.dart`; route có thể kiểm tra quyền qua `AuthenticationRepository.hasPermission`.
- Request API mới thường cần cập nhật `api_endpoints.dart`, khai báo method trong `api_service.dart`, rồi chạy code generation.
- Các file `.env`, `.env.dev`, `.env.staging` và build artifacts không đưa vào git theo `.gitignore`.
