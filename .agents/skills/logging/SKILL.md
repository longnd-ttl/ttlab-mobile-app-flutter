---
name: logging
description: Quy tắc về log và xử lý lỗi trong app này — thế nào là một dòng log
  hữu ích, log tạm phải xoá trước khi commit, cấm log trong catch, ba ranh giới
  duy nhất được bắt exception, cách dùng AppLogger theo tag. Dùng khi viết log,
  viết try/catch, xử lý lỗi API, khi debug một bug, hoặc trước khi commit.
---

# Logging và xử lý lỗi

Phân biệt rõ hai loại, vì trộn chúng là nguyên nhân sinh ra log rác:

| Loại | Mức | Vòng đời | Viết ở đâu |
|---|---|---|---|
| **Log tạm khi debug** | `d` | Vài giờ — **phải xoá trước khi commit** | Ưu tiên breakpoint; chỉ viết `AppLogger.d` khi breakpoint không dùng được |
| **Log vận hành** | `w` / `e` | Sống cùng app | Chỉ ở 3 ranh giới xử lý lỗi bên dưới |

Không có loại thứ ba. Một dòng log không thuộc "log vận hành" thì nó là log tạm,
và log tạm không được phép tồn tại trong commit.

## Luật 1 — Không catch nếu không xử lý được

Đây là gốc rễ của log rác. Khi muốn viết `catch (e) { log(e); }`, vấn đề không
phải dòng log mà là **đang catch ở chỗ không xử lý được lỗi**.

```dart
// BAD - swallows the error, the caller cannot tell anything went wrong
try {
  final products = await _api.fetchProducts();
  return products;
} catch (e) {
  AppLogger.e('Product', 'fetch failed', e);
  return [];
}
```

Hậu quả: UI hiện danh sách rỗng, người dùng tưởng "không có sản phẩm", không ai
biết là lỗi mạng.

```dart
// GOOD - let it propagate, the controller turns it into an error state
Future<List<ProductModel>> getProducts() => _api.fetchProducts();
```

Cấm tuyệt đối:

- `catch` rồi chỉ log và đi tiếp.
- `catch` rồi trả `null`, list rỗng, hay giá trị mặc định để "cho qua".
- `catch (e) {}` rỗng.
- `try/catch` trong `data/` và `repository/` — hai lớp này để lỗi bay lên.

Chỉ được bắt khi **thực sự có hành động xử lý**: thử lại, dùng cache thay thế,
đăng xuất khi 401, hoặc đổi kiểu lỗi rồi ném tiếp (xem Luật 2). Khi đó phải ghi
rõ hành động đó trong code, và được log một dòng ở mức `warning`.

## Luật 2 — Chỉ ba ranh giới được bắt exception

| Ranh giới | Việc phải làm | Log |
|---|---|---|
| `core/network` | Log lỗi mạng, rồi đổi `DioException` → `ApiException` và ném tiếp | **Log đúng một lần ở đây** cho mọi lỗi mạng |
| Controller (`AsyncValue.guard`) | Đưa lỗi vào state để UI hiển thị | Không log — `core/network` đã log |
| Global handler (`main.dart`) | Gửi lên crash reporting | Log + report |

Vì mọi lỗi đều đi qua ba cửa này, **không còn lý do nào để log trong `catch`
rải rác**. Nếu thấy cần log ở chỗ thứ tư, nghĩa là đang catch sai chỗ.

### `core/network` làm hai việc, ở hai chỗ

Ranh giới này chia làm hai bước. Phải đủ cả hai thì `ApiException` mới tới được
controller.

**Bước 1 — `ErrorInterceptor`: chỉ log, rồi để lỗi đi tiếp.**

```dart
// lib/core/network/interceptors/error_interceptor.dart
@override
void onError(DioException err, ErrorInterceptorHandler handler) {
  final exception = ApiException.fromDio(err);
  final request = err.requestOptions;
  final summary = '${request.method} ${request.path} failed: $exception';
  switch (exception) {
    case ApiException(type: ApiErrorType.cancelled):
      break;
    case ApiException(statusCode: final int status)
        when status >= 400 && status < 500:
      AppLogger.w(_tag, summary);
    default:
      AppLogger.e(_tag, summary, exception, err.stackTrace);
  }
  handler.reject(err.copyWith(error: exception));
}
```

