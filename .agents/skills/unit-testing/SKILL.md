---
name: unit-testing
description: Quy tắc viết unit test cho app Flutter này — test repository,
  controller Riverpod và hàm thuần, dùng mocktail, mức coverage yêu cầu. Dùng
  khi được yêu cầu "viết test", "thêm test case", "test hàm này", "tăng coverage".
---

# Unit test

Dự án này **chỉ viết unit test**. Không viết widget test, golden test hay
integration test trừ khi được yêu cầu rõ ràng.

- Cấm `testWidgets`, `WidgetTester`, `pumpWidget`, `find.*`, `matchesGoldenFile`
  trong `test/`.
- Widget có logic cần test (đếm, tính toán, chọn nhánh) thì tách logic đó ra
  một class hoặc hàm Dart thuần, không phụ thuộc `BuildContext`, rồi viết unit
  test cho class đó. Widget chỉ gọi class đó và hiển thị kết quả.

  ```dart
  // GOOD - the counting rule lives in a plain class, tested with test()
  final _sequence = TapSequence();
  void _onTap() => switch (_sequence.tap(DateTime.now())) { ... };
  ```

  File test đặt theo đường dẫn của file nguồn, nên có thể nằm trong
  `test/.../presentation/widgets/` mà vẫn là unit test: phân biệt bằng việc
  dùng `test()` hay `testWidgets()`, không phải bằng tên thư mục.

## Ngôn ngữ — toàn bộ code test viết bằng tiếng Anh

Không chỉ comment. **Mọi thứ do người viết đặt ra trong file test đều phải là
tiếng Anh**, bao gồm cả phần mô tả hành vi:

- Chuỗi mô tả trong `test(...)` và `group(...)`.
- Tên biến, tên hằng, tên fixture, tên mock class, tên hàm helper.
- Comment trong file test.
- Message truyền vào `reason:` của `expect`, hay `skip:` của `test`.

Không viết tiếng Việt hay tiếng Nhật ở bất kỳ vị trí nào trong `test/`.

Ngoại lệ duy nhất giống quy tắc ở `AGENTS.md`: **dữ liệu giả trích nguyên văn**
từ API hoặc spec thì giữ nguyên chuỗi gốc, vì đó là dữ liệu chứ không phải lời
giải thích.

```dart
// GOOD - description and names in English, only the fixture data stays verbatim
const unpaidLabel = 'Chưa thanh toán';

test('maps the server label "Chưa thanh toán" to OrderStatus.unpaid', () {
  expect(OrderStatus.fromLabel(unpaidLabel), OrderStatus.unpaid);
});
```

```dart
// BAD - behaviour description written in Vietnamese
test('map nhãn "Chưa thanh toán" sang OrderStatus.unpaid', () {
  // kiểm tra trạng thái đơn chưa thanh toán
  expect(OrderStatus.fromLabel(nhanChuaThanhToan), OrderStatus.unpaid);
});
```

## Test cái gì, không test cái gì

| Thành phần | Test? | Lý do |
|---|---|---|
| `repository` | **Bắt buộc** | Nơi chứa logic ghép dữ liệu — rủi ro cao nhất |
| `presentation/controller` | **Bắt buộc** | Chuyển trạng thái loading → data/error |
| `core/utils`, extension, hàm thuần | **Bắt buộc** | Rẻ, chạy nhanh, dễ sai |
| `data/*_api.dart` | Không | Chỉ là wrapper Dio, test sẽ chỉ test lại Dio |
| `*.g.dart`, `*.freezed.dart` | Không | Code sinh tự động |
| `fromJson` của model | Chỉ khi có logic | Parse thuần thì bỏ qua; có `@JsonKey` convert, enum, ngày giờ thì phải test |
| Widget, page | Không | Ngoài phạm vi |

## Cấu trúc

`test/` phản chiếu `lib/`, file test kết thúc bằng `_test.dart`:

```
test/
├── fixtures/                       # dữ liệu giả dùng chung
└── features/<feature>/
    ├── repository/<feature>_repository_test.dart
    └── controller/<feature>_controller_test.dart
```

## Quy tắc bắt buộc

- Mỗi test kiểm tra **một hành vi**. Nhiều `expect` trong một test chỉ được
  phép khi chúng cùng mô tả một hành vi đó.
- Viết theo **Arrange — Act — Assert**, tách bằng dòng trắng, không cần comment.
- Không có `if`, `for`, `try/catch` trong thân test. Cần nhiều trường hợp thì
  dùng vòng lặp sinh ra nhiều `test(...)`, không nhét logic vào một test.
- Không chia sẻ state giữa các test. Khởi tạo lại mock trong `setUp`.
- Không dùng `DateTime.now()`, `Random`, timer thật — truyền vào qua tham số
  hoặc provider để test override được.
- Không `await Future.delayed(...)` để chờ. Await trực tiếp thứ cần chờ.
- Không gọi mạng thật. Mọi `*Api` đều phải được mock.
- Không test lại code của thư viện (Dio, Riverpod, Freezed).
- Không sửa code production chỉ để test dễ hơn theo kiểu nới `private` thành
  `public`. Test qua API công khai của class.

## Mỗi hàm phải phủ đủ 3 nhóm case

1. **Happy path** — dữ liệu bình thường.
2. **Lỗi** — api ném `ApiException`, kiểm tra lỗi được truyền lên đúng.
3. **Biên** — list rỗng, field nullable là null, trang cuối, số lượng 0.

Thiếu nhóm 2 hoặc 3 thì coi như test chưa xong.

## Mẫu — test repository

