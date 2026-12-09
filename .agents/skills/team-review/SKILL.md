---
name: team-review
description: Review code của một nhánh trước khi push hoặc merge theo quy tắc của team — format, analyze, check_rules, test, commit message sơ sài hoặc chứa chữ ký AI, test-first (test truy về quy tắc trong FEATURE.md, test bị nới cho xanh, fix bug thiếu test tái hiện), và các quy tắc không kiểm tra tự động được. Chỉ báo lỗi để dev tự sửa, không tự sửa. Dùng khi người dùng gọi /team-review, $team-review, hoặc yêu cầu "review code", "review nhánh", "kiểm tra trước khi push", "review PR".
argument-hint: "[nhánh gốc hoặc commit mốc, mặc định main]"
---

# Review code theo quy tắc của team

Dự án không có CI. Skill này thay CI: chạy đủ các bước kiểm tra trên nhánh hiện
tại, rồi **báo lỗi để dev tự sửa**.

## Nguyên tắc khi review

- **Chỉ đọc và báo cáo.** Không sửa file, không chạy lệnh ghi đè như
  `dart format .` hay `dart fix --apply`, không `git commit`, `--amend`,
  `rebase`, `reset`, `push`. Dev tự sửa theo hướng dẫn trong báo cáo.
- Không `git checkout` sang nhánh khác. Muốn review nhánh khác thì yêu cầu dev
  checkout trước.
- Lệnh nào không chạy được (thiếu SDK, lệch phiên bản, lỗi môi trường) thì ghi
  **"không chạy được"** kèm lỗi. Không được ghi là đạt.
- Mỗi lỗi phải có vị trí cụ thể (`file:line` hoặc mã commit) và cách sửa.
  Không báo chung chung.

## Bước 1 — Xác định phạm vi

Mốc gốc là phần người dùng viết sau tên skill: tên nhánh hoặc mã commit. Nếu
không có thì dùng `main`. Mốc không phải nhánh cần review; luôn review HEAD.

```bash
BASE=$(git merge-base HEAD <nhánh gốc>)
git log --no-merges --format='%h %s' $BASE..HEAD   # các commit cần review
git diff --name-only $BASE...HEAD                   # các file đã đổi
git status --short                                  # thay đổi chưa commit
git ls-files --others --exclude-standard            # file mới chưa add
```

Có thay đổi chưa commit (kể cả file mới chưa add) thì vẫn review, nhưng tách
riêng trong báo cáo dưới mục "Chưa commit".

| Commit so với mốc | Thay đổi chưa commit | Làm gì |
|---|---|---|
| Có | Có hoặc không | Review các commit, cộng phần chưa commit |
| Không | Có | **Chỉ review phần chưa commit**: bỏ qua bước 3 (commit message), các bước khác áp cho phần chưa commit. Ghi `Phạm vi: chỉ thay đổi chưa commit, <m> file` |
| Không | Không | Báo lại cho người dùng là không có gì để review, rồi dừng |

## Bước 2 — Kiểm tra bằng máy

Chạy **hết** các lệnh, không dừng ở lệnh lỗi đầu tiên:

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
dart run tool/check_rules.dart <các file .dart đã đổi trong lib/ và test/>
flutter test
```

Danh sách file cho `check_rules` phải gồm **cả** file đổi trong các commit lẫn
file chưa commit và file mới chưa add. Bỏ sót phần chưa commit thì báo cáo ghi
"check_rules ✓" cho code chưa được kiểm:

```bash
{ git diff --name-only $BASE...HEAD; git diff --name-only HEAD; \
  git ls-files --others --exclude-standard; } \
  | grep -E '^(lib|test)/.*\.dart$' | grep -vE '\.(g|freezed)\.dart$' | sort -u
```

File đã bị xoá không còn trên đĩa thì bỏ khỏi danh sách trước khi chạy.

- `dart format` liệt kê file chưa format → mỗi file là một lỗi **Chặn**.
- `flutter analyze`: error và warning là **Chặn**, info là **Nên sửa**.
- `check_rules.dart`: mọi vi phạm là **Chặn**.
- `flutter test` fail là **Chặn**.
- Có file đổi annotation `@riverpod`, `@freezed`, `@JsonSerializable` mà
  analyze báo thiếu file `.g.dart` / `.freezed.dart` → nhắc chạy `build_runner`.

## Bước 3 — Commit message

Với **từng** commit trong phạm vi. Không có commit nào (chỉ review phần chưa
commit) thì bỏ qua bước này.

```bash
f=$(mktemp) && git log -1 --format=%B <sha> > "$f" && bash tool/git-hooks/commit-msg "$f"
```

Hook báo lỗi → **Chặn**. Sau đó tự kiểm tra thêm những điều hook không bắt được.

### Chữ ký của AI — Chặn

Tìm trong message, tên tác giả và người commit:

```bash
git log --no-merges --format='%h%n%an <%ae>%n%cn <%ce>%n%B' $BASE..HEAD \
  | grep -inE 'co-authored-by|generated (with|by)|🤖|anthropic|claude|cursor ?agent|cursoragent|codex|openai|chatgpt|copilot|gemini|\[bot\]'
