---
name: feature-doc
description: Quy tắc về file FEATURE.md của mỗi feature — tài liệu mô tả luồng
  chức năng và lịch sử thay đổi. Dùng khi tạo feature mới, khi sửa bất kỳ code
  nào trong một feature đã có, hoặc khi được hỏi "feature này chạy thế nào".
---

# FEATURE.md của mỗi feature

Mỗi feature có đúng một file tài liệu đặt cạnh code:

```
lib/features/<feature>/FEATURE.md
```

File này là nguồn thông tin duy nhất về **feature đó hoạt động ra sao** và
**đã thay đổi những gì**. Template đầy đủ: `template.md` trong thư mục skill
này — copy nguyên cấu trúc, không tự bịa thêm mục.

## Hai luật bắt buộc

1. **Tạo feature mới** → tạo luôn `FEATURE.md`, điền đủ các mục, không để
   placeholder rỗng.
2. **Thay đổi hành vi của feature đã có** → trước khi báo hoàn thành, phải:
   - cập nhật mục **Lịch sử thay đổi** của đúng quy tắc / luồng bị sửa, và
   - sửa lại các mục bị ảnh hưởng (luồng, API, state, quy tắc nghiệp vụ).

Thay đổi **không làm đổi hành vi** (đổi tên biến, tách hàm, format lại code,
sửa test) thì không ghi vào tài liệu — git log đã đủ. Tài liệu này chỉ kể
chuyện chức năng chạy thế nào và vì sao nó đổi.

## Đọc trước khi sửa

Khi được giao sửa hoặc mở rộng một feature đã có, **đọc `FEATURE.md` của
feature đó trước khi đọc code**. Nếu phát hiện tài liệu mô tả sai so với code
hiện tại, sửa tài liệu cho đúng và nói rõ điều đó trong phần trả lời — không
im lặng bỏ qua.

## Viết mục "Luồng chức năng"

Đây là phần có giá trị nhất, viết kỹ nhất. Mô tả theo **hành vi người dùng**,
không phải theo tên hàm:

- Luồng chính: đánh số từng bước từ lúc người dùng vào màn hình tới lúc kết thúc.
- Luồng phụ và trường hợp lỗi: hết hạn token, mất mạng, danh sách rỗng, thao
  tác bị từ chối.
- Mỗi bước có gọi API thì ghi rõ endpoint, để đọc xong biết ngay màn hình này
  chạm vào những API nào.
- Dùng sơ đồ `mermaid` khi luồng có nhánh hoặc có nhiều bên tham gia.

## Viết mục "Quy tắc nghiệp vụ"

Mỗi quy tắc có một mã `R<n>` và trỏ về vị trí trong spec của BA:

```markdown
- **R2** — Lọc theo tháng tính theo ngày tạo đơn, không theo ngày giao. (spec mục 2.4)
```

- Mã đánh tăng dần trong một feature, **không bao giờ dùng lại**: quy tắc bị gỡ
  thì giữ mã đó trong Lịch sử thay đổi, quy tắc mới lấy mã tiếp theo.
- Tên `group` trong unit test bắt đầu bằng mã quy tắc (`'R2 - ...'`), nên đổi
  mã là làm đứt liên kết giữa test và tài liệu.
- Quy tắc không có trong spec (người dùng hoặc khách yêu cầu trực tiếp) thì ghi
  nguồn đó thay cho mục spec.

## Viết mục "Giả định chờ xác nhận"

Điểm spec chưa rõ hoặc phần hợp đồng API chưa chốt mà vẫn phải làm tiếp thì ghi
thành giả định `A<n>` (xem skill `test-first`): nội dung chưa rõ, giả định đang
dùng trong code, cần hỏi ai.

- Mục này mô tả **trạng thái hiện tại**: khi BA trả lời, xoá dòng `A<n>` khỏi
  bảng và ghi kết quả thành quy tắc `R<n>`. Câu trả lời được lưu lại trong Lịch
  sử thay đổi, không mất.
- BA trả lời **giống** giả định: thêm `R<n>`, thêm dòng Lịch sử thay đổi với lý
  do "BA xác nhận giả định A<n>".
