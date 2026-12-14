---
name: riverpod-state
description: Quy tắc dùng Riverpod trong app này — viết controller/notifier,
  khai báo provider, xử lý AsyncValue, state bất biến, ref.watch vs ref.read,
  autoDispose. Dùng khi viết hoặc sửa bất kỳ provider, controller hay state nào.
---

# Riverpod — quy tắc của team

Dự án dùng **Riverpod 3** (`flutter_riverpod` 3.x, `riverpod_annotation` /
`riverpod_generator` 4.x). Tài liệu, ví dụ hay câu trả lời viết cho Riverpod 2
có thể dùng API đã bị bỏ: kiểm tra lại trước khi chép.

Mọi provider viết bằng **codegen** (`@riverpod` + `build_runner`). Không viết
tay provider nào, kể cả `Provider`, `NotifierProvider`, `FutureProvider`, chứ
không riêng `StateNotifierProvider`, `ChangeNotifierProvider`, `StateProvider`.
Trộn hai kiểu dễ sai vì provider viết tay mặc định **không** `autoDispose`,
còn codegen mặc định **có**.

## Chọn loại provider

| Tình huống | Dùng |
|---|---|
| Service/repository không có state | `@riverpod Xxx xxx(Ref ref) => ...` |
| Màn hình có state bất đồng bộ | `@riverpod class XxxController extends _$XxxController` với `build()` trả `Future<T>` |
| State đồng bộ (filter, tab đang chọn, form) | `@riverpod class XxxController extends _$XxxController` với `build()` trả `T` |
| Dữ liệu phụ thuộc tham số | thêm tham số vào `build()` → provider family tự sinh |

```dart
@riverpod
Future<UserModel> userDetail(Ref ref, String userId) =>
    ref.watch(userRepositoryProvider).getUser(userId);
// usage: ref.watch(userDetailProvider('123'))
```

Tham số của provider family là **khoá** để Riverpod tìm lại đúng instance, nên
phải là giá trị ổn định có so sánh bằng giá trị: id, `String`, `int`, enum,
hoặc model `@freezed`. Cấm truyền object có thể bị sửa, hoặc `List` / `Map` tạo
mới trong `build()`: mỗi lần dựng lại sinh ra một khoá mới, provider bị tạo lại
và gọi lại API liên tục.

## Quy tắc bắt buộc

- `ref.watch` **chỉ** trong `build()` của provider hoặc của widget.
  Trong callback (onPressed, onTap, hàm của notifier) luôn dùng `ref.read`.
- Mọi lời gọi repository bên trong action phải bọc `AsyncValue.guard`, không
  try/catch thủ công rồi set state tay.
- Không gán `state` sau khi notifier đã dispose — kiểm tra bằng `ref.mounted`
  nếu có `await` trước lúc gán.
- `autoDispose` là mặc định của codegen. Chỉ thêm `@Riverpod(keepAlive: true)`
  cho state thực sự toàn cục (session, config) và phải giải thích lý do bằng
  comment.
- Không đặt logic nghiệp vụ trong widget. Widget chỉ `watch` state và gọi
  method của controller.
- Không `ref.watch` một provider chỉ để gọi method của nó — dùng `ref.read`.
- Controller không nhận, không giữ `BuildContext`, không điều hướng, không hiện
  snackbar hay dialog. Controller chỉ cập nhật state; widget dùng `ref.listen`
  để điều hướng hoặc hiện thông báo (xem mục Lắng nghe state trong widget).

## State bất biến

State là một giá trị bất biến. Mỗi lần thay đổi phải gán một object **mới**
cho `state`. Riverpod chỉ báo cho widget khi state mới khác state cũ theo
`==`: sửa trực tiếp list hay field bên trong rồi gán lại chính object đó thì
UI không cập nhật, và lỗi này không báo gì cả.

- State có nhiều field (ví dụ danh sách kèm bộ lọc, trang hiện tại) dùng một
  model `@freezed` và đổi bằng `copyWith`.
- List trong state thay bằng list mới, không gọi `add` / `remove` / `sort`
  trên list đang nằm trong state.

```dart
// BAD - mutates the list held by the current state; listeners are not notified
state.value!.items.add(item);
state = AsyncValue.data(state.value!);

// GOOD - builds a new value
final current = state.value;
if (current == null) return;
state = AsyncValue.data(current.copyWith(items: [...current.items, item]));
```

