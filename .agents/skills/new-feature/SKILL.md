---
name: new-feature
description: Dùng khi tạo một feature/màn hình mới trong app Flutter này — sinh
  đủ 3 lớp data/repository/presentation, controller Riverpod, route và test theo
  chuẩn của team. Dùng cả khi được yêu cầu "thêm màn hình", "tạo module mới".
---

# Tạo feature mới

## Bước 1 — Hỏi trước khi code

Nếu yêu cầu chưa rõ, hỏi đúng những điểm này rồi mới làm:
tên feature (snake_case), các API cần gọi, màn hình có dạng danh sách hay form,
có cần phân trang / pull-to-refresh không.

## Bước 2 — Sinh cấu trúc

```
lib/features/<feature>/
├── FEATURE.md
├── data/
│   ├── models/<feature>_model.dart
│   └── <feature>_api.dart
├── repository/<feature>_repository.dart
└── presentation/
    ├── controller/<feature>_controller.dart
    ├── pages/<feature>_page.dart
    └── widgets/
```

## Bước 3 — Viết từng lớp

### data/<feature>_api.dart

Một hàm **chỉ gọi đúng một API**, nhận tham số thô, trả về model đã parse.
Không try/catch nuốt lỗi. Class `*Api` chỉ nhận `ApiClient` (không nhận `Dio`):
`ApiClient` bóc sẵn trường `data` của envelope và là nơi duy nhất đổi
`DioException` thành `ApiException` (xem skill `api-integration` và `logging`,
Luật 2).

```dart
class ProductApi {
  const ProductApi(this._client);

  final ApiClient _client;

  Future<List<ProductModel>> fetchProducts({int page = 1}) async {
    final data = await _client.get('/products', queryParameters: {'page': page});
    final items = (data! as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductDetailModel> fetchProductDetail(String id) async {
    final data = await _client.get('/products/$id');
    return ProductDetailModel.fromJson(data! as Map<String, dynamic>);
  }
}

@riverpod
ProductApi productApi(Ref ref) => ProductApi(ref.watch(apiClientProvider));
```

### repository/<feature>_repository.dart

Nơi xử lý dữ liệu. Một hàm được phép gọi nhiều API để phục vụ một mục đích,
rồi ghép kết quả trả về cho controller.

```dart
@riverpod
ProductRepository productRepository(Ref ref) =>
    ProductRepository(ref.watch(productApiProvider));

class ProductRepository {
  ProductRepository(this._api);
  final ProductApi _api;

  /// Calls two APIs and merges the result - this belongs to the repository,
  /// not to the data layer.
  Future<ProductPageData> loadProductPage(String id) async {
    final results = await Future.wait([
      _api.fetchProductDetail(id),
      _api.fetchRelatedProducts(id),
    ]);
    return ProductPageData(
      detail: results[0] as ProductDetailModel,
      related: results[1] as List<ProductModel>,
    );
  }
}
```

### presentation/controller/<feature>_controller.dart

Controller gọi **trực tiếp** hàm của repository. Xem chi tiết quy tắc ở skill
`riverpod-state`.

```dart
@riverpod
class ProductListController extends _$ProductListController {
  @override
  Future<List<ProductModel>> build() =>
      ref.watch(productRepositoryProvider).getProducts();

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(productRepositoryProvider).getProducts(),
    );
  }
}
```

### presentation/pages/<feature>_page.dart

`ConsumerWidget`, `watch` controller và render 3 trạng thái của `AsyncValue`.
Widget **không bao giờ** gọi repository hay api trực tiếp.

```dart
class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productListControllerProvider);
    return Scaffold(
      body: state.when(
        data: (items) => _ProductList(items: items),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorView(
          error: e,
          onRetry: () =>
              ref.read(productListControllerProvider.notifier).refresh(),
        ),
      ),
    );
  }
}
```

### Màu trong page và widget

Mọi màu lấy qua `context.colors.<vai trò>`, không viết `Color(...)`,
`Colors.xxx` (trừ `Colors.transparent`) hay `.withOpacity(...)`. Design có màu
chưa có vai trò thì thêm vai trò vào `AppColors` theo skill `ui-theme`.

### Hiệu năng của page và widget

Bắt buộc với mọi page và widget:

- **Danh sách dài, có phân trang, hoặc không biết trước số phần tử** dùng
  `ListView.builder` / `ListView.separated` / `GridView.builder` / sliver. Cấm
  `ListView(children: items.map(...).toList())` và `Column` bọc trong
  `SingleChildScrollView` cho loại danh sách này: chúng dựng cả những dòng
  chưa hiện trên màn hình. Chỉ dùng `children:` cho danh sách ngắn, cố định.
