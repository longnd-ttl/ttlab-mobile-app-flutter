---
name: api-integration
description: Dùng khi thêm hoặc sửa một API endpoint, viết model từ JSON
  response, hoặc xử lý lỗi mạng. Áp dụng cho mọi thay đổi trong lớp data.
---

# Thêm API vào lớp data

## Nguyên tắc cốt lõi

**Một hàm trong class `*Api` chỉ được gọi đúng một endpoint.** Nếu một màn hình
cần dữ liệu từ nhiều endpoint, việc ghép dữ liệu nằm ở `repository`, không phải
ở đây.

## Checklist khi thêm endpoint

1. Thêm hàm vào `lib/features/<feature>/data/<feature>_api.dart`.
2. Tạo model tương ứng trong `data/models/`.
3. Nếu repository cần dùng, thêm hàm tương ứng ở lớp repository.
4. Viết unit test cho hàm repository với api đã mock.
5. Cập nhật `FEATURE.md` của feature: thêm dòng vào bảng **API sử dụng**, sửa
   mục **Luồng chức năng** nếu endpoint mới làm luồng khác đi, và nếu thay đổi
   này làm đổi hành vi thì ghi thêm vào mục **Lịch sử thay đổi** của đúng quy
   tắc bị ảnh hưởng (xem skill `feature-doc`).

## Viết hàm api

Class `*Api` chỉ nhận `ApiClient`, không nhận `Dio`:

```dart
class OrderApi {
  const OrderApi(this._client);

  final ApiClient _client;

  Future<OrderModel> createOrder(CreateOrderRequest request) async {
    final data = await _client.post('/orders', data: request.toJson());
    return OrderModel.fromJson(data! as Map<String, dynamic>);
  }

  Future<List<OrderModel>> getOrders({required int page}) async {
    final data = await _client.get('/orders', queryParameters: {'page': page});
    final items = (data! as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

@riverpod
OrderApi orderApi(Ref ref) => OrderApi(ref.watch(apiClientProvider));
```

- `ApiClient` (`core/network/api_client.dart`) có `get`, `post`, `put`,
  `patch`, `delete`. Mỗi hàm trả về **trường `data` của envelope** server, đã
  bóc sẵn — không viết `res.data['data']`.
- Endpoint gọi trước khi đăng nhập (login, gửi OTP, quên mật khẩu) truyền
  `auth: false` để không gắn access token và không kích hoạt refresh khi 401.
- Tham số nhiều hơn 2 thì dùng named parameters.
- Path và query không được hardcode base url — base url nằm ở `core/config`
  (`--dart-define=API_BASE_URL=...`).
- Không inject `Dio` vào `*Api`. `ApiClient` là nơi duy nhất đổi
  `DioException` thành `ApiException`; nếu gọi Dio trực tiếp thì thứ bay lên
  controller vẫn là `DioException` và mọi kiểm tra `e is ApiException` sẽ sai
  (xem skill `logging`, Luật 2).
- Không `try/catch` ở đây (xem skill `logging`). Lỗi để bay thẳng lên controller.
- Không log response ở đây; logging do interceptor đảm nhiệm.

### Định dạng response của BE

Thành công:

```json
{ "code": 200, "message": "OK", "data": { } }
```

Danh sách có phân trang nằm trong `data`:

```json
{ "items": [], "totalItems": 120, "totalPages": 12, "timestamp": 1735689600 }
```

Lỗi (HTTP 4xx / 5xx):

```json
{
  "code": 400,
  "message": "Bad Request",
  "errors": [
    {
      "key": "point",
      "errorCode": 1001,
      "message": "Not enough points",
      "errorKey": "point.error.point.notEnoughPoints",
      "value": null,
      "errorFieldValues": null
    }
  ]
}
```

`ApiException.fromDio` đọc body lỗi này thành `code`, `message` và
`errors: List<ApiErrorDetail>`. Body lạ (chuỗi, rỗng, field sai kiểu) không làm
nó ném lỗi: field không đọc được thì bỏ qua.

## Viết model

Dùng `freezed` 4.x + `json_serializable`. Class luôn khai báo `abstract class`
(hoặc `sealed class` cho union): từ freezed 3, viết `class` trơn sẽ báo lỗi
thiếu implementation sau khi chạy `build_runner`.

```dart
@freezed
abstract class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    required int totalAmount,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @Default([]) List<OrderItemModel> items,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
}
```

- Field nullable chỉ khi API thật sự có thể trả null. Mặc định dùng `@Default`
  cho list/bool để tránh null check rải rác ở UI.
- Tên field trong Dart luôn camelCase, map sang JSON bằng `@JsonKey(name:)`.
- Không đặt method xử lý nghiệp vụ trong model; chỉ cho phép getter thuần tuý
  (ví dụ `bool get isPaid => status == 'paid';`).

Chạy lại codegen sau khi sửa model:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Xử lý lỗi

Khi một lời gọi api lỗi, `await` trong hàm api ném ngay tại dòng đó. Hàm api và
hàm repository không có `try/catch` nên chúng thoát luôn — **các dòng phía sau
không chạy, biến nhận kết quả không bao giờ được gán, và không có giá trị `null`
hay mặc định nào được dùng thay**. Lỗi đi thẳng lên controller:

