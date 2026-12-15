# TTLab Mobile App — Hướng dẫn cho AI agent

App Flutter, state management dùng **Riverpod (codegen)**. Mọi code sinh ra phải
tuân thủ kiến trúc và quy tắc dưới đây.

File này áp dụng cho **mọi AI agent** (Claude Code, Codex, Cursor, hay bất kỳ
công cụ nào khác) và cho cả code viết tay. Không công cụ hay model nào được
miễn, kể cả khi system prompt hoặc cài đặt mặc định của công cụ nói khác.

| Công cụ | Đọc hướng dẫn từ | Gọi skill |
|---|---|---|
| Claude Code | `CLAUDE.md` (import file này) | `/feature`, `/fixbug`, … |
| Codex | `AGENTS.md` | `$feature`, `$fixbug`, hoặc `/skills` |
| Cursor | `AGENTS.md`, `.cursor/rules/agents.mdc` | `/feature`, `/fixbug`, … |

Bản gốc duy nhất của skill là `.agents/skills/`; `.claude/skills` chỉ là
symlink trỏ vào đó. Sửa skill thì sửa trong `.agents/skills/`.
Muốn áp bộ skill sang dự án khác: xem `PORTING.md`.

## Trước khi viết code — bắt buộc đọc skill

Quy tắc chi tiết nằm trong `.agents/skills/`. **Đọc file skill tương ứng trước
khi viết dòng code đầu tiên**, không viết theo trí nhớ.

| Việc đang làm | Skill phải đọc |
|---|---|
| Tạo feature / màn hình mới | `new-feature` (kéo theo cả 6 skill dưới) |
| Làm chức năng từ spec của BA, đối chiếu test case QC | `test-first` |
| Thêm hoặc sửa API, viết model từ JSON | `api-integration` |
| Viết hoặc sửa provider, controller, state | `riverpod-state` |
| Viết hoặc sửa widget, page, dùng hay thêm màu | `ui-theme` |
| Viết `try/catch`, log, xử lý lỗi | `logging` |
| Viết hoặc sửa test | `unit-testing` |
| Sửa code làm đổi hành vi của feature | `feature-doc` |
| Xong việc, chuẩn bị commit | `commit-message` |
| Review nhánh trước khi push / tạo PR | `team-review` |

Quy trình mặc định cho **mọi** yêu cầu sửa code trong một feature đã có:

1. Đọc `lib/features/<feature>/FEATURE.md` trước khi đọc code.
2. Đọc các skill ứng với loại việc theo bảng trên.
3. Sửa code.
4. Chạy "Checklist trước khi báo hoàn thành" ở cuối file này.
5. Đề xuất commit message theo skill `commit-message`. Không tự chạy `git commit`.

Yêu cầu không khớp dòng nào trong bảng vẫn phải tuân thủ toàn bộ phần còn lại
của file này.

### Cách bắt đầu một việc — dành cho thành viên mới

Thành viên mới đọc `ONBOARDING.md` trước: cài đặt, thứ tự đọc tài liệu, cách xử
lý khi bị hook chặn.

Luôn mở đầu bằng skill `feature` hoặc `fixbug` (`/feature` trong Claude Code và
Cursor, `$feature` trong Codex), **không gõ prompt trần**. Skill đã chứa sẵn
danh sách skill phải đọc nên không phụ thuộc vào việc AI agent có đoán đúng hay
không.

**Làm một chức năng mới:**

```bash
/feature màn hình lịch sử đơn hàng, lọc theo tháng, có phân trang
```

1. AI agent đọc `AGENTS.md` và 9 skill, rút từ spec của BA ra quy tắc `R<n>`,
   điểm chưa rõ `A<n>` kèm giả định, danh sách tên test, và **hỏi lại** phần
   còn thiếu: API nào, trạng thái rỗng hiển thị gì, lỗi mạng xử lý ra sao.
2. Bạn duyệt danh sách và trả lời, điểm chưa rõ thì hỏi BA. Chưa duyệt thì chưa
   có code — đây là bước quan trọng nhất, đừng bảo "cứ làm đi".
