# Feature: Log Viewer

> Công cụ dev: nhập địa chỉ máy đang chạy ứng dụng Log Viewer để xem realtime
> mọi lần app gọi API (request, response, lỗi).

## Tổng quan

- **Đối tượng sử dụng:** dev và QC. Không có giao diện nào dành cho người dùng cuối.
- **Màn hình:** popup `LogViewerDialog`, mở bằng cách chạm 10 lần liên tiếp vào
  widget bọc trong `LogViewerTapTrigger` (logo hoặc dòng version). Chỉ có ở bản
  dev và stg.
- **Trạng thái:** đang phát triển.
- **Spec gốc:** không có spec BA. Yêu cầu trực tiếp từ longnd-ttlab, định dạng
  log giữ nguyên như dự án `prj-we-livesystem-user-performer-mobile-app`.
- **Test case QC:** chưa có.

## Luồng chức năng

### Luồng chính

1. Dev chạm 10 lần liên tiếp vào widget có `LogViewerTapTrigger`; hai lần chạm
   cách nhau quá 2 giây thì đếm lại từ đầu.
2. Popup hiện ô nhập địa chỉ, điền sẵn địa chỉ đang lưu (nếu có).
3. Dev nhập `IP:port` của máy chạy Log Viewer (ví dụ `192.168.8.82:8080`) hoặc
   URL đầy đủ, rồi bấm **Save**. Địa chỉ được lưu vào `SharedPreferences`.
4. Từ lúc đó, mọi request đi qua `dioProvider` được gửi sang Log Viewer bằng
   `POST <địa chỉ>` với body JSON:
   - trước khi gửi: `{id, request: {method, uri, headers, data, queryParameters}}`
   - nhận response: `{id, response: {status, message, uri, data}}`
   - gặp lỗi: `{id, error: {status, type, message, uri, errors, data}}`
5. Log Viewer ghép request với response / lỗi theo `id`.
6. Bấm **Clear** để xoá địa chỉ, app ngừng gửi log.

```mermaid
sequenceDiagram
    participant App as App (Dio)
    participant I as LogViewerInterceptor
    participant LV as Log Viewer (máy dev)
    participant S as Server
    App->>I: request
    I--)LV: POST {id, request}
    I->>S: request
    S-->>I: response / lỗi
    I--)LV: POST {id, response} / {id, error}
    I-->>App: response / lỗi (không đổi)
```

### Luồng phụ / trường hợp lỗi

| Tình huống | Hành vi mong đợi |
|---|---|
| Địa chỉ nhập sai định dạng | Hiện lỗi dưới ô nhập, không lưu |
| Ô nhập để trống rồi Save | Như Clear: xoá địa chỉ, ngừng gửi log |
| Mở popup khi địa chỉ đã lưu chưa tải xong (vừa mở app, chưa có request nào) | Popup hiện vòng chờ, chỉ có nút Cancel; tải xong mới hiện ô nhập đã điền sẵn địa chỉ, để Save không vô tình xoá địa chỉ đang lưu |
| Bản prod | Chạm 10 lần không có tác dụng, không gửi log nào |
| Không kết nối được tới Log Viewer | Bỏ qua, request thật vẫn chạy bình thường |
| Access token hết hạn, app refresh rồi gửi lại | Lần gửi lại hiện thêm một log request cùng `id` với request gốc; lệnh refresh token cũng có log riêng |

## API sử dụng

Feature không gọi API của server. Log được `POST` tới địa chỉ dev nhập, qua một
`Dio` riêng không có interceptor để không tự log chính nó.

## State

| Provider | Loại | Giữ gì |
|---|---|---|
| `logViewerEndpointControllerProvider` | `AsyncNotifier`, keepAlive | Địa chỉ Log Viewer đang dùng, `null` là tắt |
| `logViewerEndpointStoreProvider` | provider thường, keepAlive | Nơi lưu địa chỉ (`SharedPreferences`) |
| `logViewerInterceptorProvider` | provider thường, keepAlive | Interceptor và bộ đếm `id`, dùng chung cho Dio chính và Dio refresh token |

