# Feature: Router

> Khai báo mọi màn hình của app ở một chỗ và quyết định người dùng được vào màn
> nào theo trạng thái đăng nhập.

## Tổng quan

- **Đối tượng sử dụng:** mọi người dùng; đây là hạ tầng dùng chung, không phải
  màn hình riêng.
- **Màn hình:**
  - `/splash`: vòng xoay trong lúc đọc token đã lưu.
  - `/login`: trang tạm, chưa có nội dung, feature auth sẽ thay thế (A1).
  - `/`: trang chủ tạm, giữ logo có `LogViewerTapTrigger` như trước (A1).
- **Trạng thái:** đang phát triển.
- **Spec gốc:** không có spec BA. Yêu cầu trực tiếp từ longnd-ttlab: dùng
  `go_router` và `go_router_builder`, có guard đăng nhập.
- **Test case QC:** chưa có.

Tài liệu đặt trong `lib/core/router/` thay vì `lib/features/` vì router là hạ
tầng của mọi feature (A6).

## Luồng chức năng

### Luồng chính — mở app

1. App khởi động, `appRouterProvider` tạo `GoRouter` với vị trí đầu là `/`.
2. `AuthStatusController.build()` đọc token trong Keychain / Keystore. Trong lúc
   đọc, guard chuyển mọi vị trí về `/splash?from=<vị trí gốc>` (R4).
3. Đọc xong (R1): có token là đã đăng nhập, không có token hoặc token không đọc
   được là chưa đăng nhập.
4. `RouterRefreshNotifier` báo `GoRouter` chạy lại guard (R10). Guard đưa người
   dùng rời `/splash` tới `from` (R5).
5. Vị trí đó cần đăng nhập mà người dùng chưa đăng nhập thì guard chuyển sang
   `/login?from=<vị trí gốc>` (R6).

### Luồng chính — đăng nhập và quay lại

1. Người dùng đang ở `/login?from=/orders/42?tab=items`.
2. Feature auth đăng nhập thành công, lưu token, rồi gọi
   `AuthStatusController.markSignedIn()` (R3).
3. Router chạy lại guard (R10): đã đăng nhập mà đứng ở `/login` thì chuyển tới
   `from` là `/orders/42?tab=items`, không có `from` thì về `/` (R7).

### Luồng phụ — session hết hạn giữa chừng

1. Người dùng đang ở một màn hình cần đăng nhập.
2. Một request bị 401, `AuthInterceptor` refresh token và server từ chối
   refresh token. Interceptor xoá token và gọi
   `SessionExpiryController.markExpired()`.
3. `AuthStatusController` chuyển sang chưa đăng nhập (R2), router chạy lại guard
   (R10) và đưa người dùng về `/login?from=<màn hình đang mở>` (R6).

```mermaid
sequenceDiagram
    participant U as Người dùng
    participant R as GoRouter
    participant G as resolveRedirect
    participant S as AuthStatusController
    participant T as TokenStorage
    U->>R: Mở app tại /
    R->>G: /, trạng thái đang tải
    G-->>R: /splash?from=/
    S->>T: read()
    T-->>S: token / null
    S-->>R: trạng thái đổi (RouterRefreshNotifier)
    R->>G: /splash?from=/
    G-->>R: / (đã đăng nhập) hoặc /login?from=/ (chưa đăng nhập)
```

### Luồng phụ / trường hợp lỗi

| Tình huống | Hành vi mong đợi |
|---|---|
| Token trong máy không đọc được | Coi như chưa đăng nhập, đưa về `/login` (R1) |
| Trạng thái đăng nhập lỗi bất thường | Coi như chưa đăng nhập (R9) |
| Deep link mang `from` trỏ ra ngoài app (`https://...`, `//host`) | Bỏ qua `from`, dùng vị trí mặc định (R8) |
| Đường dẫn không có trong app | Về `/`, guard quyết định tiếp (R11) |
| Session hết hạn khi đang dùng | Về `/login`, giữ màn đang mở trong `from` (R2, R6) |

## Cách thêm một màn hình

1. Khai báo route có kiểu trong `app_routes.dart`: class `XxxRoute extends
   GoRouteData with $XxxRoute`, gắn `@TypedGoRoute<XxxRoute>(path: ...)`.
   Tham số đường dẫn và query là field của class; chỉ truyền id, không truyền
   object.
2. Chạy `dart run build_runner build --delete-conflicting-outputs`.
3. Điều hướng từ widget bằng `const XxxRoute().go(context)` (đổi luồng, thay
   cả stack) hoặc `await XxxRoute(id: id).push<T>(context)` (mở chồng lên, cần
   kết quả trả về). Controller không điều hướng.
4. Route công khai (vào được khi chưa đăng nhập) phải thêm path vào
   `publicPaths` trong `route_redirect.dart`.
5. Trang login thật thay `LoginPlaceholderPage` phải bọc logo hoặc dòng
   version trong `LogViewerTapTrigger`. Đây là cách duy nhất để hiện Log
   Viewer, và người chưa đăng nhập chỉ vào được `/login`, nên thiếu nó thì
   không xem được log của chính API đăng nhập.

## API sử dụng

Không gọi API của server. Trạng thái đăng nhập đọc từ `TokenStorage`.

## State

