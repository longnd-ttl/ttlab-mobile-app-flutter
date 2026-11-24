---
description: Bắt đầu một feature mới theo chuẩn team
argument-hint: <mô tả feature>
---

Feature cần làm: $ARGUMENTS

Thực hiện đúng thứ tự, không bỏ bước:

1. Đọc toàn bộ các file sau trước khi viết bất kỳ dòng code nào:
   - `CLAUDE.md`
   - `.claude/skills/new-feature/SKILL.md`
   - `.claude/skills/api-integration/SKILL.md`
   - `.claude/skills/riverpod-state/SKILL.md`
   - `.claude/skills/logging/SKILL.md`
   - `.claude/skills/unit-testing/SKILL.md`
   - `.claude/skills/feature-doc/SKILL.md`
   - `.claude/skills/commit-message/SKILL.md`
2. Nêu các điểm còn thiếu thông tin (API, trạng thái rỗng, lỗi, điều kiện hiển
   thị) và hỏi tôi. Chưa viết code cho tới khi tôi trả lời.
3. Dựng đủ 3 lớp `data` / `repository` / `presentation` theo skill `new-feature`.
4. Tạo `lib/features/<feature>/FEATURE.md` theo template trong skill
   `feature-doc`, với dòng `**Ban đầu:**` cho từng quy tắc nghiệp vụ.
5. Viết unit test cho repository và controller: happy case, error case,
   boundary case. Không viết widget test.
6. Chạy lần lượt và sửa cho sạch:
   `dart run build_runner build --delete-conflicting-outputs`,
   `dart format .`, `flutter analyze`, `flutter test`.
7. Tự soát lại "Checklist trước khi báo hoàn thành" trong `CLAUDE.md` và báo
   từng mục đã đạt hay chưa.
8. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
   Không tự chạy `git commit`.
