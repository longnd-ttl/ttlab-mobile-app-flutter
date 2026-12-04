---
name: feature
description: Quy trình bắt buộc khi làm một chức năng / màn hình mới từ đầu tới lúc đề xuất commit message. Dùng khi người dùng gọi /feature, $feature, hoặc yêu cầu "làm chức năng mới", "thêm màn hình", "tạo module".
argument-hint: <mô tả feature>
---

# Làm feature mới theo chuẩn team

Feature cần làm: phần người dùng viết sau tên skill (`/feature ...` hoặc
`$feature ...`). Nếu người dùng chưa mô tả, hỏi lại trước khi làm bất cứ việc gì.

Thực hiện đúng thứ tự, không bỏ bước:

1. Đọc toàn bộ các file sau trước khi viết bất kỳ dòng code nào:
   - `AGENTS.md`
   - `.agents/skills/new-feature/SKILL.md`
   - `.agents/skills/api-integration/SKILL.md`
   - `.agents/skills/riverpod-state/SKILL.md`
   - `.agents/skills/logging/SKILL.md`
   - `.agents/skills/unit-testing/SKILL.md`
   - `.agents/skills/feature-doc/SKILL.md`
   - `.agents/skills/commit-message/SKILL.md`
2. Nêu các điểm còn thiếu thông tin (API, trạng thái rỗng, lỗi, điều kiện hiển
   thị) và hỏi người dùng. Chưa viết code cho tới khi người dùng trả lời.
3. Dựng đủ 3 lớp `data` / `repository` / `presentation` theo skill `new-feature`.
4. Tạo `lib/features/<feature>/FEATURE.md` theo template trong skill
   `feature-doc`, với dòng `**Ban đầu:**` cho từng quy tắc nghiệp vụ.
5. Viết unit test cho repository và controller: happy case, error case,
   boundary case. Không viết widget test.
6. Chạy lần lượt và sửa cho sạch:
   `dart run build_runner build --delete-conflicting-outputs`,
   `dart format .`, `flutter analyze`, `dart run tool/check_rules.dart`, `flutter test`.
7. Tự soát lại "Checklist trước khi báo hoàn thành" trong `AGENTS.md` và báo
   từng mục đã đạt hay chưa.
8. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
   Không tự chạy `git commit`.
