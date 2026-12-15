# Feature: Theme — màu sắc

> Khai báo mọi màu của app ở một chỗ, theo hai tầng: bảng màu gốc từ design và
> màu theo vai trò mà widget dùng. Đổi brand hay thêm dark mode không phải sửa
> widget nào.

## Tổng quan

- **Đối tượng sử dụng:** mọi dev; đây là hạ tầng dùng chung, không phải màn hình.
- **Màn hình:** không có.
- **Trạng thái:** đang phát triển. Mới có màu; text style và spacing sẽ thêm sau
  vào cùng thư mục.
- **Spec gốc:** không có spec BA. Yêu cầu trực tiếp từ longnd-ttlab: mọi màu
  khai báo tập trung, cấm `Color(0xFF...)` và `Colors.white` trong code.
- **Test case QC:** chưa có.

Tài liệu đặt trong `lib/core/theme/` vì theme là hạ tầng của mọi feature, giống
`lib/core/router/FEATURE.md`.

## Cấu trúc

| File | Vai trò | Ai được dùng |
|---|---|---|
| `app_palette.dart` | Bảng màu gốc lấy từ design (`brand50`…`brand900`, `neutral0`…`neutral1000`, `red`, `green`, `amber`, `blue`). Nơi duy nhất viết giá trị màu. | Chỉ `core/theme` (R1, R2) |
| `app_colors.dart` | `AppColors`: màu theo vai trò (`primary`, `textSecondary`, `surface`, `border`, `danger`…), một bản `light` và một bản `dark`, mỗi vai trò trỏ vào `AppPalette`. Có extension `context.colors`. | Widget, qua `context.colors` (R3) |
| `app_theme.dart` | `AppTheme.light()` / `AppTheme.dark()`: dựng `ThemeData`, `ColorScheme` của Material lấy từ `AppColors` (R6). | `main.dart` |

## Luồng chức năng

### Dùng màu trong widget

```dart
Text(title, style: TextStyle(color: context.colors.textSecondary));
Container(color: context.colors.surface);
```

1. Widget gọi `context.colors.<vai trò>`.
2. `context.colors` lấy `AppColors` đang gắn trong `Theme`: bản `light` hay
   `dark` tuỳ `themeMode` của `MaterialApp`.
3. Mỗi vai trò trỏ vào một màu trong `AppPalette`.

Widget Material tự chọn màu (nút, dialog, ô nhập, `Scaffold`) cũng ra đúng màu
brand, vì `ColorScheme` dựng từ cùng `AppColors` (R6).

### Thêm một màu design mới

1. Màu gốc chưa có thì thêm vào `AppPalette`, đặt tên theo dải màu và độ đậm
   (`brand350`, `teal500`), không đặt theo chỗ dùng.
2. Thêm một vai trò vào `AppColors`: field kèm dartdoc nói dùng ở đâu, gán cho
   cả `light` và `dark`, thêm vào `copyWith` và `lerp`.
3. Widget dùng `context.colors.<vai trò mới>`.

Màu mờ (overlay, chữ bị vô hiệu) cũng là một vai trò, với giá trị alpha nằm
trong `AppPalette` (R4). Ví dụ có sẵn: `scrim` = `AppPalette.black50`.

### Áp cho dự án mới

Thay giá trị trong `app_palette.dart` theo design của dự án, giữ tên. Nếu design
dùng dải màu khác thì đổi tên trong `AppPalette` và sửa phần gán của `light` /
`dark` trong `AppColors`; widget không phải sửa.

## Xử lý lỗi

| Tình huống | Hành vi |
|---|---|
| `context.colors` gọi dưới một `Theme` không có `AppColors` | Ném lỗi null check ngay khi chạy thử: mọi theme của app phải dựng qua `AppTheme` |

## API sử dụng

Không gọi API.

## State

Không có provider. `themeMode` đặt cố định trong `main.dart` (R8).