- 4xx là phản hồi hợp lệ của server (sai input, hết điểm…) nên log `w`, không
  phải `e`. Timeout, mất mạng, 5xx log `e`. Request bị huỷ không log.
- Chỉ log method, path và `ApiException.toString()` (type, status, code,
  errorKey). Không log header, query, body.
- `ErrorInterceptor` luôn là interceptor **cuối cùng**, sau `AuthInterceptor`,
  để lỗi đã được refresh + gọi lại thành công không bị log.

`handler.reject` giữ nguyên trạng thái lỗi của request: Future vẫn hoàn tất với
lỗi, nên `await` ở lớp trên vẫn ném và `data/` với `repository/` không phải biết
gì. Nhưng thứ ném ra **vẫn là một `DioException`** — `ApiException` chỉ nằm
trong thuộc tính `.error` của nó. Nếu dừng ở đây thì mọi kiểm tra
`error is ApiException` ở controller và UI đều sai. Vì vậy cần bước 2.

**Bước 2 — `ApiClient`: đổi kiểu lỗi.**

```dart
// lib/core/network/api_client.dart
Future<Object?> _send(Future<Response<Object?>> Function() send) async {
  try {
    final body = (await send()).data;
    return body is Map<String, dynamic> && body.containsKey('data')
        ? body['data']
        : body;
  } on DioException catch (e) {
    final error = e.error;
    Error.throwWithStackTrace(
      error is ApiException ? error : ApiException.fromDio(e),
      e.stackTrace,
    );
  }
}
```

Đây là ngoại lệ hợp lệ duy nhất của Luật 1, vì `catch` ở đây **có xử lý**: đổi
kiểu lỗi rồi ném tiếp chứ không nuốt. Nhờ bước này, thứ bay lên `data/` →
`repository/` → controller đúng là `ApiException`.

Mọi hàm trong `data/` gọi qua `ApiClient`, không cầm `Dio`:

```dart
Future<UserModel> login(String email, String password) async {
  final data = await _client.post(
    '/auth/login',
    data: {'email': email, 'password': password},
    auth: false,
  );
  return UserModel.fromJson(data! as Map<String, dynamic>);
}
```

### Cấm biến lỗi thành thành công giả

`handler.resolve(Response(...))` trong `onError` làm request được coi là **thành
công**: `await` ở lớp trên trả về bình thường và code chạy tiếp với dữ liệu rỗng.

```dart
// BAD - every API in the app silently succeeds with empty data
handler.resolve(Response(requestOptions: err.requestOptions, data: {}));
```

Hậu quả tệ hơn một `catch` nuốt lỗi, vì nó nuốt ở tầng hạ tầng nên dính mọi API
trong app. Trong `onError` chỉ được dùng `handler.reject`, hoặc `handler.next`
khi muốn interceptor phía sau xử lý tiếp. Ngoại lệ duy nhất: retry sau khi
refresh token thành công — khi đó `resolve` trả về response **thật** của lần gọi
lại, không phải response bịa ra, và dòng `resolve` phải có comment
`// token-retry: <lý do>` ngay phía trên (xem `AuthInterceptor`).

### Global handler

```dart
// main.dart
void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        final error = _unwrap(details.exception);
        AppLogger.e('Flutter', error.toString(), error, details.stack);
      };
      runApp(const ProviderScope(retry: providerRetry, child: App()));
    },
    (error, stack) {
      final cause = _unwrap(error);
      AppLogger.e('Uncaught', cause.toString(), cause, stack);
    },
  );
}

// Riverpod wraps the real error in a ProviderException when a widget calls
// requireValue on a failed provider; log the cause, not the wrapper.
Object _unwrap(Object error) =>
    error is ProviderException ? _unwrap(error.exception) : error;
```