```

Chặn nếu có bất kỳ dòng nào sau đây:
- `Co-Authored-By` / `Generated with` / biểu tượng 🤖;
- email `noreply@anthropic.com`, `cursoragent@cursor.com`;
- tác giả hoặc người commit là AI hay bot thay vì dev.

Từ khoá chỉ là tên thư viện hoặc tính năng (ví dụ `Add Gemini API client`) thì
không tính.

### Message sơ sài, không rõ nghĩa — Chặn

Message phải cho người chỉ đọc `git log` biết commit **làm thay đổi hành vi gì**.
Chặn khi:

- Chung chung, không nói đổi gì: `Fix`, `Fix bug`, `Update`, `Update code`,
  `Change`, `Refactor`, `WIP`, `Temp`, `Test`, `Done`, `Misc`, `Commit`,
  `Fix review`, `Fix comment`, `Update files`.
- Chỉ có mã ticket (`TTL-1234`) hoặc chỉ tên file (`Update order_controller.dart`).
- Nói một đằng, diff làm một nẻo. Đối chiếu bằng `git show --stat <sha>`, và
  đọc diff khi cần.
- Viết tiếng Việt không dấu mà hook chưa bắt được.

### Nên sửa

- Gộp quá 3 ý, hoặc gộp các thay đổi không liên quan → đề xuất tách commit.
- Động từ không ở thể mệnh lệnh (`Added`, `Fixes`).

Mỗi commit bị lỗi phải kèm **message đề xuất** viết theo skill `commit-message`,
dựa trên diff thật của commit đó.

## Bước 4 — Quy tắc máy không kiểm tra được

Đọc `git diff $BASE...HEAD -- lib test`, phần chưa commit (`git diff HEAD -- lib test`
và nội dung các file mới chưa add), cùng các file `FEATURE.md` liên quan, đối
chiếu với `AGENTS.md` và các skill trong `.agents/skills/`:

| Kiểm tra | Mức |
|---|---|
| Chuỗi hiển thị hardcode trong widget, không qua localization | Chặn |
| `setState` cho dữ liệu nghiệp vụ; widget gọi thẳng repository hoặc api | Chặn |
| Sửa trực tiếp list / field trong state (`add`, `remove`, `sort`, gán field) thay vì gán object mới | Chặn |
| Controller nhận hoặc giữ `BuildContext`, điều hướng, hiện snackbar / dialog | Chặn |
| Tham số provider family là object có thể bị sửa, hoặc `List` / `Map` tạo mới mỗi lần build | Chặn |
| Callback truyền object lấy từ `ref.watch` cho controller thay vì truyền id | Nên sửa |
| Giá trị tính được từ state (tổng, số lượng, danh sách đã lọc) lưu thành field riêng | Nên sửa |
| `catch` chỉ log rồi đi tiếp, hoặc nuốt lỗi trả `null` / `[]` | Chặn |
| Đổi hành vi mà không cập nhật `FEATURE.md`; feature mới thiếu `FEATURE.md` | Chặn |
| Feature mới thiếu unit test cho repository hoặc controller | Chặn |
| Comment dấu vết AI hoặc review: `Generated by AI`, `As requested`, `Fixed per review`, so sánh với code cũ | Chặn |
| Log vô ích còn sót (xem checklist trong skill `logging`) | Chặn |
| Comment thừa: mô tả lại code, chia khu vực, code chết bị comment | Nên sửa |
| Widget dài hơn ~150 dòng chưa tách | Nên sửa |
| `TextEditingController`, `AnimationController`, `Timer`, `StreamSubscription`… tạo ra mà không dispose / `ref.onDispose` | Chặn |
| Danh sách dài hoặc có phân trang dựng bằng `ListView(children: ...)` / `Column`, không dùng `.builder` hay sliver | Chặn |
| Sort, filter, format, parse trong `build()` của widget | Nên sửa |
| Ảnh mạng hoặc ảnh lớn không có `cacheWidth` / `cacheHeight` | Nên sửa |
| Ô tìm kiếm gọi API theo từng phím, không debounce | Nên sửa |
| Widget watch cả state trong khi chỉ dùng một field, làm cả màn hình dựng lại | Nên sửa |
| Widget test, golden test hoặc integration test (`testWidgets`, `pumpWidget`, `matchesGoldenFile`, `integration_test/`) mà người dùng không yêu cầu | Chặn |
| Test thiếu error case hoặc boundary case, assert yếu | Nên sửa |

Chỉ báo lỗi nằm trong phần diff của nhánh. Lỗi có từ trước thì gom vào một mục
"Có sẵn từ trước", không tính vào kết luận.

## Bước 5 — Test-first

Sau khi đã commit thì không còn thấy được test có đỏ trước khi viết code hay
không. Bước này soát những dấu vết còn lại trong diff, theo skill `test-first`
và `fixbug`. Chỉ áp cho feature có `FEATURE.md` dùng mã quy tắc `R<n>`; feature
viết trước khi có quy ước này thì bỏ qua các dòng về mã quy tắc.

```bash
git diff $BASE...HEAD -- test                                # test thêm, sửa, xoá
git diff $BASE...HEAD -- 'lib/features/*/FEATURE.md'         # quy tắc, giả định đổi
grep -rhoE "group\('R[0-9]+" test/features/<feature>        # mã quy tắc test đang dùng
grep -oE '\*\*[RA][0-9]+\*\*|^\| A[0-9]+' lib/features/<feature>/FEATURE.md
```

| Kiểm tra | Mức |
|---|---|
| Test cũ bị xoá, bị thêm `skip:`, hoặc assertion bị nới (`expect` cụ thể đổi thành `isNotNull`, `hasError` thay cho kiểm loại lỗi…) mà `FEATURE.md` không có dòng Lịch sử thay đổi cho quy tắc đó | Chặn |
| Commit sửa bug (message bắt đầu bằng `Fix`) đổi logic trong `repository`, `controller` hoặc `core/utils` mà không thêm hay sửa test nào. Dev có lý do theo bước 6 của `fixbug` (lỗi ở widget, BE, nền tảng) thì ghi lý do vào báo cáo và hạ xuống Nên sửa | Chặn |
| Tên `group` dùng mã `R<n>` không có trong `FEATURE.md` của feature đó | Chặn |
| Quy tắc `R<n>` thêm mới hoặc sửa trong nhánh mà không có test nào trong `group` mang mã đó. Quy tắc chỉ về giao diện (ngoài phạm vi unit test) thì không tính | Chặn |
| Test kiểm nhánh lỗi chỉ bằng `hasError` / `throwsA(anything)`, sẽ xanh cả khi code chưa viết | Nên sửa |
| `group` mới của test repository / controller không bắt đầu bằng mã `R<n>` | Nên sửa |
| `FEATURE.md` mới thiếu mã `R<n>`, thiếu mục Giả định chờ xác nhận, hoặc bảng API thiếu cột Hợp đồng | Nên sửa |

Với thay đổi chưa commit: chạy `git diff -- test`. Có nội dung nghĩa là `test/`
bị sửa **sau** mốc khoá `git add test/`. Liệt kê từng file trong mục "Chưa
commit" và yêu cầu dev xác nhận thay đổi đó là có chủ ý.

Ngoài ra, liệt kê mọi giả định `A<n>` còn mở trong các `FEATURE.md` mà nhánh
động tới, ở mục "Giả định còn chờ xác nhận" của báo cáo. Mục này chỉ để dev và
người review biết trước khi merge, **không** tính vào kết luận.

## Bước 6 — Báo cáo

Viết bằng tiếng Việt, theo đúng khung sau:

```markdown
## Kết luận: CHƯA ĐẠT — 3 lỗi chặn, 2 nên sửa
(hoặc: ĐẠT — có thể push / tạo PR)