- **Giá trị tính được từ state thì không lưu thành field riêng.** Tổng tiền, số
  đơn chưa xử lý, danh sách đã lọc là getter của model state, hoặc là một
  provider riêng watch controller. Lưu thành field thứ hai thì sớm muộn sẽ lệch
  với dữ liệu gốc.

```dart
@freezed
abstract class CartState with _$CartState {
  const CartState._();
  const factory CartState({required List<CartItemModel> items}) = _CartState;

  int get totalPrice =>
      items.fold<int>(0, (sum, e) => sum + e.price * e.quantity);
}
```

## Gọi action từ widget

Callback truyền **id**, không truyền object lấy từ `ref.watch`. Object bị giữ
lại trong closure là dữ liệu tại lần `build()` trước; người dùng bấm sau khi
state đã đổi thì action chạy trên dữ liệu cũ. Controller dùng id để lấy bản
mới nhất trong state hoặc gửi lên API.

```dart
// BAD - the closure keeps the order object from the previous build
onTap: () => ref.read(orderListControllerProvider.notifier).cancel(order),

// GOOD
onTap: () => ref.read(orderListControllerProvider.notifier).cancel(order.id),
```

## Mẫu controller chuẩn

```dart
@riverpod
class CartController extends _$CartController {
  @override
  Future<CartModel> build() =>
      ref.watch(cartRepositoryProvider).getCart();

  Future<void> addItem(String productId) async {
    final repo = ref.read(cartRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await repo.addItem(productId);
      return repo.getCart();
    });
  }
}
```

Gán `const AsyncValue.loading()` vẫn giữ dữ liệu cũ trong state
(`state.value` còn nguyên). Nhưng `when` mặc định vẫn hiện nhánh `loading`.
Muốn màn hình giữ dữ liệu cũ trong lúc tải lại (tránh nhảy trắng) thì xử lý ở
widget:

```dart
state.when(
  skipLoadingOnReload: true,
  data: (cart) => CartView(cart: cart),
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (e, _) => AppErrorView(...),
);
```

Không dùng `copyWithPrevious`: từ Riverpod 3 đây là API nội bộ.

## Retry khi provider lỗi

Riverpod 3 **tự thử lại** provider có `build()` bị lỗi. Mặc định thử lại tới 10
lần, chờ từ 200 ms tăng dần tới 6,4 s, với mọi `Exception`, kể cả
`ApiException`. Trong lúc chờ thử lại, state là loading (`isLoading` và
`retrying` đều `true`), nên một lỗi 404 hay lỗi nghiệp vụ khiến màn hình xoay
loading khoảng 40 giây rồi mới báo lỗi.

Dự án ghi đè hành vi này **một lần** bằng `providerRetry` trong `core/network`,
truyền vào `ProviderScope` ở `main.dart` (xem skill `logging`, mục Global
handler):

```dart
// lib/core/network/provider_retry.dart
/// Retries a provider whose build() failed with a transient [ApiException]
/// (timeout, no connection, 5xx) up to 3 times, after 1 s, 2 s and 4 s.
/// Any other error reaches the UI at once.
Duration? providerRetry(int retryCount, Object error) {
  if (retryCount >= 3) return null;
  if (error is! ApiException || !error.isTransient) return null;
  return Duration(seconds: 1 << retryCount);
}
```

- `isTransient` của `ApiException`: xem skill `api-integration`, mục Xử lý lỗi.
- Retry chỉ áp cho `build()` của provider. Action của controller bọc
  `AsyncValue.guard` không tự thử lại; nút "Thử lại" trên màn hình lỗi vẫn là
  việc của controller (`ref.invalidateSelf()` hoặc gọi lại action).
- Không đặt `retry:` riêng trên từng provider, trừ khi có lý do và ghi comment.
- Trong unit test luôn tắt retry (xem skill `unit-testing`).

## Lỗi trong state và `ProviderException`

- `AsyncValue.error` và `await provider.future` giữ nguyên lỗi gốc. Lỗi từ
  repository vẫn là `ApiException`, kể cả khi đi qua một provider khác, nên
  kiểm tra `e is ApiException` ở controller và widget là đúng.