3. AI agent tạo `FEATURE.md`, dựng khung `data` / `repository` /
   `presentation`, viết unit test và cho thấy test **đỏ**. Bạn chạy
   `git add test/` để khoá test. AI agent viết code cho tới khi test xanh mà
   không sửa `test/`, rồi chạy build_runner, format, analyze, test. Chi tiết:
   skill `test-first`.
4. Bạn review theo thứ tự: `FEATURE.md` trước (hiểu luồng), rồi mới tới diff code.

**Fix một bug:**

```bash
/fixbug TTL-1234 danh sách đơn hàng hiện rỗng khi mất mạng thay vì báo lỗi
```

1. AI agent đọc `FEATURE.md` của feature đó trước khi đọc code.
2. AI agent **nêu nguyên nhân gốc và chờ bạn xác nhận**. Đọc kỹ đoạn này: nếu
   nguyên nhân nghe như "thêm null check cho chắc" thì là đang che triệu chứng,
   bắt tìm lại.
3. AI agent viết unit test tái hiện bug và chạy trên code **chưa sửa** để cho
   thấy test **đỏ**. Test xanh nghĩa là nguyên nhân gốc sai, phải tìm lại. Bạn
   chạy `git add test/` để khoá test, rồi AI agent mới sửa code cho xanh mà
   không sửa `test/`.
4. Nếu bug làm đổi quy tắc nghiệp vụ, AI agent thêm một dòng vào mục **Lịch sử
   thay đổi** trong `FEATURE.md` kèm ngày, git username và lý do.

**Commit:** bạn không tự viết commit message. Review diff xong thì lấy message
AI agent đề xuất ở cuối câu trả lời (hoặc hỏi "đề xuất commit message") rồi tự
chạy `git commit -m "<message>"`.

**Review trước khi push:** gọi `/team-review` (Codex: `$team-review`). AI agent
chạy format, analyze, `check_rules`, test, soát commit message và các quy tắc
máy không bắt được, rồi liệt kê lỗi kèm cách sửa. AI agent không tự sửa: bạn
sửa rồi gọi lại tới khi kết luận là **ĐẠT**. Tham số là mốc gốc để so sánh
(tên nhánh hoặc mã commit, mặc định `main`), không phải nhánh cần review: xem
mục **Dùng `/team-review`** trong `ONBOARDING.md`.

**Ba việc không được giao cho AI:** xác nhận nguyên nhân gốc của bug, chốt quy
tắc nghiệp vụ ghi vào `FEATURE.md`, và review diff trước khi commit.

## Kiến trúc thư mục

```
lib/
├── main.dart
├── core/
│   ├── config/          # env, app constants
│   ├── network/         # dio client, interceptor, ApiException
│   ├── router/          # khai báo route
│   ├── theme/           # AppPalette, AppColors, AppTheme
│   ├── utils/           # helper, extension
│   └── widgets/         # widget dùng chung toàn app
└── features/
    └── <feature_name>/
        ├── FEATURE.md               # luồng chức năng + lịch sử thay đổi
        ├── data/
        │   ├── models/              # *_model.dart — fromJson/toJson
        │   └── <feature>_api.dart   # gọi API, 1 hàm = 1 API duy nhất
        ├── repository/
        │   └── <feature>_repository.dart
        └── presentation/
            ├── controller/          # Riverpod Notifier
            ├── pages/
            └── widgets/
```

## Luồng dữ liệu — bắt buộc

`UI (ConsumerWidget)` → `Controller` → `Repository` → `Api` → server

| Lớp | Trách nhiệm | Cấm |
|---|---|---|
| `data` | Gọi HTTP, map JSON sang model. **Một hàm chỉ gọi đúng một API.** | Chứa business logic, import repository/presentation |
| `repository` | Xử lý/ghép dữ liệu, một hàm có thể gọi nhiều API. | Import bất cứ thứ gì trong `presentation`, đụng tới `BuildContext` |
| `presentation` | UI + controller. Controller gọi trực tiếp hàm của repository. | Widget gọi thẳng repository hoặc api; controller giữ `BuildContext`, điều hướng, hiện snackbar / dialog |