Phạm vi: <n> commit từ <base> (<sha ngắn>) tới HEAD, <m> file
(hoặc: Phạm vi: chỉ thay đổi chưa commit, <m> file)

### Kiểm tra bằng máy
| Bước | Kết quả |
|---|---|
| dart format | ✗ 2 file |
| flutter analyze | ✓ |
| check_rules | ✗ 1 vi phạm |
| flutter test | không chạy được: <lỗi> |

### Lỗi chặn
| # | Vị trí | Lỗi | Cách sửa |
|---|---|---|---|
| 1 | `lib/features/order/presentation/pages/order_page.dart:42` | Chuỗi "Đơn hàng" hardcode | Chuyển vào file l10n |
| 2 | commit `a1b2c3d` | Message `fix bug` không rõ nghĩa | Đổi thành `Fix empty order list when offline and show a retry error` |
| 3 | commit `d4e5f6a` | Có dòng `Co-Authored-By: Claude <noreply@anthropic.com>` | Xoá dòng đó khỏi message |

### Nên sửa
...

### Giả định còn chờ xác nhận
| Feature | Mã | Giả định đang dùng | Hỏi ai |
|---|---|---|---|
| order_history | A1 | Tháng không có đơn hiện trạng thái rỗng | BA |

### Chưa commit
...

### Cách sửa commit message
...
```

Phần "Cách sửa commit message" chỉ là hướng dẫn để **dev tự chạy**:

- Commit mới nhất: `git commit --amend -m "<message đề xuất>"`.
- Commit cũ hơn: `git rebase -i <BASE>`, đổi `pick` thành `reword` ở các commit
  bị lỗi, rồi nhập message đề xuất.
- Nếu commit đã push lên remote: sau khi sửa phải
  `git push --force-with-lease`. Nhắc dev chỉ làm vậy trên nhánh của mình,
  không bao giờ trên `main`.

Kết thúc báo cáo bằng một câu: dev sửa xong thì gọi lại skill này để review lần
nữa.