```dart
class MockProductApi extends Mock implements ProductApi {}

void main() {
  late MockProductApi api;
  late ProductRepository repo;

  setUp(() {
    api = MockProductApi();
    repo = ProductRepository(api);
  });

  group('loadProductPage', () {
    test('merges detail and related products into one object', () async {
      when(() => api.fetchProductDetail('1'))
          .thenAnswer((_) async => fakeDetail);
      when(() => api.fetchRelatedProducts('1'))
          .thenAnswer((_) async => [fakeProduct]);

      final result = await repo.loadProductPage('1');

      expect(result.detail, fakeDetail);
      expect(result.related, hasLength(1));
    });

    test('rethrows ApiException when the detail call fails', () async {
      when(() => api.fetchProductDetail('1'))
          .thenThrow(const ApiException(type: ApiErrorType.noConnection));
      when(() => api.fetchRelatedProducts('1'))
          .thenAnswer((_) async => []);

      expect(
        () => repo.loadProductPage('1'),
        throwsA(isA<ApiException>()),
      );
    });

    test('returns an empty related list when there is no related product',
        () async {
      when(() => api.fetchProductDetail('1'))
          .thenAnswer((_) async => fakeDetail);
      when(() => api.fetchRelatedProducts('1')).thenAnswer((_) async => []);

      final result = await repo.loadProductPage('1');

      expect(result.related, isEmpty);
    });
  });
}
```

## Mẫu — test controller Riverpod

Luôn tạo container bằng `ProviderContainer.test(...)`: nó tự dispose khi test
kết thúc, không cần `addTearDown`. Không bao giờ đọc provider qua biến global.

Luôn truyền `retry: (_, _) => null`. Riverpod 3 mặc định tự thử lại provider
bị lỗi: không tắt thì test nhánh lỗi sẽ thấy state `loading` thay vì `error`,
và mock repository bị gọi nhiều lần làm `verify(...).called(1)` sai. Chính sách
retry thật (`providerRetry`) là hàm thuần, test riêng như mọi hàm thuần khác.

```dart
class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repo;

  setUp(() => repo = MockProductRepository());

  ProviderContainer makeContainer() => ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [productRepositoryProvider.overrideWithValue(repo)],
      );

  test('build exposes the product list returned by the repository', () async {
    when(repo.getProducts).thenAnswer((_) async => [fakeProduct]);
    final container = makeContainer();

    final result =
        await container.read(productListControllerProvider.future);

    expect(result, [fakeProduct]);
  });

  test('refresh moves the state to error when the repository throws',
      () async {
    when(repo.getProducts).thenThrow(const ApiException(type: ApiErrorType.noConnection));
    final container = makeContainer();
    await container.read(productListControllerProvider.future)
        .catchError((_) => <ProductModel>[]);

    await container
        .read(productListControllerProvider.notifier)
        .refresh();

    expect(container.read(productListControllerProvider).hasError, isTrue);
  });
}
```

## Fixtures

Dữ liệu giả gom vào `test/fixtures/`, không rải literal khắp file test.

```dart
// test/fixtures/product_fixtures.dart
final fakeProduct = ProductModel(id: '1', name: 'Product 1', price: 1000);
```

## Đặt tên test

Tên test mô tả **hành vi quan sát được**, viết bằng tiếng Anh (xem mục Ngôn ngữ
ở trên — không có ngoại lệ cho phần mô tả), dạng `<làm gì> when <điều kiện>`:

```dart
test('returns an empty list when the server has no product', ...);
test('rethrows ApiException when the detail call fails', ...);
```

Không đặt tên kiểu `test('test 1')`, `test('getProducts')`, `test('success case')`.

## Coverage

Không đặt một con số chung cho toàn repo — phần lớn `lib/` là widget và code
sinh tự động, ép con số cao sẽ chỉ đẻ ra test rác để kéo số.

Mục tiêu theo lớp:

| Lớp | Coverage mục tiêu |
|---|---|
| `repository` | **≥ 90%** |
| `presentation/controller` | **≥ 80%** |
| `core/utils`, hàm thuần | **≥ 90%** |
| `data/*_api.dart`, widget, file `.g.dart` / `.freezed.dart` | loại khỏi phép đo |

Tính trên phần code đã lọc, mục tiêu tổng là **80%**. Nếu đo cả repo không lọc,
con số thực tế thường rơi vào 45–60% và đó là bình thường — đừng lấy nó làm KPI.

Lý do chọn 80% chứ không phải 100%: từ khoảng 80% trở lên, chi phí viết test
tăng nhanh trong khi số bug bắt thêm được giảm mạnh; phần còn lại chủ yếu là
nhánh lỗi hiếm và boilerplate. Ép 100% dẫn tới test viết cho có, không assert gì
có ý nghĩa, và làm mọi refactor trở nên đắt đỏ.

Đo coverage:

```bash
flutter test --coverage
lcov --remove coverage/lcov.info \
  'lib/**/*.g.dart' 'lib/**/*.freezed.dart' \
  'lib/**/presentation/pages/**' 'lib/**/presentation/widgets/**' \
  'lib/**/data/*_api.dart' \
  -o coverage/lcov_logic.info
genhtml coverage/lcov_logic.info -o coverage/html
```

Khi review, áp dụng nguyên tắc **không được giảm**: lấy mức coverage hiện tại làm
mốc, PR mới không được hạ nó xuống. Cách này hiệu quả hơn là đặt ngưỡng cứng
cao ngay từ đầu.

## Chạy test

```bash
flutter test                          # toàn bộ
flutter test test/features/product    # một thư mục
flutter test --name 'rethrows'        # lọc theo tên
```

Test phải pass **trước khi** báo hoàn thành công việc.

Thêm hoặc sửa test **không** phải thay đổi hành vi, nên không cần ghi vào
`FEATURE.md`. Chỉ cập nhật tài liệu khi lần sửa đó làm đổi hành vi của
feature (xem skill `feature-doc`).