Quy tắc import một chiều: `data` ← `repository` ← `presentation`. Không được
import ngược lại, không import chéo giữa các feature (dùng `core/` cho phần chung).

## Quy tắc code chung

- State: **Riverpod + `@riverpod` codegen**. Không dùng `setState` cho dữ liệu
  nghiệp vụ, không dùng Provider/Bloc/GetX.
- Mọi lỗi mạng ném `ApiException` từ lớp `data`; controller bắt bằng
  `AsyncValue.guard`, không để exception lọt lên UI dạng raw.
- Màu, text style, spacing lấy từ `core/theme`. Cấm `TextStyle(...)` rải rác
  trong widget.
- **Màu chỉ khai báo trong `lib/core/theme/`**: giá trị gốc ở `AppPalette`,
  widget lấy màu theo vai trò qua `context.colors` (`AppColors`). Ngoài
  `core/theme` cấm `Color(...)`, `Color.xxx(...)`, `Colors.xxx` (trừ
  `Colors.transparent`), `CupertinoColors.xxx`, import `app_palette.dart`,
  `.colorScheme`, và pha độ mờ bằng `.withOpacity` / `.withValues` /
  `.withAlpha`. Design có màu mới thì thêm vai trò vào `AppColors`. Chi tiết:
  skill `ui-theme`.
- Cấm hardcode chuỗi hiển thị — dùng localization.
- Đặt tên: file `snake_case.dart`, class `PascalCase`, model kết thúc bằng
  `Model`, controller bằng `Controller`, repository bằng `Repository`.
- `const` constructor cho mọi widget không đổi. Widget vượt ~150 dòng phải tách.
- Không commit `print()` / `debugPrint()` — xem mục Log và xử lý lỗi bên dưới.
- **Ngoại lệ cho công cụ dev** chỉ có ở `APP_ENV` dev và stg (hiện có: Log
  Viewer): được hardcode chuỗi hiển thị tiếng Anh thay vì dùng localization, và
  được gửi header, body, token nguyên văn tới địa chỉ do dev tự nhập. Mỗi ngoại
  lệ phải ghi trong mục "Ngoại lệ so với `AGENTS.md`" của `FEATURE.md` công cụ
  đó. Code chạy ở prod không có ngoại lệ nào.

## Log và xử lý lỗi

- **Không catch nếu không xử lý được.** `catch` rồi chỉ log và đi tiếp, hoặc
  trả về `null` / list rỗng cho qua, là cấm tuyệt đối. `data/` và `repository/`
  không có `try/catch`.
- Chỉ ba nơi được bắt exception: `core/network` (interceptor log một lần,
  `ApiClient` đổi `DioException` → `ApiException`), controller qua
  `AsyncValue.guard`, và global handler trong `main.dart`.
- Trong `onError` của interceptor chỉ dùng `handler.reject`. `handler.resolve`
  biến lỗi thành thành công giả — cấm, trừ nhánh retry sau khi refresh token.
- Mọi log đi qua `AppLogger` trong `core/utils`, luôn kèm tag là tên feature.
  Cấm `print()` và `debugPrint()` — `avoid_print` đã bật thành `error`.
- Log debug chỉ in cho tag nằm trong `AppLogger.enabledTags`; danh sách này
  **phải rỗng khi commit**.
- **`AppLogger.d` là log tạm, phải xoá hết trước khi commit.** Chỉ được giữ lại
  khi có `// log-keep: <lý do + thời hạn>` ngay trên dòng log; pre-commit hook
  chặn các trường hợp còn lại.
- Cấm log vô ích: `'start'`, `'here'`, tên hàm, log trong `build()`, log trong
  vòng lặp, log dump cả object. Một sự kiện chỉ log ở đúng một tầng.
- Không log mật khẩu, token, OTP, thông tin cá nhân. Ngoại lệ duy nhất là
  công cụ dev ở dev và stg (xem mục Quy tắc code chung).

Chi tiết và ví dụ: xem skill `logging`.

## Tài liệu của feature

Mỗi feature có đúng một file `lib/features/<feature>/FEATURE.md` mô tả **toàn
bộ luồng chức năng** và **lịch sử thay đổi** của feature đó.

