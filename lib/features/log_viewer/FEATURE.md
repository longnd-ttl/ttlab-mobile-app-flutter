# Feature: Log Viewer

> Công cụ dev: xem mọi lần app gọi API (request, response, lỗi), ngay trong
> app qua nút nổi con bọ, hoặc realtime trên máy đang chạy ứng dụng Log Viewer.

## Tổng quan

- **Đối tượng sử dụng:** dev và QC. Không có giao diện nào dành cho người dùng cuối.
- **Màn hình:** chỉ có ở bản dev và stg.
  - Nút nổi con bọ `ApiLogBubble`, hiện sau khi chạm 10 lần liên tiếp vào widget
    bọc trong `LogViewerTapTrigger` (logo hoặc dòng version).
  - `ApiLogPage` (danh sách log API) và `ApiLogDetailPage` (chi tiết một lần
    gọi), mở bằng cách bấm vào nút nổi.
  - Popup `LogViewerDialog` nhập địa chỉ Log Viewer, mở khi chạm tới lần thứ 15.
- **Trạng thái:** đang phát triển.
- **Spec gốc:** không có spec BA. Yêu cầu trực tiếp từ longnd-ttlab.
- **Test case QC:** chưa có.

## Luồng chức năng

### Luồng chính — xem log trong app

1. Từ lúc app khởi động, `ApiLogInterceptor` ghi mọi lần gọi API vào
   `apiLogControllerProvider` (chỉ trong RAM), kể cả khi nút nổi đang ẩn.
2. Dev chạm 10 lần liên tiếp vào widget có `LogViewerTapTrigger`; hai lần chạm
   cách nhau quá 2 giây thì đếm lại từ đầu. Nút nổi con bọ hiện ra.
3. Dev kéo nút nổi tới chỗ bất kỳ, bấm vào để mở `ApiLogPage`: danh sách log mới
   nhất ở trên, mỗi dòng có status, method, path, thời điểm gọi, thời gian chạy.
4. Bấm một dòng để mở `ApiLogDetailPage` với ba tab Overview / Request /
   Response, có nút copy toàn bộ log.
5. Bấm nút x cạnh con bọ để ẩn nút nổi.

### Luồng chính — gửi log sang Log Viewer

1. Dev chạm tiếp tới lần thứ 15 liên tiếp (tính cả 10 lần hiện nút nổi).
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
| Bấm ra ngoài popup | Popup không đóng; chỉ đóng bằng Cancel, Save hoặc Clear (longnd-ttlab yêu cầu) |
| Mở popup khi địa chỉ đã lưu chưa tải xong (vừa mở app, chưa có request nào) | Popup hiện vòng chờ, chỉ có nút Cancel; tải xong mới hiện ô nhập đã điền sẵn địa chỉ, để Save không vô tình xoá địa chỉ đang lưu |
| Bản prod | Chạm bao nhiêu lần cũng không có tác dụng, không có nút nổi, không ghi và không gửi log nào |
| Gọi API khi nút nổi đang ẩn | Vẫn ghi log, hiện nút nổi lên là thấy |
| Đang mở popup (dialog, bottom sheet) | Nút nổi tạm ẩn, đóng popup thì hiện lại đúng chỗ cũ |
| Hơn 500 lần gọi API | Chỉ giữ 500 log mới nhất |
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
| `apiLogControllerProvider` | `Notifier`, keepAlive | Danh sách log API trong RAM, mới nhất ở đầu, tối đa 500 |
| `apiLogInterceptorProvider` | provider thường, keepAlive | Interceptor ghi log API, dùng chung cho Dio chính và Dio refresh token |
| `apiLogBubbleControllerProvider` | `AsyncNotifier`, keepAlive | Nút nổi đang hiện hay ẩn, lưu trong `SharedPreferences` |

Phần ghi và gửi log nằm ở `lib/core/network/log_viewer/` vì `dioProvider`
trong `core` cần dùng; thư mục feature này chỉ chứa phần giao diện và trạng thái
hiện / ẩn của nút nổi. Feature không gọi API nào nên không có lớp `data`;
`ApiLogBubbleRepository` chỉ đọc, ghi trạng thái nút nổi trong
`SharedPreferences`.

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
- **R11** — Đếm số lần chạm liên tiếp vào `LogViewerTapTrigger`, hai lần chạm
  cách nhau quá 2 giây thì đếm lại từ 1: lần thứ 10 hiện nút nổi, lần thứ 15 mở
  popup nhập địa chỉ rồi đếm lại từ đầu. (longnd-ttlab yêu cầu)
