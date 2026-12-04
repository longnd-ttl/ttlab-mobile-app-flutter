---
name: fixbug
description: Quy trình bắt buộc khi sửa một bug — tìm nguyên nhân gốc, chờ xác nhận, viết test tái hiện, cập nhật FEATURE.md. Dùng khi người dùng gọi /fixbug, $fixbug, đưa mã ticket bug, hoặc yêu cầu "fix bug", "sửa lỗi".
argument-hint: <mã ticket và mô tả bug>
---

# Fix bug theo chuẩn team

Bug cần sửa: phần người dùng viết sau tên skill (`/fixbug ...` hoặc
`$fixbug ...`). Nếu thiếu mô tả hoặc cách tái hiện, hỏi lại trước khi làm.

Thực hiện đúng thứ tự, không bỏ bước:

1. Xác định feature bị ảnh hưởng, đọc `lib/features/<feature>/FEATURE.md`
   **trước khi** đọc code.
2. Đọc `AGENTS.md`, `.agents/skills/logging/SKILL.md`, và skill ứng với lớp
   phải sửa (`api-integration`, `riverpod-state`, `unit-testing`,
   `feature-doc`) trong `.agents/skills/`.
3. Tìm **nguyên nhân gốc**, trình bày nguyên nhân đó và **dừng lại chờ người
   dùng xác nhận** trước khi sửa. Cấm che triệu chứng bằng `try/catch`, giá trị
   mặc định, hay null check thừa.
4. Sửa code.
5. Viết unit test tái hiện đúng bug này: test phải fail trên code cũ và pass
   trên code đã sửa.
6. Nếu bug làm đổi quy tắc nghiệp vụ, thêm một dòng vào mục **Lịch sử thay đổi**
   của đúng quy tắc trong `FEATURE.md`, kèm ngày, git username và lý do.
7. Chạy `dart format .`, `flutter analyze`, `dart run tool/check_rules.dart`,
   `flutter test`.
8. Chạy "Checklist trước khi commit" trong `.agents/skills/logging/SKILL.md`:
   xoá hết `AppLogger.d` tạm và log vô ích. Không comment giải thích cách fix
   hay nội dung review.
9. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
   Không tự chạy `git commit`.
