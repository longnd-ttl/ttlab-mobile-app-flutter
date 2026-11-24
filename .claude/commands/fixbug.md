---
description: Fix bug theo chuẩn team
argument-hint: <mô tả bug hoặc mã ticket>
---

Bug: $ARGUMENTS

Thực hiện đúng thứ tự, không bỏ bước:

1. Xác định feature bị ảnh hưởng, đọc `lib/features/<feature>/FEATURE.md`
   **trước khi** đọc code.
2. Đọc `CLAUDE.md`, `.claude/skills/logging/SKILL.md`, và skill ứng với lớp phải
   sửa (`api-integration`, `riverpod-state`, `unit-testing`, `feature-doc`).
3. Tìm **nguyên nhân gốc**, trình bày nguyên nhân đó và **dừng lại chờ tôi xác
   nhận** trước khi sửa. Cấm che triệu chứng bằng `try/catch`, giá trị mặc định,
   hay null check thừa.
4. Sửa code.
5. Viết unit test tái hiện đúng bug này: test phải fail trên code cũ và pass
   trên code đã sửa.
6. Nếu bug làm đổi quy tắc nghiệp vụ, thêm một dòng vào mục **Lịch sử thay đổi**
   của đúng quy tắc trong `FEATURE.md`, kèm ngày, git username và lý do.
7. Chạy `dart format .`, `flutter analyze`, `flutter test`.
8. Chạy "Checklist trước khi commit" trong `.claude/skills/logging/SKILL.md`:
   xoá hết `AppLogger.d` tạm và log vô ích. Không comment giải thích cách fix
   hay nội dung review.
9. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
   Không tự chạy `git commit`.
