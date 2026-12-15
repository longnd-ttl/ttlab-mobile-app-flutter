---
name: ui-theme
description: Quy tắc khai báo và sử dụng màu trong app này — bảng màu gốc
  AppPalette, màu theo vai trò AppColors, lấy màu qua context.colors, cách thêm
  màu mới, màu mờ, dark mode. Dùng khi viết hoặc sửa widget, page, khi design có
  màu mới, khi gặp lỗi check_rules quy tắc `color`.
---

# Màu sắc

Luồng chức năng và quy tắc gốc nằm ở `lib/core/theme/FEATURE.md`. Skill này là
cách áp dụng khi viết code.

## Hai tầng

| Tầng | File | Chứa gì | Ai dùng |
|---|---|---|---|
| Màu gốc | `lib/core/theme/app_palette.dart` | Giá trị từ design, đặt tên theo dải màu: `brand500`, `neutral200`, `red500`, `black50` | **Chỉ** `lib/core/theme/` |
| Màu theo vai trò | `lib/core/theme/app_colors.dart` | `AppColors`: `primary`, `textSecondary`, `surface`, `border`, `danger`, `scrim`… mỗi vai trò có giá trị cho `light` và `dark` | Widget, qua `context.colors` |

Widget chọn **vai trò** ("chữ phụ", "viền ô nhập"), không chọn màu gốc
("xám 600"). Nhờ vậy đổi brand, đổi design hay bật dark mode chỉ sửa
`lib/core/theme/`, không đụng vào widget nào.

## Dùng màu trong widget

```dart
// GOOD
import '../../../../core/theme/app_colors.dart';

final colors = context.colors;
Container(color: colors.surface);
Text(label, style: TextStyle(color: colors.textSecondary));
Icon(Icons.check, color: colors.success);
```

```dart
// BAD - each line is blocked by check_rules, rule `color`
Container(color: Color(0xFFFFFFFF));
Text(label, style: TextStyle(color: Colors.grey));
Icon(Icons.check, color: AppPalette.green500);         // palette outside core/theme
final c = Theme.of(context).colorScheme.primary;        // use context.colors.primary
Container(color: context.colors.textPrimary.withValues(alpha: 0.5));
```

Ngoại lệ duy nhất: `Colors.transparent`, vì không phải màu thiết kế và không đổi
theo brand hay dark mode.

Widget Material (nút, dialog, ô nhập, `Scaffold`) đã tự lấy màu đúng vì
`ColorScheme` dựng từ `AppColors` trong `AppTheme`. Không cần truyền màu cho
chúng trừ khi design khác mặc định.

## Design có màu chưa có vai trò

Không pha màu tại chỗ. Làm theo thứ tự:

1. Tìm trong `AppColors` một vai trò đúng **ý nghĩa** (không phải chỉ đúng mã
   màu). Có thì dùng.
2. Không có thì thêm vai trò vào `AppColors`:
   - field kèm dartdoc một dòng nói dùng ở đâu;
   - giá trị cho cả `light` và `dark`;
   - thêm vào `copyWith`, `lerp`, `==` và `hashCode`.
3. Màu gốc chưa có thì thêm vào `AppPalette`, đặt tên theo dải màu và độ đậm
   (`teal500`, `black20`), không theo chỗ dùng (`loginButtonBlue`).
4. Hai màn hình cùng ý nghĩa thì dùng chung một vai trò. Không tạo vai trò
   riêng cho từng màn hình.

### Màu mờ

`withOpacity`, `withValues`, `withAlpha` bị cấm ngoài `lib/core/theme/`. Màu mờ
là một màu của design: khai báo alpha trong `AppPalette` rồi gán cho một vai
trò, như `scrim` = `AppPalette.black50` (`0x80000000`).

## Dark mode

App chạy `ThemeMode.light` (`main.dart`). `AppColors.dark` và `AppTheme.dark()`
dựng sẵn để dự án có design tối chỉ cần đổi `themeMode` và chỉnh giá trị bản
`dark`. Thêm vai trò mới vẫn phải gán cả bản `dark`, nếu không code không
compile.

## Áp cho dự án mới

Thay giá trị trong `app_palette.dart` theo design, giữ tên. Design có dải màu
khác thì đổi tên trong `AppPalette` và phần gán của `light` / `dark` trong
`AppColors`. Widget không phải sửa.

## Máy kiểm tra gì

`dart run tool/check_rules.dart`, quy tắc `color`, áp cho `lib/` trừ
`lib/core/theme/`, không áp cho `test/`:

| Bị chặn | Thay bằng |
|---|---|
| `Color(...)`, `Color.fromARGB(...)`, `Color.fromRGBO(...)`, `Color.lerp(...)` | Vai trò trong `context.colors` |
| `Colors.xxx` (trừ `Colors.transparent`), `CupertinoColors.xxx` | Vai trò trong `context.colors` |
| Import `app_palette.dart` | Vai trò trong `context.colors` |
| `.colorScheme` | `context.colors` |
| `.withOpacity(...)`, `.withValues(...)`, `.withAlpha(...)` | Vai trò mới có alpha khai báo trong `AppPalette` |

Quy tắc `theme` riêng chặn `TextStyle(...)` gọi trực tiếp ngoài `core/theme`.

## Checklist

- [ ] Không có giá trị màu nào ngoài `lib/core/theme/`.
- [ ] Mọi màu lấy qua `context.colors.<vai trò>`.
- [ ] Vai trò mới có dartdoc, có giá trị `light` và `dark`, có mặt trong
      `copyWith`, `lerp`, `==`, `hashCode`.
- [ ] `dart run tool/check_rules.dart` sạch.
