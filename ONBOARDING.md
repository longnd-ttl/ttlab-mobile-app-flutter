# Onboarding — TTLab Mobile App

Tài liệu cho thành viên mới, đã có kiến thức nền về Flutter và Riverpod.

Trong repo này, code chủ yếu do AI agent viết theo một bộ skill chung: Claude
Code, Codex hoặc Cursor đều dùng được. Việc của bạn là mô tả yêu cầu, trả lời
câu hỏi của AI agent, review kết quả và tự commit.

## 1. Cài đặt

1. Cài Flutter đúng phiên bản SDK mà `pubspec.yaml` yêu cầu (mục
   `environment.sdk`). Kiểm tra bằng `dart --version`.
2. Clone repo, rồi chạy trong thư mục gốc:

   ```bash
   git config core.hooksPath tool/git-hooks   # bật hook chặn commit sai quy tắc
   flutter pub get
   ```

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
| 5 | `.agents/skills/commit-message` | Định dạng commit message, vì sao commit bị hook chặn |
| 6 | `.agents/skills/feature-doc` và `template.md` | Cách đọc và duyệt `FEATURE.md` |

Các skill còn lại là tài liệu tra cứu. AI agent tự đọc chúng mỗi lần làm việc.
Bạn lướt qua một lượt, rồi mở lại đúng skill đó khi review tới phần code tương
ứng:

| Skill | Mở khi review |
|---|---|
| `new-feature` | Cấu trúc một feature mới |
| `api-integration` | File `*_api.dart`, model `*_model.dart` |
| `riverpod-state` | Controller, provider, state |
| `logging` | `try/catch`, `AppLogger`, xử lý lỗi |
| `unit-testing` | File trong `test/` |

## 3. Làm việc hằng ngày

| Việc | Gõ (Codex dùng `$` thay `/`) | Bạn phải làm |
|---|---|---|
| Làm chức năng mới | `/feature <mô tả>` | Trả lời đủ các câu AI agent hỏi trước khi nó viết code. Không trả lời "cứ làm đi" |
| Sửa bug | `/fixbug <mã ticket> <mô tả>` | Đọc nguyên nhân gốc AI agent đưa ra và xác nhận. Nguyên nhân kiểu "thêm null check cho chắc" là che triệu chứng, bắt tìm lại |
| Review trước khi push | `/team-review` | Tự sửa từng lỗi trong báo cáo, gọi lại tới khi kết luận **ĐẠT** |
| Commit | — | Lấy message AI agent đề xuất ở cuối câu trả lời, tự chạy `git commit -m "<message>"` |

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

Không dùng `git commit --no-verify` để lách hook. Repo không có CI, nên hook và
`/team-review` là hai lớp chặn duy nhất trước khi code tới tay người review.

## 5. Thuật ngữ của team

| Thuật ngữ | Nghĩa |
|---|---|
| `FEATURE.md` | Tài liệu của từng feature: luồng chức năng, quy tắc nghiệp vụ và lịch sử thay đổi. Đổi hành vi là phải cập nhật |
| `ApiException` | Lỗi mạng duy nhất được ném ra từ tầng `data`, do `ApiClient.request` trong `core/network` tạo |
| `AsyncValue.guard` | Cách duy nhất controller bắt lỗi. Tầng `data` và `repository` không có `try/catch` |
| `AppLogger` | Logger duy nhất của app, trong `core/utils`. Cấm `print` / `debugPrint` |
| `AppLogger.d` | Log debug tạm, phải xoá trước khi commit |
| `// log-keep: <lý do + thời hạn>` | Đặt ngay trên một `AppLogger.d` để được giữ lại khi commit |
| `AppLogger.enabledTags` | Danh sách tag được in log khi debug, phải để rỗng khi commit |
| `.agents/skills/` | Bản gốc duy nhất của bộ skill. Sửa skill thì sửa ở đây |

## 6. Lệnh thường dùng

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # sau khi sửa provider/model
dart format .
flutter analyze
dart run tool/check_rules.dart                              # quy tắc của team
flutter test
```
