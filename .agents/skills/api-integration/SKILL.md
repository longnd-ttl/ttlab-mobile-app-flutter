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

```dart
Future<OrderModel> createOrder(CreateOrderRequest request) async {
  final res = await _client.request(
    () => _dio.post('/orders', data: request.toJson()),
  );
  return OrderModel.fromJson(res.data as Map<String, dynamic>);
}
```

- Tham số nhiều hơn 2 thì dùng named parameters.
- Path và query không được hardcode base url — base url nằm ở `core/config`.
- Mọi lời gọi Dio đi qua `ApiClient.request` trong `core/network`. Đây là nơi
  duy nhất đổi `DioException` thành `ApiException`; nếu gọi `_dio` trực tiếp thì
  thứ bay lên controller vẫn là `DioException` và mọi kiểm tra
  `e is ApiException` sẽ sai (xem skill `logging`, Luật 2).
- Không `try/catch` ở đây (xem skill `logging`). Lỗi để bay thẳng lên controller.
- Không log response ở đây; logging do interceptor đảm nhiệm.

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
ApiClient.request → *Api.createOrder → *Repository.createOrder
  → AsyncValue.guard → state.hasError → UI
```

Controller là nơi duy nhất quyết định hiển thị lỗi thế nào:

```dart
state = await AsyncValue.guard(() => repo.createOrder(request));
```

Khi cần phân biệt loại lỗi, kiểm tra trên `ApiException`:

```dart
if (e is ApiException && e.statusCode == 401) {
  ref.read(authControllerProvider.notifier).logout();
}
```

### Lỗi tạm thời: `isTransient`

`ApiException` có cờ `isTransient` cho biết gọi lại sau một lúc **có thể**
thành công: timeout, mất kết nối, hoặc server trả 5xx. Lỗi 4xx và lỗi nghiệp vụ
không phải lỗi tạm thời: gọi lại bao nhiêu lần cũng ra kết quả như nhau. Cờ này
được tính một lần trong `ApiException.fromDio`, và chỉ dùng cho chính sách
retry của provider (xem skill `riverpod-state`, mục Retry khi provider lỗi).

```dart
// lib/core/network/api_exception.dart
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.isTransient = false});

  final String message;
  final int? statusCode;
  final bool isTransient;
}

bool _isTransient(DioException e) => switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      DioExceptionType.badResponse => (e.response?.statusCode ?? 0) >= 500,
      _ => false,
    };
```

`ApiException.fromDio(e)` truyền `isTransient: _isTransient(e)` khi tạo lỗi.

Không tự viết vòng lặp gọi lại API trong `data/` hay `repository/`. Thử lại là
việc của `providerRetry`, hoặc của người dùng bấm "Thử lại".

Không bắt lỗi rồi trả về `null` hoặc list rỗng để "cho qua" — làm vậy UI sẽ
hiển thị trạng thái trống thay vì báo lỗi cho người dùng.