- BA trả lời **khác** giả định: đây là đổi hành vi. Làm như mọi lần đổi hành
  vi, lý do ghi là câu trả lời của BA.
- Không còn giả định nào thì ghi "Không có", không xoá mục.

## Viết mục "API sử dụng"

Cột **Hợp đồng** ghi `đã chốt` hoặc `chưa chốt (A<n>)`. Hợp đồng chưa chốt nghĩa
là model và fixture đang dựng theo giả định, BE đổi là phải sửa lại.

## Viết mục "Lịch sử thay đổi"

Đây **không phải** nhật ký commit và **không** chép code thay đổi. Đây là lịch
sử tiến hoá của từng quy tắc: đọc một mục là thấy được quy tắc đó ban đầu thế
nào, bị sửa mấy lần, ai sửa, vì sao, và hiện tại đang là gì.

Gom theo **chủ đề**, không gom theo ngày. Mỗi chủ đề là một quy tắc nghiệp vụ
hoặc một bước trong luồng. Trong mỗi chủ đề, các lần sửa xếp theo thứ tự thời
gian, **cũ nhất ở trên**, để đọc từ trên xuống là thấy được diễn biến.

```markdown
### R1 — Validate mật khẩu ở màn hình đăng nhập

- **Ban đầu:** chỉ cho phép ký tự chữ.
- **20/10/2026 — longnd-ttlab:** cho phép chữ và số. (Khách yêu cầu)
- **22/10/2026 — longnd-ttlab:** cho phép chữ, số và ký tự đặc biệt.
  (Khách yêu cầu tăng độ mạnh mật khẩu)
- **25/10/2026 — anhnt-ttlab:** cho phép chữ, số và ký tự đặc biệt, **trừ `$`**.
  (Khách báo lỗi: `$` làm hỏng tin nhắn SMS gửi từ hệ thống cũ)

### R2 — Số lần nhập sai mật khẩu

- **Ban đầu:** không giới hạn.
- **02/11/2026 — longnd-ttlab:** sai 5 lần thì khoá 15 phút. (Yêu cầu bảo mật
  từ phía khách)
```

Quy tắc viết:

- Dòng đầu mỗi chủ đề luôn là **Ban đầu:** — mô tả quy tắc lúc mới làm.
- Mỗi lần sửa ghi **trạng thái đầy đủ SAU khi sửa**, không ghi kiểu "sửa thêm
  một chút", "bỏ bớt điều kiện". Người đọc phải hiểu được quy tắc hiện tại chỉ
  bằng cách đọc dòng cuối cùng, không cần ghép các dòng lại.
- Định dạng dòng: `**<DD/MM/YYYY> — <git username>:** <quy tắc sau khi sửa>.
  (<lý do / ai yêu cầu>)`
- `<git username>` lấy bằng `git config user.name` của người thực hiện thay đổi.
- Phần trong ngoặc là **lý do** — khách yêu cầu gì, QA báo lỗi gì, ticket nào.
  Đây là thông tin git không có và là lý do chính file này tồn tại. Không bỏ
  trống; nếu không rõ lý do thì hỏi lại trước khi ghi.
- Không xoá, không sửa lại dòng cũ. Quy tắc bị gỡ bỏ thì thêm dòng cuối nói rõ
  đã gỡ và vì sao.
- Chủ đề mới phát sinh thì thêm mục `###` mới, không nhồi vào mục có sẵn.
- Chủ đề là một quy tắc nghiệp vụ thì tiêu đề bắt đầu bằng mã của nó:
  `### R2 — Lọc đơn theo tháng`.
- Không ghi tên file, tên hàm, số dòng, hash commit — ghi quy tắc nghiệp vụ.

## Ngôn ngữ

`FEATURE.md` viết bằng **tiếng Việt** — đây là tài liệu cho team đọc, không
phải code, nên luật "code viết tiếng Anh" không áp dụng ở đây. Tên hàm, tên
class, endpoint giữ nguyên tiếng Anh như trong code.