- `ProviderException` import từ `package:flutter_riverpod/misc.dart`.
- Giữ `FlutterError.presentError(details)`: thiếu dòng này thì lỗi framework
  (overflow, lỗi trong `build`) không còn in ra terminal của `flutter run`,
  vì `AppLogger` ghi qua `dart:developer`, chỉ hiện trong DevTools.
- `retry: providerRetry` giới hạn việc Riverpod tự thử lại provider lỗi (xem
  skill `riverpod-state`, mục Retry khi provider lỗi). Mỗi lần thử lại là một
  request thật nên interceptor log mỗi lần một dòng; đó không phải log trùng.

## Luật 3 — Log tạm phải bị xoá trước khi commit

`AppLogger.d` là **log tạm**: viết ra để soi một bug cụ thể, dùng xong thì xoá.
Không có chuyện "để lại cho lần sau" — lần sau người khác đọc sẽ không biết dòng
log đó đang theo dõi cái gì, và nó chỉ còn là rác.

### Log vô ích — xoá ngay, không tranh luận

```dart
// BAD - says nothing a breakpoint would not say better
AppLogger.d('Order', 'start');
AppLogger.d('Order', 'here');
AppLogger.d('Order', '=== check 1 ===');
AppLogger.d('Order', 'cancelOrder called');

// BAD - dumps a whole object: unreadable, and may leak user data
AppLogger.d('Order', 'orders: $orders');
AppLogger.d('Order', 'response: $data');

// BAD - fires on every rebuild, drowns the console
@override
Widget build(BuildContext context) {
  AppLogger.d('Order', 'build');
  ...
}

// BAD - one line per item
for (final item in items) {
  AppLogger.d('Order', 'item ${item.id}');
}
```

Cách nhận diện: **xoá dòng log đó đi, nếu không mất thông tin nào cần cho việc
điều tra thì nó là log vô ích.** Cấm log trong `build()`, trong vòng lặp, và
trong callback chạy mỗi frame — số lượng log lớn làm mất luôn dòng log có ích.

### Không log trùng

Một sự kiện chỉ được log ở **đúng một tầng**. Lỗi mạng đã được interceptor log
thì repository, controller và UI không log lại: ba dòng cho cùng một lỗi làm
người đọc tưởng có ba lỗi khác nhau.

### Khi thực sự cần giữ lại một log tạm

Trường hợp hiếm: luồng chỉ tái hiện được trên máy thật, hoặc callback async
không đặt breakpoint được. Khi đó đánh dấu ngay phía trên dòng log, hoặc ở cuối
chính dòng đó, kèm **lý do và thời hạn**:

```dart
// log-keep: TTL-1234 webhook thanh toán về chậm, theo dõi tới hết 12/2026
AppLogger.d('Payment', 'callback for order 8f21c arrived with status "pending"');
```

Hook pre-commit chặn mọi `AppLogger.d` mới **trừ** dòng được đánh dấu như trên.
Dấu này là lời hứa sẽ xoá, không phải giấy phép vĩnh viễn — người review có
quyền yêu cầu bỏ.

## Luật 4 — Chỉ dùng AppLogger, cấm print

- Cấm `print()`, `debugPrint()`, `log()` gọi trực tiếp từ `dart:developer`.
- `avoid_print` đã được bật thành **error** trong `analysis_options.yaml`, nên
  `flutter analyze` sẽ fail.
- Mọi log đi qua `core/utils/app_logger.dart`, luôn kèm **tag là tên feature**.

```dart
AppLogger.d('ProductList', 'loaded ${items.length} items');
AppLogger.w('Auth', 'token refresh failed, falling back to logout');
AppLogger.e('Network', 'GET /products failed', error, stackTrace);
```

Mức log:

| Mức | Dùng khi |
|---|---|
| `d` (debug) | Thông tin chỉ có ích khi đang phát triển. Tự động im ở release |
| `w` (warning) | Có chuyện bất thường nhưng app vẫn xử lý được |
| `e` (error) | Lỗi thật, cần điều tra |

Không có mức `info` — thực tế nó luôn bị dùng bừa thành `debug`.

### Nội dung một dòng log hữu ích

