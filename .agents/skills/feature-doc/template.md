# Feature: <Tên feature>

> Mô tả một câu: feature này cho phép người dùng làm gì.

## Tổng quan

- **Đối tượng sử dụng:** <user đã đăng nhập / khách / admin>
- **Màn hình:** <liệt kê các màn hình thuộc feature>
- **Trạng thái:** <đang phát triển / đã phát hành từ bản x.y.z>
- **Spec gốc:** <link hoặc tên tài liệu spec của BA, kèm phiên bản>
- **Test case QC:** <link bộ test case / chưa có>

## Luồng chức năng

### Luồng chính

1. Người dùng mở màn hình X từ <nơi nào>.
2. `XController.build()` gọi `XRepository.getX()` → `GET /x`.
3. Danh sách hiển thị dạng lưới, mỗi item hiện <các thông tin gì>.
4. Người dùng chạm vào một item → điều hướng sang màn hình chi tiết, truyền `id`.
5. Màn hình chi tiết gọi song song `GET /x/{id}` và `GET /x/{id}/related`.

```mermaid
sequenceDiagram
    participant U as Người dùng
    participant C as XController
    participant R as XRepository
    participant A as API
    U->>C: Mở màn hình
    C->>R: getX()
    R->>A: GET /x
    A-->>R: danh sách
    R-->>C: List<XModel>
    C-->>U: Hiển thị danh sách
```

### Luồng phụ / trường hợp lỗi

| Tình huống | Hành vi mong đợi |
|---|---|
| Danh sách rỗng | Hiện màn hình trống kèm nút thử lại |
| Mất mạng | Hiện `AppErrorView` với nút thử lại, giữ nguyên dữ liệu cũ nếu có |
| Token hết hạn (401) | Đăng xuất và đưa về màn hình đăng nhập |

## API sử dụng

| Endpoint | Method | Hàm ở `data` | Dùng ở | Hợp đồng |
|---|---|---|---|---|
| `/x` | GET | `XApi.fetchX()` | `XRepository.getX()` | đã chốt |
| `/x/{id}` | GET | `XApi.fetchXDetail()` | `XRepository.loadXPage()` | chưa chốt (A2) |

## State

| Provider | Loại | Giữ gì |
|---|---|---|
| `xListControllerProvider` | `AsyncNotifier` | Danh sách X của trang hiện tại |
| `xRepositoryProvider` | provider thường | Instance repository |

## Quy tắc nghiệp vụ

- **R1** — <Ví dụ: chỉ hiển thị sản phẩm có `status = active`.> (spec mục <x.y>)
- **R2** — <Ví dụ: giá hiển thị đã gồm thuế, server trả giá chưa thuế.> (spec mục <x.y>)

## Giả định chờ xác nhận

> Điểm spec chưa rõ hoặc hợp đồng API chưa chốt. Code và test đang chạy theo cột
> "Giả định đang dùng". BA trả lời thì xoá dòng, chuyển thành quy tắc `R<n>`.
> Không còn giả định thì ghi "Không có".

| Mã | Chưa rõ | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| A1 | <Ví dụ: spec không nói danh sách rỗng hiển thị gì> | <Hiện trạng thái rỗng kèm nút thử lại> | BA |
| A2 | <Ví dụ: BE chưa chốt field `related` có thể null không> | <Coi như luôn có, có thể là list rỗng> | BE |

## Lịch sử thay đổi

> Gom theo từng quy tắc / luồng, không gom theo ngày. Trong mỗi mục, cũ nhất ở
> trên. Mỗi dòng ghi trạng thái **đầy đủ sau khi sửa** kèm lý do.

### R1 — <Tên quy tắc, hoặc tên bước trong luồng nếu không phải quy tắc>

- **Ban đầu:** <quy tắc lúc mới làm feature>.
- **<DD/MM/YYYY> — <git username>:** <quy tắc sau khi sửa>. (<lý do / ai yêu cầu>)

### R2 — <Quy tắc khác>

- **Ban đầu:** <...>.