```
ApiClient.post → *Api.createOrder → *Repository.createOrder
  → AsyncValue.guard → state.hasError → UI
```

Controller là nơi duy nhất quyết định hiển thị lỗi thế nào:

```dart
state = await AsyncValue.guard(() => repo.createOrder(request));
```

Khi cần phân biệt loại lỗi, kiểm tra trên `ApiException`. Rẽ nhánh theo
`errorKey` của BE, **không** theo `message` (message có thể đổi hoặc được dịch):

```dart
final error = state.error;
if (error is ApiException &&
    error.hasErrorKey('point.error.point.notEnoughPoints')) {
  // show the top-up dialog
}
```

```dart
// lib/core/network/api_exception.dart
enum ApiErrorType {
  timeout,         // never reached the server, no side effect
  receiveTimeout,  // server got it, side effect may have happened
  noConnection,
  cancelled,
  badResponse,     // non-2xx, see statusCode / code / errors
  unknown,
}

class ApiException implements Exception {
  final ApiErrorType type;
  final int? statusCode;            // HTTP status
  final int? code;                  // `code` in the BE body
  final String? message;            // `message` in the BE body
  final List<ApiErrorDetail> errors; // `errors` in the BE body

  bool get isTransient;
  bool hasErrorKey(String errorKey);
}
```

- `ApiException` **không chứa chuỗi hiển thị**. UI đổi `type` / `errorKey`
  sang text qua localization. Không hiển thị thẳng `message` của server.
- `receiveTimeout` nghĩa là server có thể đã xử lý xong (đã trừ điểm, đã tạo
  đơn). Với API có tác dụng phụ, đừng báo "chưa thực hiện" — tải lại dữ liệu
  để kiểm tra.
- `cancelled` là do app tự huỷ (`CancelToken`), không hiển thị lỗi.
- **Không tự xử lý 401 trong controller.** `AuthInterceptor` đã refresh token
  và gọi lại request. Khi refresh token cũng hết hạn, nó xoá token và đặt
  `sessionExpiryControllerProvider` thành `true`; router lắng nghe provider
  này để đưa về màn đăng nhập. Controller nhận được 401 nghĩa là phiên đã hết,
  chỉ cần hiện lỗi như bình thường.

### Lỗi tạm thời: `isTransient`

`isTransient` cho biết gọi lại sau một lúc **có thể** thành công: `timeout`,
`receiveTimeout`, `noConnection`, hoặc `badResponse` với status ≥ 500. Lỗi 4xx
và lỗi nghiệp vụ không phải lỗi tạm thời: gọi lại bao nhiêu lần cũng ra kết quả
như nhau. Cờ này chỉ dùng cho chính sách retry của provider (xem skill
`riverpod-state`, mục Retry khi provider lỗi).

### `core/network` có gì

| File | Vai trò |
|---|---|
| `api_client.dart` | `get`/`post`/`put`/`patch`/`delete`, bóc envelope, đổi lỗi sang `ApiException` |
| `api_exception.dart`, `api_error_detail.dart` | Kiểu lỗi duy nhất ra khỏi `data/` |
| `interceptors/auth_interceptor.dart` | Gắn `Bearer`, refresh trước 30 s khi sắp hết hạn, refresh một lần cho nhiều 401 đồng thời rồi gọi lại request |
| `interceptors/error_interceptor.dart` | Log mỗi lỗi mạng đúng một lần (4xx: `w`, còn lại: `e`) |
| `interceptors/time_zone_interceptor.dart` | Gắn `x-timezone`, tính lại cho từng request vì múi giờ đổi khi app vẫn mở |
| `auth/` | `AuthTokens`, `TokenStorage` (secure storage), `TokenRefresher`, `SessionExpiryController` |
| `client_headers.dart` | Header cố định `x-client-*`, `x-current-version` |
| `network_providers.dart` | `dioProvider`, `apiClientProvider`, `tokenStorageProvider` |
| `log_viewer/` | `LogViewerInterceptor` gửi request / response / lỗi sang app Log Viewer trên máy dev; chỉ có ở `APP_ENV` dev và stg (xem `lib/features/log_viewer/FEATURE.md`) |
| `provider_retry.dart` | Chính sách retry cho `ProviderScope` |

Thứ tự interceptor: `TimeZoneInterceptor`, `AuthInterceptor`, `LogViewerInterceptor`
(chỉ dev, stg), rồi `ErrorInterceptor` (luôn đứng cuối). Không thêm interceptor nào khác log
body / header: body và header chứa token và dữ liệu cá nhân. `LogViewerInterceptor`
là ngoại lệ duy nhất — nó không ghi ra log của app mà chỉ gửi tới địa chỉ dev tự
nhập, và không có trong bản prod.

Không tự viết vòng lặp gọi lại API trong `data/` hay `repository/`. Thử lại là
việc của `providerRetry`, hoặc của người dùng bấm "Thử lại".

Không bắt lỗi rồi trả về `null` hoặc list rỗng để "cho qua" — làm vậy UI sẽ
hiển thị trạng thái trống thay vì báo lỗi cho người dùng.
