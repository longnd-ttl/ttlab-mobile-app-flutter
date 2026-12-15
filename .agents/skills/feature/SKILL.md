---
name: feature
description: Quy trình bắt buộc khi làm một chức năng / màn hình mới từ đầu tới lúc đề xuất commit message, theo hướng test-first từ spec của BA. Dùng khi người dùng gọi /feature, $feature, hoặc yêu cầu "làm chức năng mới", "thêm màn hình", "tạo module".
argument-hint: <mô tả feature, kèm spec của BA nếu có>
---

# Làm feature mới theo chuẩn team

Feature cần làm: phần người dùng viết sau tên skill (`/feature ...` hoặc
`$feature ...`). Nếu người dùng chưa mô tả, hỏi lại trước khi làm bất cứ việc gì.
Nếu chưa có spec của BA, hỏi xem có không; không có thì dùng mô tả của người
dùng làm spec.

Thực hiện đúng thứ tự, không bỏ bước. Chi tiết từng pha nằm trong skill
`test-first`.

1. Đọc toàn bộ các file sau trước khi viết bất kỳ dòng code nào:
   - `AGENTS.md`
   - `.agents/skills/test-first/SKILL.md`
   - `.agents/skills/new-feature/SKILL.md`
   - `.agents/skills/api-integration/SKILL.md`
   - `.agents/skills/riverpod-state/SKILL.md`
   - `.agents/skills/ui-theme/SKILL.md`
   - `.agents/skills/logging/SKILL.md`
   - `.agents/skills/unit-testing/SKILL.md`
   - `.agents/skills/feature-doc/SKILL.md`
   - `.agents/skills/commit-message/SKILL.md`
2. **Rút quy tắc từ spec** (`test-first`, pha 1): trình bày quy tắc `R<n>`, điểm
   chưa rõ `A<n>` kèm giả định, danh sách tên test. Hỏi thêm các điểm skill
   `new-feature` yêu cầu (tên feature, API, phân trang…). **Dừng lại chờ người
   dùng duyệt.** Chưa viết code.
3. **Chốt hợp đồng API** (`test-first`, pha 2). Phần chưa chốt ghi thành giả định.
4. **Tạo `FEATURE.md`** theo template trong skill `feature-doc`, với quy tắc,
   giả định và API đã duyệt.
5. **Dựng khung code và viết test đỏ** (`test-first`, pha 3): khung đủ 3 lớp
   `data` / `repository` / `presentation` theo skill `new-feature`, thân hàm
   repository và controller là `throw UnimplementedError()`; chạy
   `dart run build_runner build --delete-conflicting-outputs`; viết test theo
   danh sách đã duyệt; chạy `flutter test` và báo kết quả đỏ. Nhắc người dùng
   chạy `git add test/` làm mốc khoá test.
6. **Viết code cho xanh** (`test-first`, pha 4): không sửa file nào trong
   `test/`. Test sai hoặc thiếu thì dừng lại hỏi.
7. Viết page, widget, route theo skill `new-feature`.
8. Chạy lần lượt và sửa cho sạch:
   `dart run build_runner build --delete-conflicting-outputs`,
   `dart format .`, `flutter analyze`, `dart run tool/check_rules.dart`, `flutter test`.
9. Tự soát lại "Checklist trước khi báo hoàn thành" trong `AGENTS.md` và báo
   từng mục đã đạt hay chưa. Báo thêm: có sửa file nào trong `test/` sau mốc
   khoá không, và các giả định `A<n>` còn chờ BA.
10. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
    Không tự chạy `git commit`.
