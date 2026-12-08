---
name: test-first
description: Quy trình test-first khi làm chức năng từ spec của BA — rút quy tắc
  nghiệp vụ, chốt danh sách test, viết test đỏ trước rồi mới viết code, làm việc
  với hợp đồng API khi BE chưa xong, và đối chiếu khi QC gửi bộ test case. Skill
  `feature` dùng skill này. Gọi trực tiếp khi người dùng yêu cầu "đối chiếu test
  case QC", hoặc "rút quy tắc / danh sách test từ spec".
argument-hint: <spec của BA> | qc <file test case của QC>
---

# Test-first từ spec của BA

Unit test của dev **không chờ test case của QC**. Hai bên viết từ cùng một
nguồn là spec của BA, nhưng kiểm ở hai tầng khác nhau:

| | Test case của QC | Unit test của dev |
|---|---|---|
| Kiểm | Cả luồng trên app thật, BE thật | Logic của `repository` và `controller` |
| Nguồn | Spec của BA | Spec của BA và hợp đồng API |
| Lúc có | Thường sau khi dev đã bắt đầu | **Trước** khi viết code |

Mục tiêu của test-first ở đây: test được viết từ **yêu cầu**, không phải từ code
vừa sinh ra, nên test không thể "chép lại" một cài đặt sai.

Phạm vi test vẫn theo skill `unit-testing`: chỉ unit test cho `repository`,
`controller` và hàm thuần. Không làm test-first cho widget hay `*_api.dart`.

## Pha 1 — Rút quy tắc từ spec

Đầu vào là spec của BA: đường dẫn file trong máy, nội dung người dùng dán vào,
hoặc link. Link nội bộ (Confluence, Google Docs, Jira…) mà không đọc được thì
**bảo người dùng dán nội dung**, không đoán nội dung spec.

Từ spec, viết ra đúng ba thứ và trình bày cho người dùng:

**1. Quy tắc nghiệp vụ**, mỗi quy tắc một mã `R<n>`, kèm vị trí trong spec:

```
R1 — Danh sách đơn sắp xếp theo ngày tạo, mới nhất ở trên. (spec mục 2.1)
R2 — Lọc theo tháng tính theo ngày tạo đơn, không theo ngày giao. (spec mục 2.4)
R3 — Mỗi trang 20 đơn; trang trả về ít hơn 20 đơn là trang cuối. (spec mục 2.5)
```

**2. Điểm spec chưa rõ**, mỗi điểm một mã `A<n>`, kèm **giả định đề xuất** để
không bị chặn việc:

```
A1 — Spec không nói tháng không có đơn hiển thị gì.
     Giả định: hiện trạng thái rỗng, không hiện lỗi.
A2 — Spec không nói múi giờ khi tính tháng.
     Giả định: theo giờ thiết bị.
```

**3. Danh sách tên test** theo từng quy tắc, đủ ba nhóm happy / lỗi / biên
(skill `unit-testing`). Chỉ là tên, chưa có code:

```
OrderRepository
  R2 - filter by creation month
    returns only orders created in the selected month
    rethrows ApiException when the order call fails
    returns an empty list when the month has no order        (A1)
OrderHistoryController
  R3 - pagination
    marks the last page when a page has fewer than 20 orders
    ...
```

Rồi **dừng lại chờ người dùng**:

- Người dùng duyệt danh sách quy tắc và danh sách test. Đây là bước chốt quy
  tắc nghiệp vụ — việc của người, không phải của AI.
- Người dùng hỏi BA các điểm `A<n>`. Điểm nào BA chưa trả lời kịp thì giữ giả
  định, ghi vào `FEATURE.md` (skill `feature-doc`, mục **Giả định chờ xác
  nhận**) rồi đi tiếp.

**Cấm** tự chọn cách hiểu cho điểm spec chưa rõ rồi viết thẳng vào code mà
không ghi thành `A<n>`.

## Pha 2 — Hợp đồng API

Test mock `*Api`, nên **không cần BE đã chạy**, chỉ cần hợp đồng: endpoint,
method, request, response mẫu và mã lỗi, App và BE đã thống nhất.

- Hợp đồng đã chốt: viết model và `*_api.dart` đúng theo hợp đồng (skill
  `api-integration`). Fixture trong `test/fixtures/` dựng theo response mẫu.
- Hợp đồng chưa chốt phần nào: phần đó ghi thành một giả định `A<n>` như ở pha
  1, và ghi trạng thái "chưa chốt" trong bảng **API sử dụng** của `FEATURE.md`.
- BE đổi hợp đồng về sau: sửa model và fixture trước, chạy test. Test chuyển đỏ
  chính là phần app bị ảnh hưởng.

## Pha 3 — Khung code và test đỏ