Một dòng log chỉ đáng giữ khi đọc **một mình nó**, không cần nhìn code xung
quanh, vẫn hiểu được chuyện gì vừa xảy ra. Bốn yêu cầu:

1. **Tag đúng tên feature**, để lọc được qua `enabledTags`.
2. **Nêu sự kiện, không nêu vị trí**: "token refresh failed", không phải
   "in refreshToken".
3. **Có định danh tra cứu được**: orderId, status code, tên trạng thái. Không
   dump cả object hay cả list.
4. **Nói luôn hệ quả** nếu có: sau sự kiện đó app làm gì tiếp.

```dart
// BAD - which token? failed how? what happens now?
AppLogger.w('Auth', 'refresh error');

// GOOD - event, identifier, consequence
AppLogger.w('Auth', 'token refresh failed with 401, logging the user out');
```

## Luật 5 — Lọc log theo feature đang làm

`AppLogger` chỉ in log mức `d` cho các tag nằm trong `enabledTags`. Mặc định
danh sách này **rỗng**, nên log debug im lặng hoàn toàn. Khi fix bug ở một
feature, bật đúng tag đó và log của các feature khác không làm nhiễu.

```dart
// core/utils/app_logger.dart
abstract final class AppLogger {
  /// Tags whose debug logs are printed. Keep this list EMPTY on commit.
  static const Set<String> enabledTags = {};

  static void d(String tag, String message) {
    if (!kDebugMode || !enabledTags.contains(tag)) return;
    developer.log(message, name: tag, level: 500);
  }

  static void w(String tag, String message) {
    developer.log(message, name: tag, level: 900);
  }

  static void e(String tag, String message,
      [Object? error, StackTrace? stackTrace]) {
    developer.log(message,
        name: tag, level: 1000, error: error, stackTrace: stackTrace);
    // TODO(team): forward to crash reporting - TTL-0001
  }
}
```

`enabledTags` **phải rỗng khi commit**. Đây là dòng duy nhất cần dọn sau khi
debug, thay vì đi tìm hàng chục dòng `print` rải rác.

## Luật 6 — Debug bằng breakpoint, không bằng log

Khi cần soi giá trị lúc chạy, ưu tiên breakpoint: thấy được toàn bộ biến trong
scope thay vì chỉ thứ đoán trước là cần in. Chỉ dùng `AppLogger.d` khi
breakpoint không dùng được (vòng lặp nhiều vòng, callback async, lỗi chỉ xuất
hiện trên máy thật).

## Luật 7 — Không log dữ liệu nhạy cảm

Cấm log: mật khẩu, token, OTP, số điện thoại, email, số thẻ, body đầy đủ của
request đăng nhập. Interceptor chỉ log method, path, status code, `code` và `errorKey`.

## Checklist trước khi commit

1. **Đã xoá hết log tạm**: không còn `AppLogger.d` nào mình thêm trong diff,
   trừ dòng có `// log-keep:` kèm lý do và thời hạn.
2. **Không còn log vô ích**: `'start'`, `'here'`, tên hàm, log trong `build()`,
   log trong vòng lặp, log dump cả object.
3. Không có `print(` / `debugPrint(` nào trong diff.
4. `AppLogger.enabledTags` đang rỗng.
5. Không có log trùng — một sự kiện chỉ log ở một tầng.
6. Mọi log còn lại đạt 4 yêu cầu ở mục "Nội dung một dòng log hữu ích".
7. Không có `catch` nào chỉ log rồi đi tiếp.
8. Không có `try/catch` mới trong `data/` hoặc `repository/`.
9. Không có `handler.resolve` nào trong `onError` ngoài nhánh retry token.
10. Không log mật khẩu, token, OTP, số điện thoại, email, số thẻ.

Định dạng commit message: xem skill `commit-message`.

Đọc lại diff một lượt **chỉ để tìm log sót** — đây là bước riêng, không gộp vào
lần review code.

Hook `tool/git-hooks/pre-commit` chặn tự động mục 1, 3 và 4. Cài một lần:

```bash
git config core.hooksPath tool/git-hooks
```