Phần gửi log nằm ở `lib/core/network/log_viewer/` vì `dioProvider` trong `core`
cần dùng; thư mục feature này chỉ chứa popup và widget mở popup.

## Quy tắc nghiệp vụ

- **R1** — Nhận `IP:port` (tự thêm `http://`) hoặc URL `http`/`https` đầy đủ;
  bỏ khoảng trắng hai đầu. Để trống nghĩa là tắt gửi log. (longnd-ttlab yêu cầu)
- **R2** — Địa chỉ sai định dạng (port không phải số hoặc lớn hơn 65535, thiếu
  host, scheme khác http/https, có khoảng trắng ở giữa) thì báo lỗi, không lưu.
- **R3** — Địa chỉ được lưu lại, mở lại app vẫn tiếp tục gửi log.
- **R4** — Gửi đủ request, response và lỗi của mọi lần gọi API, cùng định dạng
  JSON với Log Viewer đang dùng; request, response và lỗi của một lần gọi có
  chung `id`, mỗi lần gọi một `id` khác nhau.
- **R5** — Gửi log không bao giờ làm chậm, đổi kết quả hay làm hỏng request
  thật: không chờ gửi xong, lỗi khi gửi thì bỏ qua.
- **R6** — Request được gửi lại sau khi refresh token mang cùng `id` với request
  gốc; log hiện header thật đã gửi đi (gồm `Authorization` mới).
- **R7** — Body dạng multipart chỉ gửi tên field, giá trị field và tên, dung
  lượng của file, không gửi nội dung file.
- **R8** — Chỉ có ở môi trường dev và stg (`--dart-define=APP_ENV=dev|stg`). Ở
  prod không có popup, không gắn interceptor; thiếu `APP_ENV` hoặc giá trị lạ
  thì coi là prod. (longnd-ttlab yêu cầu)
- **R9** — Gửi nguyên dữ liệu, không che `Authorization`, mật khẩu, token.
  (longnd-ttlab chọn)
- **R10** — Body dạng nhị phân (upload, tải file) của request, response và lỗi
  chỉ gửi dung lượng `{bytes: <số byte>}`, không gửi nội dung. (longnd-ttlab
  yêu cầu, tránh app bị đứng khi mã hoá file lớn)

### Ngoại lệ so với `AGENTS.md`

- **Chuỗi hiển thị viết cứng tiếng Anh** trong popup: đây là công cụ dev, không
  qua localization. (longnd-ttlab chọn)
- **Log có token và dữ liệu cá nhân** (R9): chỉ gửi tới máy do dev tự nhập địa
  chỉ, qua mạng LAN, và chỉ ở bản dev, stg (R8). Bản prod phải build với
  `--dart-define=APP_ENV=prod` (hoặc không truyền `APP_ENV`).

## Giả định chờ xác nhận

| Mã | Chưa rõ | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| A1 | Log Viewer nhận log ở path nào | `POST` đúng địa chỉ dev nhập (thường là gốc `/`), như dự án tham khảo | longnd-ttlab |

## Lịch sử thay đổi

### R1 — Định dạng địa chỉ Log Viewer

- **Ban đầu:** nhận `IP:port` hoặc URL http/https đầy đủ, để trống là tắt.

### R4 — Nội dung log gửi đi

- **Ban đầu:** gửi request, response, lỗi theo định dạng của Log Viewer đang
  dùng; log lỗi có thêm body lỗi của server.

### R8 — Môi trường có Log Viewer

- **Ban đầu:** chỉ có ở dev và stg, prod không có; thiếu `APP_ENV` thì coi là prod.

### R9 — Dữ liệu nhạy cảm trong log

- **Ban đầu:** gửi nguyên dữ liệu, không che token, mật khẩu.

### R10 — Body nhị phân

- **Ban đầu:** body nhị phân chỉ gửi dung lượng, không gửi nội dung.