- `requireValue` trên state đang lỗi, và đọc một Notifier đồng bộ có `build()`
  bị lỗi, sẽ ném `ProviderException` bọc lỗi gốc (lỗi gốc nằm ở
  `.exception`). Vì vậy không dùng `requireValue` trong action khi state có thể
  đang lỗi; dùng `state.value` và xử lý trường hợp `null`.

## Lắng nghe state trong widget

```dart
// Show a snackbar on error - use listen, never watch + if
ref.listen<AsyncValue<CartModel>>(cartControllerProvider, (prev, next) {
  if (next.hasError && !next.isLoading) {
    showAppSnackBar(context, next.error.toString());
  }
});
```

Điều hướng sau khi action thành công cũng làm bằng `ref.listen` trong widget,
controller không biết tới router:

```dart
ref.listen(createOrderControllerProvider, (prev, next) {
  if (prev?.isLoading == true && next.hasValue && !next.isLoading) {
    OrderDetailRoute(orderId: next.requireValue.id).go(context);
  }
});
```

## Tối ưu rebuild

Widget chỉ cần một phần của state thì watch đúng phần đó bằng `select`.
Watch cả state sẽ dựng lại widget mỗi khi bất kỳ field nào đổi:

```dart
final count = ref.watch(
  cartControllerProvider.select((s) => s.value?.items.length ?? 0),
);
```

- `select` chỉ dựng lại khi giá trị chọn ra khác theo `==`. Vì vậy giá trị đó
  phải là kiểu có so sánh bằng giá trị: số, chuỗi, `bool`, enum, hoặc model
  `@freezed`. Không trả về `List` hay object mới tạo trong selector, vì lần nào
  cũng khác nhau và widget vẫn bị dựng lại.
- Dữ liệu dẫn xuất (tổng tiền, danh sách đã lọc, đã sắp xếp) là getter của
  model state hoặc một provider riêng (xem mục State bất biến), không tính
  trong `build()` của widget.

## Tài nguyên trong provider

Provider tự tạo `Timer`, `StreamSubscription`, `TextEditingController` hay
`ScrollController` thì phải huỷ bằng `ref.onDispose`, ngay sau dòng tạo:

```dart
final sub = ref.watch(socketProvider).messages.listen(_onMessage);
ref.onDispose(sub.cancel);
```

Ô tìm kiếm gọi API phải debounce trong controller, không gọi API theo từng
phím:

```dart
@riverpod
class ProductSearchController extends _$ProductSearchController {
  Timer? _debounce;
  String _latestQuery = '';

  @override
  Future<List<ProductModel>> build() {
    ref.onDispose(() => _debounce?.cancel());
    return Future.value(const []);
  }

  void onQueryChanged(String query) {
    _latestQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      state = const AsyncValue.loading();
      final result = await AsyncValue.guard(
        () => ref.read(productRepositoryProvider).search(query),
      );
      if (ref.mounted && query == _latestQuery) state = result;
    });
  }
}
```

`_debounce?.cancel()` chỉ huỷ được timer chưa chạy, không huỷ được request đang
bay. Gõ "ip", dừng 400 ms, rồi gõ tiếp "iphone 15" là có hai request song song;
request "ip" về sau sẽ ghi đè kết quả mới. Vì vậy chỉ gán `state` khi `query`
vẫn là từ khoá mới nhất.

## Dữ liệu lớn

Parse JSON hoặc xử lý dữ liệu nặng (vài nghìn phần tử trở lên, hoặc đo thấy
khựng) thì chạy bằng `compute()` trong tầng `data`, để không chặn luồng UI.
Hàm truyền vào `compute` phải là hàm top-level hoặc `static`. Dữ liệu nhỏ thì
không dùng: chi phí tạo isolate còn lớn hơn phần tiết kiệm được.

```dart
List<OrderModel> _parseOrders(List<dynamic> items) => items
    .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<OrderModel>> fetchAllOrders() async {
  final data = await _client.get('/orders/export');
  final items = (data! as Map<String, dynamic>)['items'] as List<dynamic>;
  return compute(_parseOrders, items);
}
```

## Sau khi sửa provider

```bash
dart run build_runner build --delete-conflicting-outputs
```

Nếu quên bước này, các file `*.g.dart` sẽ lệch và `flutter analyze` báo lỗi.
