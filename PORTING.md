# Mang bộ skill sang một dự án khác

Bộ skill trong repo này được viết cho **dự án Flutter mới** dùng Riverpod
codegen và ba tầng `data` / `repository` / `presentation`. Tài liệu này dành
cho người muốn áp bộ skill vào một dự án khác, nhất là dự án đang maintain, khác
kiến trúc hoặc khác cách quản lý state.

## Kết luận nhanh

Bộ skill gồm hai phần:

- **Quy trình:** cách AI agent làm việc, commit, review, viết tài liệu. Không
  phụ thuộc kiến trúc, mang sang được ngay.
- **Kỹ thuật:** Riverpod, cấu trúc thư mục, `ApiClient`, `AppLogger`. Gắn chặt
  với dự án này. Bê nguyên sang dự án khác kiến trúc sẽ gây hại: AI agent cố
  viết Riverpod chen vào codebase đang dùng Bloc / GetX / Provider, hoặc đề xuất
  refactor lan rộng.

## Thành phần nào dùng lại được

| Thành phần | Dùng lại | Việc cần làm |
|---|---|---|
| Bố cục `AGENTS.md` / `CLAUDE.md` / `.agents/skills` / symlink `.claude/skills`, `.codex/`, `.cursor/`, `.claude/settings.json` | ✅ Nguyên vẹn | Không |
| Skill `commit-message` + hook `tool/git-hooks/commit-msg` | ✅ Nguyên vẹn | Không. Chỉ áp cho commit mới, lịch sử cũ không bị ảnh hưởng |
| Skill `team-review` | ✅ Gần nguyên vẹn | Bỏ các dòng dành riêng cho Riverpod trong bảng ở bước 4 |
| Quy tắc viết comment trong `AGENTS.md` | ✅ Nguyên vẹn | Chỉ áp cho code mới hoặc code đang sửa |
| Skill `feature`, `fixbug` | ⚠️ Sửa | Nới bước đọc `FEATURE.md` (repo cũ chưa có) và bước viết test tái hiện bug (code cũ thường không test được) |
| Skill `feature-doc` | ⚠️ Sửa | Không viết bù cho mọi feature. Đụng tới feature nào thì AI agent đọc code viết nháp `FEATURE.md`, dev xác nhận quy tắc nghiệp vụ |
| Skill `logging`, `unit-testing` | ⚠️ Giữ nguyên tắc, sửa ví dụ | Đổi logger, exception, cách mock cho khớp hạ tầng thật của dự án |
| Skill `new-feature`, `api-integration`, `riverpod-state` | ❌ Viết lại | Theo kiến trúc và state management thật (ví dụ `riverpod-state` thành `bloc-state`). Lấy feature viết tốt nhất trong repo làm mẫu |
| `tool/check_rules.dart` | ❌ Không dùng nguyên được | Xem mục Rủi ro |
| Hook `tool/git-hooks/pre-commit` | ❌ Cản trở | Xem mục Rủi ro |

## Rủi ro

### 1. Code cũ làm hook chặn mọi commit

`check_rules.dart` và hook `pre-commit` hiện kiểm tra **cả file** được staged.
Ở dự án maintain, sửa một dòng trong file cũ là commit bị chặn vì vi phạm có sẵn
trong file đó (`debugPrint`, `Color(0x...)`, `try/catch` trong repository…).

Ngoài ra nhiều quy tắc giả định đúng dự án này:
- quy tắc `state` cấm Bloc / Provider / GetX, nên sẽ báo lỗi toàn bộ codebase
  dùng các thư viện đó;
- quy tắc `import` giả định ba tầng `data` / `repository` / `presentation`;
- quy tắc `theme` giả định `core/theme`;
- quy tắc `temp-log` giả định `AppLogger`.

Cần làm trước khi bật hook:
- Thêm chế độ **chỉ kiểm tra các dòng thêm mới** trong diff.
- Đưa danh sách quy tắc và đường dẫn ra file cấu hình riêng cho từng dự án.

Hai việc trên **chưa được làm** trong `tool/check_rules.dart` hiện tại.

### 2. Format làm phình diff

Hook yêu cầu cả file đã format. Sửa một dòng trong file chưa format sẽ kéo theo
diff hàng trăm dòng, người review không thấy thay đổi thật. Cách xử lý:

1. Format toàn repo một lần (`dart format .`) trong một commit riêng.
2. Thêm hash commit đó vào `.git-blame-ignore-revs` để `git blame` bỏ qua.
3. Chạy `git config blame.ignoreRevsFile .git-blame-ignore-revs` trên từng máy.

### 3. AI agent kẹt giữa quy tắc mới và code cũ

Quy tắc nói "không `try/catch` trong repository" nhưng file đang sửa đầy
`try/catch`. Không có hướng dẫn rõ thì AI agent hoặc sửa lan ra (đổi hành vi,
sinh bug), hoặc làm lơ quy tắc. Bắt buộc thêm vào `AGENTS.md` của dự án đó một
mục **Chính sách với code cũ**:

- **File mới:** theo đúng quy tắc mới.
- **Sửa trong file cũ:** theo cách viết hiện có của file đó. Không refactor
  ngoài phạm vi ticket, kể cả khi thấy code vi phạm quy tắc.
- **Refactor:** chỉ làm khi có ticket riêng, test bao phủ trước khi sửa.

### 4. Không đổi state management để khớp bộ skill

Không chuyển dự án maintain sang Riverpod chỉ để dùng nguyên bộ skill. Hai kiểu
quản lý state cùng tồn tại trong một codebase tệ hơn giữ nguyên kiểu cũ.

## Thứ tự triển khai

1. **Mang phần quy trình sang:** các dòng ✅ trong bảng trên. Có tác dụng ngay,
   gần như không rủi ro.
2. **Viết lại `AGENTS.md` theo kiến trúc thật** của dự án: cấu trúc thư mục,
   luồng dữ liệu, state management, logger, xử lý lỗi. Có thể để AI agent đọc
   code viết nháp, người nắm dự án duyệt. Thêm mục "Chính sách với code cũ".
3. **Viết lại các skill kỹ thuật** (dòng ❌) với ví dụ lấy từ code thật của dự án.
4. **Sửa `check_rules.dart` và hook `pre-commit`** sang chế độ kiểm tra theo
   diff và có file cấu hình. Format toàn repo một lần trước khi bật hook.
5. **Bổ sung `FEATURE.md` dần:** feature nào được động tới thì viết cho feature
   đó.
6. Cập nhật `ONBOARDING.md` theo `AGENTS.md` mới.