- **`build()` không làm việc nặng.** Sort, filter, group, format ngày giờ hay
  tiền, regex, `jsonDecode` đều làm sẵn trong repository hoặc controller rồi
  đưa vào state. `build()` chỉ đọc state và dựng widget.
- **Ảnh tải từ mạng hoặc ảnh lớn phải giới hạn kích thước giải mã** bằng
  `cacheWidth` / `cacheHeight` theo kích thước ô hiển thị. Thiếu bước này, ảnh
  4000 px vẫn được giải mã đầy đủ vào ô 80 px và làm máy yếu hết bộ nhớ.
- **Tách phần thay đổi thành widget nhỏ.** Một phần nhỏ của màn hình đổi liên
  tục (bộ đếm, đồng hồ, badge) thì tách thành `ConsumerWidget` riêng và chỉ
  watch đúng field nó cần (xem skill `riverpod-state`, mục Tối ưu rebuild), để
  phần còn lại của màn hình không bị dựng lại.
- **`AnimatedBuilder` / `ValueListenableBuilder` / `StreamBuilder`** truyền phần
  không đổi qua tham số `child:`, không dựng nó bên trong `builder`.
- **Dispose mọi thứ tự tạo trong widget**: `TextEditingController`,
  `ScrollController`, `AnimationController`, `FocusNode`, `Timer`,
  `StreamSubscription`, huỷ trong `dispose()`.

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, i) => ProductTile(product: items[i]),
);

Image.network(product.thumbnailUrl, cacheWidth: 160);
```

Không tự thêm `RepaintBoundary`, `compute()` hay tối ưu nào khác khi chưa đo
được vấn đề. Gặp màn hình giật lag thì đo theo mục **Khi app bị giật lag** trong
`ONBOARDING.md` trước, rồi mới sửa.

## Bước 4 — Viết FEATURE.md

Tạo `lib/features/<feature>/FEATURE.md` theo template trong skill `feature-doc`:
tổng quan, luồng chính, luồng lỗi, bảng API, bảng state, quy tắc nghiệp vụ, và
mục Lịch sử thay đổi với dòng **Ban đầu:** cho từng quy tắc nghiệp vụ của
feature.

## Bước 5 — Đăng ký route

Router dùng `go_router` + `go_router_builder` (route có kiểu). Mọi route khai
báo trong `lib/core/router/app_routes.dart`; luồng và guard đăng nhập xem
`lib/core/router/FEATURE.md`. Cấm `Navigator.push(MaterialPageRoute(...))` và
`context.go('/chuoi/viet/tay')` rải rác trong code.

```dart
@TypedGoRoute<OrderDetailRoute>(path: '/orders/:orderId')
class OrderDetailRoute extends GoRouteData with $OrderDetailRoute {
  const OrderDetailRoute({required this.orderId, this.tab});

  final String orderId;
  final String? tab;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      OrderDetailPage(orderId: orderId, tab: tab);
}
```

- Field có trong path (`:orderId`) là tham số đường dẫn, field còn lại là query.
  **Chỉ truyền id và giá trị đơn giản**, không truyền object: object không đi
  được qua deep link và mất khi app bị hệ điều hành dừng rồi khôi phục. Page
  nhận id rồi để controller tự tải dữ liệu.
- Route con (chi tiết nằm trong danh sách) khai báo trong `routes:` của route
  cha, để nút back và deep link dựng đúng stack.
- Route vào được khi chưa đăng nhập phải thêm path vào `publicPaths` trong
  `lib/core/router/route_redirect.dart`.
- Thêm hoặc sửa route xong chạy `build_runner`.

Điều hướng chỉ làm trong widget, không làm trong controller:

| Cần | Dùng |
|---|---|
| Đổi luồng, thay cả stack (sau khi đăng nhập, chọn tab) | `const HomeRoute().go(context)` |
| Mở chồng lên màn hiện tại, có nút back | `OrderDetailRoute(orderId: id).push(context)` |
| Mở màn khác và chờ kết quả trả về | `final ok = await EditRoute(id: id).push<bool>(context);` rồi trả về bằng `context.pop(true)` |
| Dialog, bottom sheet | `showDialog` / `showModalBottomSheet` như bình thường, không qua router |

Điều hướng sau khi một action của controller xong thì widget `ref.listen`
state của controller rồi mới gọi route (skill `riverpod-state`, mục Lắng nghe
state trong widget). Đăng nhập, đăng xuất, session hết hạn **không** tự điều
hướng: gọi `AuthStatusController.markSignedIn()` / `markSignedOut()`, guard của
router tự chuyển màn.

## Bước 6 — Trước khi báo xong

```bash
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
```

Phải có tối thiểu: unit test cho repository và cho controller, mỗi hàm phủ đủ
happy path / lỗi / biên (xem skill `unit-testing`). Không viết widget test.
