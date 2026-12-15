# Onboarding — TTLab Mobile App

Tài liệu cho thành viên mới, đã có kiến thức nền về Flutter và Riverpod.

Trong repo này, code chủ yếu do AI agent viết theo một bộ skill chung: Claude
Code, Codex hoặc Cursor đều dùng được. Việc của bạn là mô tả yêu cầu, trả lời
câu hỏi của AI agent, review kết quả và tự commit.

## 1. Cài đặt

1. Cài [fvm](https://fvm.app). Phiên bản Flutter của dự án được cố định trong
   `.fvmrc` (hiện là 3.47.8). Trong thư mục gốc, chạy `fvm install` một lần,
   rồi kiểm tra bằng `fvm flutter --version`. Máy có Flutter mặc định khác phiên
   bản thì gọi qua `fvm flutter ...` / `fvm dart ...`, nếu không `pub get` sẽ
   báo lệch SDK.
2. Clone repo, rồi chạy trong thư mục gốc:

   ```bash
   git config core.hooksPath tool/git-hooks   # bật hook chặn commit sai quy tắc
   flutter pub get
   ```

   Chạy app luôn kèm flavor và file môi trường (copy từ `.env.example`, không
   commit):

   ```bash
   cp .env.example .env.dev   # sửa API_BASE_URL
   flutter run --flavor dev --dart-define-from-file=.env.dev
   ```

   Flavor (`dev`, `stg`, `prod`) quyết định bundle ID và tên app; `APP_ENV` trong
   file môi trường phải trùng flavor. Thiếu hoặc sai `APP_ENV` thì app coi là
   `prod`: các công cụ dev như Log Viewer sẽ không xuất hiện. Thiếu hoặc sai
   `API_BASE_URL` (phải là URL `http` / `https` đầy đủ) thì app dừng ngay lúc
   khởi động và log lỗi chỉ ra giá trị còn thiếu.

   Build release và phát hành đi qua Jenkins (`Jenkinsfile.android`,
   `Jenkinsfile.ios`). Mọi giá trị riêng của app nằm trong `jenkins/app.groovy`,
   `ios/Flutter/flavors/app.xcconfig` và `android/app/build.gradle.kts`.

3. Mở công cụ AI agent bạn dùng và kiểm tra đã thấy các skill `feature`,
   `fixbug`, `team-review`:

   | Công cụ | Cách kiểm tra | Lưu ý |
   |---|---|---|
   | Claude Code | Gõ `/` trong ô chat | Cấu hình sẵn trong `.claude/` |
   | Codex | Gõ `/skills` | Chọn **trust** dự án khi Codex hỏi, nếu không quy tắc trong `.codex/` không có hiệu lực |
   | Cursor | Gõ `/` trong chat agent | Quy tắc tự nạp từ `.cursor/rules/` |

## 2. Đọc tài liệu theo thứ tự

| # | Đọc | Để hiểu |
|---|---|---|
| 1 | `AGENTS.md` → mục **Cách bắt đầu một việc — dành cho thành viên mới** | Quy trình hằng ngày: `/feature`, `/fixbug`, commit |
| 2 | `AGENTS.md` → **Kiến trúc thư mục**, **Luồng dữ liệu** | Tầng `data` → `repository` → `presentation`, cái gì nằm ở đâu, import theo chiều nào |
| 3 | `AGENTS.md` → **Quy tắc code chung**, **Log và xử lý lỗi**, **Quy tắc viết comment** | Những điều sẽ bị chặn khi review |
| 4 | `.agents/skills/feature`, `fixbug`, `team-review` | Ba lệnh dùng hằng ngày và AI agent làm gì ở từng bước |
| 5 | `.agents/skills/test-first` | Cách làm chức năng test-first: từ spec của BA ra quy tắc và test đỏ trước khi có code, làm gì khi BE chưa xong, khi QC gửi test case. Đọc kèm mục **Test-first khi chưa có test case của QC** bên dưới |
| 6 | `.agents/skills/commit-message` | Định dạng commit message, vì sao commit bị hook chặn |
| 7 | `.agents/skills/feature-doc` và `template.md` | Cách đọc và duyệt `FEATURE.md`: mã quy tắc `R<n>`, giả định `A<n>` |

Các skill còn lại là tài liệu tra cứu. AI agent tự đọc chúng mỗi lần làm việc.
Bạn lướt qua một lượt, rồi mở lại đúng skill đó khi review tới phần code tương
ứng:

| Skill | Mở khi review |
|---|---|
| `new-feature` | Cấu trúc một feature mới |
| `api-integration` | File `*_api.dart`, model `*_model.dart` |
| `riverpod-state` | Controller, provider, state |
| `ui-theme` | Màu trong widget, page; thêm màu vào `lib/core/theme/` |
| `logging` | `try/catch`, `AppLogger`, xử lý lỗi |
| `unit-testing` | File trong `test/` |

## 3. Làm việc hằng ngày

| Việc | Gõ (Codex dùng `$` thay `/`) | Bạn phải làm |
|---|---|---|
| Làm chức năng mới | `/feature <mô tả, kèm spec của BA>` | Duyệt danh sách quy tắc và danh sách test AI agent đưa ra, hỏi BA các điểm chưa rõ. Không trả lời "cứ làm đi". Xem test đỏ rồi chạy `git add test/` |
| Nhận bộ test case từ QC | `/test-first qc <file test case>` | Test case mâu thuẫn với `FEATURE.md` thì hỏi BA, không tự chọn bên đúng |
| Sửa bug | `/fixbug <mã ticket> <mô tả>` | Đọc nguyên nhân gốc AI agent đưa ra và xác nhận. Nguyên nhân kiểu "thêm null check cho chắc" là che triệu chứng, bắt tìm lại. Xem test tái hiện đỏ trên code chưa sửa rồi chạy `git add test/`. AI agent báo "không phải bug" (đúng theo giả định, hoặc spec không nói tới) thì hỏi BA |
| Review trước khi push | `/team-review` (xem cách truyền tham số bên dưới) | Tự sửa từng lỗi trong báo cáo, gọi lại tới khi kết luận **ĐẠT** |
| Commit | — | Lấy message AI agent đề xuất ở cuối câu trả lời, tự chạy `git commit -m "<message>"` |

### Dùng `/team-review`

`/team-review` luôn review **nhánh đang checkout** (HEAD). Tham số phía sau
không phải thứ được review mà là **mốc gốc**: skill review các commit từ chỗ
HEAD tách khỏi mốc đó tới HEAD, cộng thêm phần chưa commit (cả file mới chưa
`git add`). Mốc có thể là tên nhánh hoặc mã commit. Không có commit nào sau mốc
thì skill chỉ review phần chưa commit.

| Lệnh | Khi nào dùng | Review những gì |
|---|---|---|
| `/team-review` | Trường hợp thường gặp: đang ở nhánh feature tách từ `main` | Mọi commit của nhánh chưa có trên `main` |
| `/team-review <nhánh>` | Nhánh của bạn tách từ nhánh khác `main` (ví dụ `develop`, hoặc một nhánh feature cha) | Chỉ commit của bạn, không kéo theo commit của nhánh cha |
| `/team-review <commit>` | Đang làm thẳng trên `main`, hoặc chỉ muốn review từ một mốc trở đi (ví dụ từ sau lần review trước) | Các commit **sau** commit mốc, không gồm chính commit đó |
| `/team-review HEAD` | Chỉ muốn review code đang sửa, chưa commit, trước khi commit | Chỉ phần chưa commit. Đang ở `main` thì gõ `/team-review` cũng ra kết quả này |

Hai lỗi hay gặp:

- Muốn review nhánh `feature-x` thì `git checkout feature-x` rồi gọi
  `/team-review`, **không** gọi `/team-review feature-x`. Gọi như vậy là lấy
  `feature-x` làm mốc, nên review nhầm phạm vi.
- Đang ở `main` mà gọi không tham số thì skill chỉ review phần chưa commit.
  Muốn review cả các commit đã làm thì lấy mã commit ngay trước phần cần
  review bằng `git log --oneline` rồi gọi `/team-review <mã commit>`.

### Test-first khi chưa có test case của QC

Không cần chờ QC. Unit test của dev viết từ spec của BA, test case của QC tới
sau thì dùng để đối chiếu. Khi gọi `/feature`, AI agent đi qua các bước sau,
mỗi chỗ có **Bạn** là chỗ nó dừng lại chờ bạn:

1. AI agent đọc spec, đưa ra quy tắc `R<n>`, điểm chưa rõ `A<n>` kèm giả định,
   và danh sách tên test. **Bạn** duyệt, sửa, và hỏi BA các điểm `A<n>`. BA
   chưa trả lời kịp thì giữ giả định, việc vẫn đi tiếp.
2. BE chưa xong cũng không sao: chỉ cần App và BE chốt hợp đồng API (endpoint,
   JSON mẫu). Test mock tầng `data`, không gọi server thật.
3. AI agent tạo `FEATURE.md`, dựng khung code, viết test và chạy cho thấy test
   **đỏ**. **Bạn** xem kết quả rồi chạy `git add test/` để khoá test.
4. AI agent viết code cho tới khi test **xanh**, không được sửa file nào trong
   `test/`. Sau đó `git diff test/` phải rỗng; có thay đổi thì hỏi lý do.
5. BA trả lời một giả định: gọi lại AI agent để cập nhật `FEATURE.md`, và sửa
   test rồi code nếu câu trả lời khác giả định.
6. QC gửi test case: gọi `/test-first qc <file>`. AI agent chia từng case thành:
   đã có test, cần thêm test, mâu thuẫn với quy tắc (**bạn** hỏi BA), hoặc chỉ
   kiểm UI (để QC kiểm).

Thứ tự review kết quả của AI agent: đọc `lib/features/<feature>/FEATURE.md`
trước để nắm luồng, rồi mới đọc diff code.

**Ba việc không giao cho AI:** xác nhận nguyên nhân gốc của bug, chốt quy tắc
nghiệp vụ ghi vào `FEATURE.md`, và review diff trước khi commit.

**AI agent không bao giờ tự commit hay push.** Nếu công cụ đề nghị chạy
`git commit` / `git push`, từ chối.

## 4. Khi bị chặn

| Thông báo | Nguyên nhân | Cách sửa |
|---|---|---|
| `✗ Có file chưa format` (pre-commit) | Code chưa chạy `dart format` | `dart format .` rồi `git add` lại |
| `✗ Vi phạm quy tắc của team` (pre-commit) | `tool/check_rules.dart` phát hiện vi phạm, mỗi dòng có `file:line` và tên quy tắc | Đưa nguyên thông báo cho AI agent sửa, hoặc tự sửa theo `AGENTS.md` |
| `✗ ...` từ `commit-msg` | Message sai định dạng: tiếng Việt, nhiều dòng, chữ đầu viết thường, có `Co-Authored-By` | Nhờ AI agent đề xuất lại message theo skill `commit-message` |
| `/team-review` kết luận **CHƯA ĐẠT** | Còn lỗi chặn | Sửa theo cột "Cách sửa" trong báo cáo, rồi gọi lại |
| `/team-review` báo không có gì để review | Không có commit nào sau mốc gốc và cũng không có thay đổi chưa commit | Gọi `/team-review <mã commit mốc>` với mốc là commit ngay trước phần cần review, xem mục **Dùng `/team-review`** |

Không dùng `git commit --no-verify` để lách hook. Repo không có CI, nên hook và
`/team-review` là hai lớp chặn duy nhất trước khi code tới tay người review.

## 5. Khi app bị giật lag

Quy tắc hiệu năng bắt buộc khi viết code nằm trong skill `new-feature` (mục
**Hiệu năng của page và widget**) và `riverpod-state`. Phần này dành cho lúc
đã có màn hình bị giật, cuộn khựng hoặc tốn bộ nhớ. Nguyên tắc: **đo trước,
sửa sau, đo lại**. Không sửa theo cảm giác.

1. Chạy ở **profile mode trên máy thật**, ưu tiên máy Android cấu hình thấp
   hoặc iPhone đời cũ:

   ```bash
   flutter run --profile --flavor dev --dart-define-from-file=.env.dev
   ```

   Không đánh giá hiệu năng ở debug mode hay trên simulator: debug mode chậm hơn
   bản build thật nhiều lần, con số đo được không có ý nghĩa.
2. Mở DevTools (link in ra trong terminal) → tab **Performance**. Bấm ghi, thao
   tác lại đúng chỗ bị giật, rồi dừng ghi.
3. Xem các frame màu đỏ, tức vượt 16 ms (máy 60 Hz) hoặc 8 ms (máy 120 Hz). Với
   mỗi frame, xem thời gian nằm ở luồng nào:

   | Chậm ở | Nguyên nhân thường gặp | Cách sửa |
   |---|---|---|
   | **UI** (Build / Layout) | Watch cả state thay vì một field; widget lớn bị dựng lại vì một thay đổi nhỏ; sort, format, parse trong `build()`; danh sách dài không dùng `.builder` | `select`, tách widget nhỏ, thêm `const`, chuyển xử lý vào controller, dùng `ListView.builder` |
   | **Raster** | Widget `Opacity`, `ClipPath`, `BackdropFilter`, bóng đổ trong danh sách cuộn; ảnh lớn không giới hạn `cacheWidth` | Bỏ hoặc thay hiệu ứng, đặt `cacheWidth`, bọc `RepaintBoundary` quanh phần tự vẽ lại liên tục (animation, biểu đồ) |
   | **Khựng một lần** khi tải dữ liệu | Parse JSON lớn trên luồng UI | `compute()` trong tầng `data` (xem skill `riverpod-state`, mục Dữ liệu lớn) |

4. Bật **Track widget rebuilds** trong DevTools (tab Flutter Inspector) để thấy
   widget nào bị dựng lại quá nhiều lần.
5. Tốn bộ nhớ, bộ nhớ tăng dần khi mở rồi đóng màn hình nhiều lần: dùng tab
   **Memory**. Nguyên nhân hay gặp là controller, `Timer`, `StreamSubscription`
   chưa dispose, hoặc provider `keepAlive` không cần thiết.
6. Mỗi lần chỉ sửa **một** chỗ rồi đo lại. Ghi số đo trước và sau (thời gian
   frame, số frame đỏ) vào mô tả PR.

Khi nhờ AI agent sửa, dùng `/fixbug` và đưa kèm kết quả đo: luồng nào chậm,
widget nào dựng lại nhiều. Không giao kiểu "tối ưu màn hình này cho mượt": AI
agent sẽ thêm `RepaintBoundary` và `compute()` khắp nơi mà không biết chỗ nào
thực sự chậm.

## 6. Thuật ngữ của team

| Thuật ngữ | Nghĩa |
|---|---|
| `FEATURE.md` | Tài liệu của từng feature: luồng chức năng, quy tắc nghiệp vụ và lịch sử thay đổi. Đổi hành vi là phải cập nhật |
| `ApiException` | Lỗi mạng duy nhất được ném ra từ tầng `data`, do `ApiClient` trong `core/network` tạo |
| `AsyncValue.guard` | Cách duy nhất controller bắt lỗi. Tầng `data` và `repository` không có `try/catch` |
| `AppLogger` | Logger duy nhất của app, trong `core/utils`. Cấm `print` / `debugPrint` |
| `AppLogger.d` | Log debug tạm, phải xoá trước khi commit |
| `// log-keep: <lý do + thời hạn>` | Đặt ngay trên một `AppLogger.d` để được giữ lại khi commit |
| `AppLogger.enabledTags` | Danh sách tag được in log khi debug, phải để rỗng khi commit |
| `.agents/skills/` | Bản gốc duy nhất của bộ skill. Sửa skill thì sửa ở đây |
| `R<n>` | Mã một quy tắc nghiệp vụ trong `FEATURE.md`. Tên `group` trong unit test bắt đầu bằng mã này |
| `A<n>` | Giả định đang dùng cho một điểm spec chưa rõ hoặc hợp đồng API chưa chốt, chờ BA / BE xác nhận |
| Hợp đồng API | Endpoint, request, JSON response mẫu và mã lỗi mà App và BE đã thống nhất. Đủ để viết test khi BE chưa xong |
| Test đỏ / xanh | Test fail / pass. Test-first: test phải đỏ trước khi có code, rồi viết code cho xanh |
| Mốc khoá test | `git add test/` sau khi xem test đỏ. Từ đó `git diff test/` cho thấy AI agent có sửa test hay không |

## 7. Lệnh thường dùng

```bash
flutter pub get
flutter run --flavor dev --dart-define-from-file=.env.dev   # flavor: dev | stg | prod
dart run build_runner build --delete-conflicting-outputs   # sau khi sửa provider/model
dart format .
flutter analyze
dart run tool/check_rules.dart                              # quy tắc của team
flutter test
```