| Provider | Loại | Giữ gì |
|---|---|---|
| `authStatusControllerProvider` | `AsyncNotifier`, keepAlive | Đã đăng nhập hay chưa; đang tải là chưa biết |
| `sessionExpiryControllerProvider` | `Notifier`, keepAlive | Server đã từ chối refresh token chưa (có sẵn) |
| `routerRefreshProvider` | provider thường, keepAlive | `Listenable` báo `GoRouter` chạy lại guard khi trạng thái đăng nhập đổi |
| `appRouterProvider` | provider thường, keepAlive | Instance `GoRouter` duy nhất của app |

## Quy tắc nghiệp vụ

- **R1** — Lúc mở app, trạng thái đăng nhập lấy từ token đã lưu: có token là đã
  đăng nhập; không có token, hoặc token không đọc được, là chưa đăng nhập.
- **R2** — Khi server từ chối refresh token, trạng thái chuyển sang chưa đăng
  nhập, kể cả khi việc đó xảy ra lúc app còn đang đọc token đã lưu.
- **R3** — Feature auth báo đăng nhập xong bằng `markSignedIn()` (đã đăng nhập,
  reset cờ hết hạn) và đăng xuất bằng `markSignedOut()` (chưa đăng nhập). Hai
  hàm chỉ đổi trạng thái, ghi hoặc xoá token là việc của feature auth.
- **R4** — Chưa biết trạng thái thì mọi vị trí chuyển về `/splash`, giữ vị trí
  gốc trong `from`.
- **R5** — Biết trạng thái rồi thì `/splash` chuyển tới `from`; không có `from`
  thì về `/` nếu đã đăng nhập, về `/login` nếu chưa.
- **R6** — Route cần đăng nhập mà chưa đăng nhập thì chuyển về
  `/login?from=<vị trí gốc, giữ cả query>`.
- **R7** — `/login` vào được khi chưa đăng nhập; đã đăng nhập thì chuyển tới
  `from`, không có `from` thì về `/`.
- **R8** — `from` chỉ được dùng khi là đường dẫn trong app: bắt đầu bằng `/`,
  không có scheme, không có host.
- **R9** — Trạng thái đăng nhập lỗi thì xử lý như chưa đăng nhập.
- **R10** — Trạng thái đăng nhập đổi thì router chạy lại guard; không đổi thì
  không chạy lại.
- **R11** — Đường dẫn không khớp route nào thì về `/`. Không có unit test, QC
  kiểm trên app.

## Giả định chờ xác nhận

| Mã | Chưa rõ | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| A1 | Chưa có feature auth và trang chủ | `/login` là trang trống (chưa đăng nhập thì chưa mở được Log Viewer, chấp nhận vì chưa có API nào để xem log; trang login thật phải có trigger, xem bước 5 mục "Cách thêm một màn hình"), `/` giữ logo có `LogViewerTapTrigger`, `/splash` là vòng xoay; không có chữ hiển thị vì chưa có localization | longnd-ttlab |
| A2 | Có cần gọi API (ví dụ `/me`) để kiểm token còn hiệu lực lúc mở app không | Không, chỉ cần có token; token hết hạn do `AuthInterceptor` refresh, bị từ chối thì theo R2 | longnd-ttlab |
| A3 | Đăng nhập xong có quay lại màn đang mở dở không | Có, qua `from` | longnd-ttlab |
| A4 | Màn hình của Log Viewer có đi qua router không | Không. Log Viewer nằm trên navigator, mở màn bằng `navigator.push` qua `rootNavigatorKey`, không có deep link, không có ở prod | longnd-ttlab |
| A5 | Có cần bottom tab giữ stack riêng từng tab không | Chưa; dự án nào cần thì thêm `StatefulShellRoute` | longnd-ttlab |
| A6 | Tài liệu của hạ tầng đặt ở đâu | `lib/core/router/FEATURE.md`, theo template của feature | longnd-ttlab |

## Lịch sử thay đổi

### R1 — Trạng thái đăng nhập lúc mở app

- **Ban đầu:** có token là đã đăng nhập; không có hoặc không đọc được là chưa
  đăng nhập.

### R2 — Session hết hạn

- **Ban đầu:** server từ chối refresh token thì chuyển sang chưa đăng nhập,
  kể cả khi xảy ra lúc đang đọc token đã lưu.

### R3 — Báo đăng nhập, đăng xuất

- **Ban đầu:** `markSignedIn()` và `markSignedOut()` chỉ đổi trạng thái.

### R4 — Splash khi chưa biết trạng thái

- **Ban đầu:** mọi vị trí chuyển về `/splash`, giữ vị trí gốc trong `from`.

### R5 — Rời splash

- **Ban đầu:** tới `from`, không có thì về `/` hoặc `/login` theo trạng thái.

### R6 — Route cần đăng nhập

- **Ban đầu:** chưa đăng nhập thì về `/login`, giữ vị trí gốc kèm query trong
  `from`.

### R7 — Route công khai

- **Ban đầu:** `/login` vào được khi chưa đăng nhập; đã đăng nhập thì tới `from`
  hoặc `/`.

### R8 — Kiểm tra `from`

- **Ban đầu:** chỉ nhận đường dẫn trong app, bỏ qua giá trị có scheme hoặc host.

### R9 — Trạng thái lỗi

- **Ban đầu:** xử lý như chưa đăng nhập.

### R10 — Chạy lại guard

- **Ban đầu:** chạy lại khi trạng thái đăng nhập đổi, không chạy khi giữ nguyên.

### R11 — Đường dẫn không tồn tại

- **Ban đầu:** về `/`.