1. Tạo `FEATURE.md` (skill `feature-doc`) với quy tắc, giả định và API đã chốt
   ở pha 1, 2.
2. Dựng khung: model và `*_api.dart` viết đầy đủ; hàm của `repository` và
   `build()` / method của `controller` chỉ có chữ ký, thân là
   `throw UnimplementedError()`.

   ```dart
   @riverpod
   class OrderHistoryController extends _$OrderHistoryController {
     @override
     Future<List<OrderModel>> build() => throw UnimplementedError();
   }
   ```

3. Chạy `dart run build_runner build --delete-conflicting-outputs` để test
   compile được.
4. Viết test theo đúng danh sách đã duyệt. Tên `group` bắt đầu bằng mã quy tắc
   (`'R2 - filter by creation month'`) để truy từ test về `FEATURE.md`. Toàn bộ
   code test viết bằng tiếng Anh.
5. Chạy `flutter test` và báo kết quả cho người dùng. Mọi test mới phải **đỏ
   đúng lý do**: fail vì `UnimplementedError` hoặc vì assertion, không phải vì
   lỗi compile hay `setUp` sai.

**Test xanh ngay trên khung code là test hỏng.** Hay gặp nhất: test nhánh lỗi
của controller chỉ kiểm `hasError`. Khung code ném `UnimplementedError` cũng
cho `hasError == true`. Phải kiểm đúng loại lỗi:

```dart
expect(
  container.read(orderHistoryControllerProvider).error,
  isA<ApiException>(),
);
```

Báo cho người dùng mốc khoá test: chạy `git add test/` sau khi xem test đỏ. Từ
đây `git diff test/` cho thấy mọi thay đổi vào test trong pha 4. Không cần
commit.

## Pha 4 — Viết code cho xanh

- Viết phần cài đặt thật cho tới khi toàn bộ test xanh.
- **Không sửa bất kỳ file nào trong `test/`** ở pha này, kể cả fixture. Nếu
  thấy một test sai, hoặc không thể vừa pass test vừa đúng spec: dừng lại, nêu
  test nào và lý do, chờ người dùng quyết.
- Không nới assertion, không thêm `skip:`, không xoá test để cho xanh.
- Thấy cần thêm test (case biên phát sinh khi viết code): đề xuất tên test, chờ
  người dùng duyệt, rồi quay lại pha 3 cho riêng test đó (viết, thấy đỏ, rồi
  mới sửa code).
- Cuối pha, báo rõ một trong hai: "Không sửa file nào trong `test/` sau mốc
  khoá", hoặc liệt kê từng file đã sửa kèm lý do người dùng đã đồng ý.

## Khi BA trả lời một giả định

- BA đồng ý với giả định: chuyển `A<n>` thành quy tắc `R<n>` trong
  `FEATURE.md`, thêm dòng vào **Lịch sử thay đổi** với lý do "BA xác nhận".
  Code và test giữ nguyên.
- BA trả lời khác giả định: đây là đổi hành vi. Sửa test theo câu trả lời trước
  (test đỏ), rồi sửa code cho xanh, rồi ghi **Lịch sử thay đổi** với lý do là
  câu trả lời của BA.

## Đối chiếu khi QC gửi test case

Gọi bằng `/test-first qc <file test case>` (Codex: `$test-first qc ...`). Đầu
vào: file Excel/CSV xuất ra, hoặc nội dung người dùng dán vào.

Đọc `FEATURE.md` và test hiện có của feature, rồi xếp **mỗi** test case của QC
vào đúng một nhóm:

| Nhóm | Xử lý |
|---|---|
| Đã có unit test tương ứng | Chỉ ghi mapping, không làm gì thêm |
| Thuộc logic `repository` / `controller` nhưng chưa có test | Đề xuất tên test mới, chờ duyệt, làm theo pha 3. Test đỏ vì code sai thì đó là bug: chuyển sang skill `fixbug` |
| **Mâu thuẫn với một `R<n>` hoặc `A<n>`** | Dừng lại. Nêu rõ test case nào, quy tắc nào, mỗi bên nói gì. Người dùng hỏi BA. Không tự chọn bên đúng |
| Chỉ kiểm UI, điều hướng, hoặc cần BE thật | Ngoài phạm vi unit test, để QC kiểm |

Trình bày kết quả thành một bảng: mã test case QC, nhóm, quy tắc liên quan,
việc cần làm. Không tự sửa code hay test trong bước đối chiếu.

Chiều ngược lại cũng dùng được: mục **Quy tắc nghiệp vụ** và **Giả định chờ xác
nhận** trong `FEATURE.md` là đầu vào tốt để QC viết test case, và giúp lộ điểm
chưa rõ của spec sớm hơn.