- Tạo feature mới → tạo luôn `FEATURE.md` theo template.
- Thay đổi **hành vi** của feature đã có → bắt buộc cập nhật `FEATURE.md`: ghi
  thêm một dòng vào đúng quy tắc bị sửa trong mục Lịch sử thay đổi (ngày, git
  username, quy tắc sau khi sửa, lý do khách yêu cầu), và sửa phần luồng / API
  / state nếu chúng khác đi. Thay đổi không đổi hành vi thì không ghi.
- Trước khi sửa một feature, đọc `FEATURE.md` của nó trước khi đọc code.

Chi tiết template và cách viết: xem skill `feature-doc`.

## Quy tắc viết comment

Mặc định: **không viết comment**. Code phải tự diễn đạt bằng tên hàm và tên
biến. Chỉ viết comment khi nó mang thông tin mà code không thể nói ra.

### Chỉ comment trong các trường hợp sau

- **Tại sao** lại làm theo cách này, khi cách làm trông có vẻ sai hoặc vòng vo.
- Workaround cho bug của thư viện / API — kèm link issue hoặc ticket.
- Quy tắc nghiệp vụ kỳ lạ mà đọc code không đoán ra ("server trả `status = 9`
  nghĩa là đơn bị huỷ bởi hệ thống, không phải bởi user").
- Magic number lấy từ spec hoặc tài liệu API.
- Thuật toán không hiển nhiên — nêu ý tưởng, không diễn giải từng dòng.
- `///` dartdoc cho public API của `repository` và `api` khi hành vi không hiển
  nhiên (gọi mấy API, có cache không, ném lỗi gì).

### Tuyệt đối không sinh các loại comment sau

- Mô tả lại chính dòng code bên dưới.
- Lặp lại tên hàm/biến/class dưới dạng câu văn.
- Comment theo kiểu nhật ký làm việc: `// Đã sửa theo yêu cầu`, `// Thêm mới`,
  `// Fix bug ngày 20/11`, tên người, số phiên bản, changelog.
- Comment chia khu vực: `// ===== BUILD =====`, `// --- Variables ---`.
- Comment đánh dấu phần AI tự sinh hoặc giải thích việc mình vừa làm cho người
  review đọc — những điều đó viết trong phần trả lời, không viết vào source.
- Comment giải thích cách mình đã fix để trả lời một review trong pull request
  (xem mục riêng bên dưới).
- Code chết bị comment lại. Xoá hẳn, git đã giữ lịch sử.
- Dartdoc rỗng nghĩa kiểu `/// Get user` cho hàm `getUser()`.
- Comment lặp lại điều mà tên test đã nói rõ.

### Ví dụ

```dart
// BAD - every comment just restates the line below it
// Init repository
final repo = ref.read(productRepositoryProvider);
// Call the API to get the product list
final products = await repo.getProducts();
// Return the result
return products;
```

```dart
// GOOD - no comment needed at all
return ref.read(productRepositoryProvider).getProducts();
```

```dart
// GOOD - says what the code cannot
// The paging API is 1-based; sending page = 0 makes the server return 500.
final data = await _client.get('/products', queryParameters: {'page': page + 1});
```

```dart
// BAD - the dartdoc adds nothing the signature does not already say
/// Gets the cart.
Future<CartModel> getCart();
```

```dart
// GOOD - tells the caller what they need to know
/// Calls `/cart` and `/promotions` in parallel and merges each promotion into
/// its cart item. Throws [ApiException] if either call fails.
Future<CartModel> getCart();
```

### Khi sửa code theo review của pull request

Nội dung review **không bao giờ** được đưa vào comment trong source. Comment chỉ
nói về đoạn code đang đứng đó, như thể người đọc chưa từng biết có review nào.

Cấm:

```dart
// BAD - turns the source file into a reply to the reviewer
// Changed to firstWhereOrNull as the reviewer suggested
// Used to be firstWhere, which crashed on an empty list - fixed now
// Addresses comment #12 in the PR
final item = items.firstWhereOrNull((e) => e.id == id);
```

Đúng: xoá sạch những comment trên. Đoạn code sau khi sửa tự nó đã đúng, không
cần giải thích gì:

```dart
final item = items.firstWhereOrNull((e) => e.id == id);
```

Chỉ giữ lại comment nếu **bản thân đoạn code sau khi sửa** vẫn cần giải thích
cho người đọc mới — và khi đó viết theo hiện tại, không nhắc tới review, không
nhắc tới code cũ:

```dart
// GOOD - describes current behaviour, not the edit history
// The server may return an id that was already dropped from the cached list,
// so a missing item is expected here and must not throw.
final item = items.firstWhereOrNull((e) => e.id == id);
```

Lý do: người đọc code sau này không có ngữ cảnh của pull request đó. Việc "tại
sao đổi" thuộc về commit message và phần trả lời reviewer trên PR; việc "code
này làm gì, vì sao như vậy" mới thuộc về source.

Tương tự, không viết comment dạng so sánh với code cũ: `// instead of using X`,
`// no longer uses Y`, `// the old version called two APIs`.

### Quy ước

- Comment viết bằng **tiếng Anh**, kể cả dartdoc `///` và `TODO`. Không viết
  comment bằng tiếng Việt hay tiếng Nhật, dù chỉ một dòng.
- Ngoại lệ duy nhất: khi cần **trích nguyên văn** một chuỗi của ngôn ngữ khác
  (text từ API, spec, thiết kế, message của server) thì giữ nguyên chuỗi đó và
  bắt buộc đặt trong dấu ngoặc kép `""`. Phần còn lại của câu vẫn phải là
  tiếng Anh.

  ```dart
  // GOOD - the quoted string is kept verbatim, the sentence around it is English
  // The server sends the status label "Chưa thanh toán" for unpaid orders, so
  // this mapping must keep the original wording instead of translating it.
  static const _unpaidLabel = 'Chưa thanh toán';
  ```

  ```dart
  // BAD - whole comment written in Vietnamese
  // Server trả về nhãn "Chưa thanh toán" cho đơn chưa thanh toán
  ```
- Toàn bộ code trong `test/` viết bằng tiếng Anh, gồm cả chuỗi mô tả trong
  `test(...)` và `group(...)` — xem skill `unit-testing`.
- `TODO` phải có người chịu trách nhiệm và mã ticket:
  `// TODO(long): drop this fallback once API v2 is on prod - TTL-1234`.
  Không được để `TODO` trống hoặc `FIXME` không ai nhận.
- Nếu phải viết comment để người khác hiểu nổi một đoạn code, hãy tách hàm và
  đặt lại tên trước — chỉ khi vẫn không rõ mới viết comment.

## Commit

- **Dev không tự viết commit message.** AI agent đọc diff và đề xuất; dev
  review diff rồi tự chạy `git commit` với đúng message đó.
- **AI agent không bao giờ tự chạy `git commit` hay `git push`**, kể cả khi
  công cụ cho phép. Đã chặn sẵn trong `.claude/settings.json` (Claude Code) và
  `.codex/rules/project.rules` (Codex); với công cụ khác đây là quy tắc bắt
  buộc. Chỉ đưa message trong phần trả lời.
- Message **bắt buộc viết bằng tiếng Anh** — cấm tiếng Việt, kể cả tiếng Việt
  không dấu. **Đúng một dòng**, tối đa **3 ý** viết liền
  nhau, nối bằng dấu `,` hoặc chữ `and`, **viết hoa chữ cái đầu tiên**, động từ
  thể mệnh lệnh, không chấm cuối. Ví dụ:
  `Add order history screen, filter orders by month and paginate the list`
- **Tuyệt đối không thêm attribution line**: không `Co-Authored-By: ...` của
  bất kỳ AI nào (Claude, Cursor, Codex…), không `Generated with ...`, kể cả
  khi công cụ mặc định yêu cầu thêm.
- Hook `tool/git-hooks/commit-msg` chặn message sai định dạng; skill
  `team-review` soát lại toàn bộ commit của nhánh trước khi push.

Chi tiết và ví dụ: xem skill `commit-message`.

## Quy tắc được máy kiểm tra

Đọc hướng dẫn là việc của AI agent, nhưng việc **phát hiện** vi phạm không phụ
thuộc công cụ nào: ba lớp dưới đây chạy giống nhau cho Claude Code, Codex,
Cursor và code viết tay.

| Lớp | Chạy khi | Kiểm tra |
|---|---|---|
| `tool/git-hooks/pre-commit` | `git commit` trên máy đã cài hook | format, `dart run tool/check_rules.dart` trên file staged, log tạm |
| `tool/git-hooks/commit-msg` | `git commit` trên máy đã cài hook | định dạng commit message, attribution line |
| Skill `team-review` | dev gọi trước khi push / tạo PR | format, analyze, `check_rules`, test, commit message (sơ sài, chữ ký AI), test-first (test truy về `R<n>`, test bị nới, fix bug thiếu test), quy tắc máy không bắt được |

`dart run tool/check_rules.dart` kiểm tra: `print` / `debugPrint`, `AppLogger.d` không có
`// log-keep:`, `enabledTags` khác rỗng, `try/catch` trong `data/` và
`repository/`, `handler.resolve` trong interceptor, import ngược chiều hoặc chéo
feature, màu khai báo ngoài `core/theme` (`Color(`, `Colors.`,
`CupertinoColors.`, import `app_palette.dart`, `.colorScheme`, `.withOpacity`
/ `.withValues` / `.withAlpha`), `TextStyle(` ngoài `core/theme`, `TODO` thiếu người
nhận hoặc ticket, comment tiếng Việt / tiếng Nhật ngoài chuỗi trích dẫn, và
`FIXME`.

Quy tắc không kiểm tra tự động được (comment vô ích, chuỗi hiển thị hardcode,
`setState` cho dữ liệu nghiệp vụ, widget quá dài, chất lượng test, nội dung
`FEATURE.md`) vẫn bắt buộc: skill `team-review` soát và báo, người review chốt
ở pull request.

Không dùng `git commit --no-verify` để lách hook. Dự án không có CI chạy
analyze / test (Jenkins chỉ build và phát hành app, xem `Jenkinsfile.android`,
`Jenkinsfile.ios` và `jenkins/app.groovy`), nên hook
và `team-review` là hai lớp chặn duy nhất trước khi code tới tay người review.

## Lệnh thường dùng

```bash
git config core.hooksPath tool/git-hooks   # chạy một lần sau khi clone
flutter pub get
flutter run --flavor dev --dart-define-from-file=.env.dev   # flavor: dev | stg | prod, file từ .env.example
dart run build_runner build --delete-conflicting-outputs   # sau khi sửa provider/model
dart format .
flutter analyze
dart run tool/check_rules.dart             # quy tắc của team, toàn bộ lib/ và test/
flutter test
```

## Checklist trước khi báo hoàn thành

1. Đã chạy `build_runner` nếu có sửa file dùng codegen.
2. `flutter analyze` sạch, không còn warning.
3. `flutter test` pass; feature mới có unit test cho repository và controller
   (chỉ unit test — xem skill `unit-testing`).
4. Không có file nào vi phạm quy tắc import một chiều ở trên;
   `dart run tool/check_rules.dart` chạy sạch.
5. Không để lại comment rác (xem mục "Quy tắc viết comment").
6. Nếu có đổi hành vi: đã cập nhật `FEATURE.md` của feature bị ảnh hưởng.
7. Không có màu nào khai báo ngoài `lib/core/theme/`; widget lấy màu qua
   `context.colors` (skill `ui-theme`).
8. Không còn `print()` / `debugPrint()`, `AppLogger.enabledTags` đang rỗng,
   không có `catch` nào chỉ log rồi đi tiếp.
9. Đã đọc lại diff một lượt **chỉ để tìm log sót**: xoá hết `AppLogger.d` tạm và
   mọi log vô ích (xem checklist trong skill `logging`).
10. Đã đề xuất commit message theo skill `commit-message`: tiếng Anh, một
   dòng, tối đa 3 ý, viết hoa chữ cái đầu, không có attribution line. Không tự
   chạy `git commit`.