- **R12** — Nút nổi con bọ nằm trên mọi màn hình, kéo thả được tới bất kỳ đâu
  nhưng không ra ngoài màn hình; bấm vào mở danh sách log API, màn log đang mở
  thì không mở thêm. Khi có popup (dialog, bottom sheet, menu), kể cả popup
  nhập địa chỉ Log Viewer, nút nổi ẩn đi để popup che toàn bộ màn hình.
  (longnd-ttlab yêu cầu)
- **R13** — Nút x cạnh con bọ ẩn nút nổi. Trạng thái hiện / ẩn được lưu lại, mở
  lại app vẫn giữ.
- **R14** — Ghi mọi lần gọi API của mọi Dio trong app từ lúc khởi động, gồm
  request chạy ngầm, lệnh refresh token và request được gửi lại sau khi refresh,
  kể cả khi nút nổi đang ẩn. Dio gửi log sang Log Viewer không bị ghi.
- **R15** — Mỗi log có method, URL, status, thời điểm bắt đầu gọi, thời gian
  chạy, request header, request body, response body và thông báo lỗi nếu có.
  Body nhị phân và multipart hiển thị như R10 và R7. Danh sách mới nhất ở trên.
- **R16** — Màn danh sách có nút xoá hết log; màn chi tiết có nút copy toàn bộ.
- **R17** — Log chỉ giữ trong RAM, tắt app là mất; chỉ giữ 500 log mới nhất.

### Ngoại lệ so với `AGENTS.md`

- **Chuỗi hiển thị viết cứng tiếng Anh** trong popup, nút nổi, màn danh sách
  và màn chi tiết log: đây là công cụ dev, không qua localization.
  (longnd-ttlab chọn)
- **Màn log hiện nguyên header, body** (R9, R15), kể cả token và mật khẩu: chỉ
  xem trên chính máy đang chạy bản dev, stg.
- **Màn log mở bằng `navigator.push(MaterialPageRoute(...))`**, không đi qua
  `core/router`: nút nổi nằm trong `MaterialApp.builder`, phía trên navigator,
  nên đẩy màn qua `rootNavigatorKey`; màn log không cần deep link và không có
  ở prod. (longnd-ttlab chọn, giả định A4 của `core/router`)
- **Log có token và dữ liệu cá nhân** (R9): chỉ gửi tới máy do dev tự nhập địa
  chỉ, qua mạng LAN, và chỉ ở bản dev, stg (R8). Bản prod phải build với
  `--dart-define=APP_ENV=prod` (hoặc không truyền `APP_ENV`).

## Giả định chờ xác nhận

| Mã | Chưa rõ | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| A1 | Log Viewer nhận log ở path nào | `POST` đúng địa chỉ dev nhập (thường là gốc `/`) | longnd-ttlab |
| A2 | App chưa có splash screen | Nút nổi bọc trong `MaterialApp.builder`, hiện trên mọi màn hình; khi có splash thì ẩn nút trong lúc splash hiện | longnd-ttlab |
| A3 | App chưa có background service | Chỉ ghi API trên isolate chính; khi thêm background service thì chuyển log từ isolate nền về bằng `service.invoke`, đánh dấu `[BG]` | longnd-ttlab |
| A4 | Lần đầu cài app, nút nổi hiện hay ẩn | Ẩn ở cả dev và stg, chạm 10 lần mới hiện | longnd-ttlab |
| A5 | Body rất lớn | Mỗi body giữ tối đa 100.000 ký tự, phần sau cắt bỏ kèm ghi chú `(truncated, n chars)` | longnd-ttlab |
| A6 | Định dạng thời điểm gọi | Giờ thiết bị, `HH:mm:ss.SSS` | longnd-ttlab |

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

### R11 — Số lần chạm

- **Ban đầu:** chạm 10 lần liên tiếp mở popup nhập địa chỉ.
- **2026-12-09 — longnd-ttlab:** lần thứ 10 hiện nút nổi con bọ, lần thứ 15 mới
  mở popup nhập địa chỉ. Lý do: thêm màn xem log API ngay trong app.
