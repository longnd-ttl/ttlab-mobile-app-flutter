---
name: riverpod-state
description: Quy tắc dùng Riverpod trong app này — viết controller/notifier,
  khai báo provider, xử lý AsyncValue, ref.watch vs ref.read, autoDispose.
  Dùng khi viết hoặc sửa bất kỳ provider, controller hay state nào.
---

# Riverpod — quy tắc của team

Luôn dùng **codegen** (`riverpod_annotation` + `build_runner`). Không viết tay
`StateNotifierProvider`, `ChangeNotifierProvider`, `StateProvider`.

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

Khi muốn giữ dữ liệu cũ trong lúc loading (tránh màn hình nhảy trắng):

```dart
state = const AsyncValue<CartModel>.loading().copyWithPrevious(state);
```

## Lắng nghe state trong widget

```dart
// Show a snackbar on error - use listen, never watch + if
ref.listen<AsyncValue<CartModel>>(cartControllerProvider, (prev, next) {
  if (next.hasError && !next.isLoading) {
    showAppSnackBar(context, next.error.toString());
  }
});
```

## Tối ưu rebuild

Chỉ watch đúng phần cần dùng:

```dart
final count = ref.watch(
  cartControllerProvider.select((s) => s.valueOrNull?.items.length ?? 0),
);
```

## Sau khi sửa provider

```bash
dart run build_runner build --delete-conflicting-outputs
```

Nếu quên bước này, các file `*.g.dart` sẽ lệch và `flutter analyze` báo lỗi.
