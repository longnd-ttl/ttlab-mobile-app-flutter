---
name: fixbug
description: Quy trình bắt buộc khi sửa một bug theo hướng test-first — tìm nguyên nhân gốc, chờ xác nhận, viết test tái hiện và cho thấy test đỏ trước khi sửa code, cập nhật FEATURE.md. Dùng khi người dùng gọi /fixbug, $fixbug, đưa mã ticket bug, hoặc yêu cầu "fix bug", "sửa lỗi".
argument-hint: <mã ticket và mô tả bug>
---

# Fix bug theo chuẩn team

Bug cần sửa: phần người dùng viết sau tên skill (`/fixbug ...` hoặc
`$fixbug ...`). Nếu thiếu mô tả hoặc cách tái hiện, hỏi lại trước khi làm.

Thực hiện đúng thứ tự, không bỏ bước. Test phải đỏ **trước khi** sửa code: một
test viết sau khi đã sửa thì không chứng minh được nó bắt đúng bug.

1. Xác định feature bị ảnh hưởng, đọc `lib/features/<feature>/FEATURE.md`
   **trước khi** đọc code.
2. Đọc `AGENTS.md`, `.agents/skills/test-first/SKILL.md`,
   `.agents/skills/logging/SKILL.md`, `.agents/skills/unit-testing/SKILL.md`,
   và skill ứng với lớp phải sửa (`api-integration`, `riverpod-state`,
   `ui-theme`, `feature-doc`) trong `.agents/skills/`.
3. Đối chiếu bug với `FEATURE.md` và xếp vào đúng một loại:

   | Loại | Ví dụ | Xử lý |
   |---|---|---|
   | Code làm sai một quy tắc `R<n>` đã có | R3 nói trang ít hơn 20 đơn là trang cuối, app vẫn tải tiếp | Bug thật, làm tiếp bước 4 |
   | Hành vi đúng theo giả định `A<n>`, nhưng giả định sai | Theo A1 tháng không có đơn hiện trạng thái rỗng, QC muốn báo lỗi | Không phải bug của code. Dừng lại, người dùng hỏi BA. BA chốt rồi làm theo mục "Khi BA trả lời một giả định" của skill `test-first` |
   | Spec và `FEATURE.md` không nói tới | Spec không nói gì khi mất mạng giữa chừng lúc đang phân trang | Dừng lại, đề xuất quy tắc mới `R<n>` hoặc giả định `A<n>`, chờ người dùng / BA chốt |
   | Code đúng quy tắc, nhưng khách muốn quy tắc khác | Khách muốn lọc theo ngày giao thay vì ngày tạo | Thay đổi yêu cầu, không phải bug. Báo người dùng; làm thì vẫn theo các bước dưới, và bắt buộc ghi Lịch sử thay đổi |

4. Tìm **nguyên nhân gốc**, trình bày nguyên nhân đó kèm quy tắc `R<n>` bị vi
   phạm và **tên test tái hiện** sẽ viết, rồi **dừng lại chờ người dùng xác
   nhận** trước khi viết test hay sửa code. Cấm che triệu chứng bằng
   `try/catch`, giá trị mặc định, hay null check thừa.
5. Viết unit test tái hiện bug, đặt trong `group` có mã quy tắc
   (`'R3 - pagination'`). Test mô tả **hành vi đúng**, không mô tả bug.
   Chạy `flutter test` trên code **chưa sửa** và báo kết quả:
   - Test **đỏ** vì assertion, đúng như triệu chứng của bug: đi tiếp. Nhắc người
     dùng chạy `git add test/` làm mốc khoá test.
   - Test **xanh**: test không tái hiện được bug, hoặc nguyên nhân gốc sai.
     Không được sửa code. Quay lại bước 4.
   - Test đỏ vì lỗi compile hoặc `setUp`: sửa test cho tới khi đỏ đúng lý do.
6. Bug không tái hiện được bằng unit test (lỗi nằm ở widget, ở BE, ở nền tảng):
   nói rõ lý do và lớp nào chứa lỗi, chờ người dùng quyết. Không viết test giả
   cho có, không viết widget test nếu người dùng chưa yêu cầu.
7. Sửa code cho tới khi test tái hiện và toàn bộ test cũ đều xanh. **Không sửa
   file nào trong `test/`** ở bước này. Test cũ chuyển đỏ nghĩa là bản sửa làm
   đổi một quy tắc khác: dừng lại, nêu test nào, chờ người dùng quyết.
8. Nếu bug làm đổi quy tắc nghiệp vụ (loại thứ hai, ba, tư ở bước 3), cập nhật
   `FEATURE.md` theo skill `feature-doc`: thêm hoặc sửa `R<n>` / `A<n>`, và
   thêm một dòng vào mục **Lịch sử thay đổi** của đúng quy tắc, kèm ngày, git
   username và lý do.
9. Chạy `dart format .`, `flutter analyze`, `dart run tool/check_rules.dart`,
   `flutter test`.
10. Chạy "Checklist trước khi commit" trong `.agents/skills/logging/SKILL.md`:
    xoá hết `AppLogger.d` tạm và log vô ích. Không comment giải thích cách fix
    hay nội dung review.
11. Báo: test tái hiện đã đỏ trên code cũ và xanh trên code mới, và có sửa file
    nào trong `test/` sau mốc khoá không.
12. Đề xuất commit message theo skill `commit-message` ở cuối câu trả lời.
    Không tự chạy `git commit`.