## Quy tắc nghiệp vụ

Các quy tắc R1–R5 do `dart run tool/check_rules.dart` kiểm (quy tắc `color`),
áp cho `lib/` trừ `lib/core/theme/`.

- **R1** — Chỉ `lib/core/theme/` được tạo màu: cấm `Color(...)`, mọi hàm tĩnh
  `Color.xxx(...)` (`fromARGB`, `fromRGBO`, `lerp`…), `Colors.xxx`,
  `CupertinoColors.xxx`. Ngoại lệ duy nhất là `Colors.transparent`.
- **R2** — Chỉ `lib/core/theme/` được import `app_palette.dart`; widget không
  chọn màu gốc mà chọn vai trò.
- **R3** — Widget lấy màu qua `context.colors`; cấm đọc `.colorScheme` ngoài
  `lib/core/theme/`.
- **R4** — Cấm pha độ mờ tại chỗ (`.withOpacity`, `.withValues`, `.withAlpha`)
  ngoài `lib/core/theme/`; màu mờ khai báo thành vai trò.
- **R5** — Code trong `test/` không bị kiểm quy tắc màu.
- **R6** — `AppTheme.light()` / `dark()` gắn `AppColors.light` / `dark` làm
  extension, `ColorScheme` và nền `Scaffold` lấy từ vai trò của `AppColors`.
- **R7** — `AppColors.lerp` chuyển từng vai trò theo `Color.lerp`, để đổi sáng /
  tối mượt; `lerp` với `null` giữ nguyên.
- **R8** — App chạy chế độ sáng (`ThemeMode.light`), bản tối dựng sẵn để dự án
  có design tối bật lên. Không có unit test, QC kiểm trên app.

## Giả định chờ xác nhận

| Mã | Chưa rõ | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| A1 | Màu brand và bảng màu của design | Tạm dùng tông tím của app trước đây (`brand500` = `#6F3CC8`), dải xám và màu trạng thái chuẩn; mỗi dự án thay bằng design của mình | Designer |
| A2 | Danh sách vai trò màu | 18 vai trò trong `AppColors`, đủ cho màn hình cơ bản; dự án thêm vai trò khi design cần | Designer |
| A3 | Bảng màu tối | Dựng sẵn theo dải màu, chưa được design duyệt, nên app chạy sáng (R8) | Designer |

## Ngoại lệ so với `AGENTS.md`

- `Colors.transparent` được viết thẳng trong widget: không phải màu thiết kế,
  không đổi theo brand hay dark mode. (longnd-ttlab chọn)

## Lịch sử thay đổi

### R1 — Chỉ core/theme được tạo màu

- **Ban đầu:** cấm `Color(...)`, `Color.xxx(...)`, `Colors.xxx`,
  `CupertinoColors.xxx` ngoài `lib/core/theme/`, trừ `Colors.transparent`.

### R2 — Bảng màu gốc chỉ dùng trong core/theme

- **Ban đầu:** chỉ `lib/core/theme/` được import `app_palette.dart`.

### R3 — Lấy màu qua context.colors

- **Ban đầu:** cấm `.colorScheme` ngoài `lib/core/theme/`.

### R4 — Không pha độ mờ tại chỗ

- **Ban đầu:** cấm `.withOpacity`, `.withValues`, `.withAlpha` ngoài
  `lib/core/theme/`.

### R5 — Không kiểm màu trong test

- **Ban đầu:** quy tắc màu không áp cho `test/`.

### R6 — Theme dựng từ AppColors

- **Ban đầu:** `ColorScheme`, nền `Scaffold` và extension lấy từ `AppColors`.

### R7 — Chuyển sáng / tối

- **Ban đầu:** `lerp` theo từng vai trò, `null` giữ nguyên.

### R8 — Chế độ sáng mặc định

- **Ban đầu:** `ThemeMode.light`, bản tối dựng sẵn.
