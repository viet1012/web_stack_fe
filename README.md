# IT PRO — Website Dashboard

Flutter Web dashboard theo dõi các website nội bộ: trạng thái online/offline, độ trễ, chứng chỉ, ảnh chụp màn hình, favicon. Nhóm theo phòng ban, hỗ trợ Sáng/Tối + 10 chủ đề màu theo lĩnh vực.

- Flutter **3.38** (stable), Dart **^3.10**. Chỉ chạy trên **web** (dùng `dart:html`).
- Trạng thái, ảnh chụp, favicon đều lấy từ **backend** (FE không tự ping site).

---

## Mục lục

1. [Chạy project](#1-chạy-project)
2. [Cấu hình backend](#2-cấu-hình-backend)
3. [API backend cần có](#3-api-backend-cần-có)
4. [Cấu trúc thư mục](#4-cấu-trúc-thư-mục)
5. [Tính năng giao diện](#5-tính-năng-giao-diện)
6. [Theme Sáng/Tối, chủ đề màu & rèm cửa](#theme)
7. [Màu, font, icon](#7-màu-font-icon)
8. [Dữ liệu lưu ở trình duyệt](#8-dữ-liệu-lưu-ở-trình-duyệt)
9. [Hiệu năng — những điều KHÔNG nên làm](#9-hiệu-năng--những-điều-không-nên-làm)
10. [Lưu ý & việc còn tồn đọng](#10-lưu-ý--việc-còn-tồn-đọng)
11. [Trang trí ngày lễ](#holiday)

---

## 1. Chạy project

```bash
cd D:\Viet\web_stack_fe
flutter pub get
```

### Chọn API khi chạy

| Muốn dùng | Lệnh | BE |
|---|---|---|
| **API local** (BE chạy ở máy mình) | `flutter run -d chrome --web-port=5000` | `http://localhost:9999` |
| **API public** (BE trên server) | `flutter run -d chrome --web-port=5000 --dart-define=API_BASE=http://192.168.122.16:9095` | `http://192.168.122.16:9095` |

- **VS Code:** F5 → chọn *FE · BE local (localhost:9999)* hoặc *FE · BE server (192.168.122.16:9095)* ([`.vscode/launch.json`](.vscode/launch.json)).
- **Luôn giữ `--web-port=5000`**: đổi cổng = đổi origin → mất localStorage (đăng nhập, sao, cache ảnh…).
- API local cần bật **dev_manager_be** ở máy mình trước.
- Kiểm tra đang gọi BE nào: Console trình duyệt → dòng `[API] http://…`.

### Hiệu năng & deploy

```bash
# Debug chậm hơn bản thật 5–10 lần → đánh giá độ mượt bằng release
flutter run -d chrome --web-port=5000 --release

# Build deploy (output: build/web). Mở từ địa chỉ server → tự dùng BE server.
flutter build web --release
# Ép BE khác khi build:
flutter build web --release --dart-define=API_BASE=http://<host>:<port>
```

> **Sau khi thêm package, asset, font hoặc đổi layout lớn: dừng hẳn (`q`) rồi chạy lại.**
> Hot reload/hot restart có thể không nạp thay đổi → thấy lỗi "cũ" dù code đã sửa.
> Cách kiểm tra đang chạy đúng bản mới: tab trình duyệt có tiêu đề **IT PRO** + logo, header có nút **Giao diện** (icon bảng màu).

---

## 2. Cấu hình backend

Địa chỉ BE được **chọn tự động** bởi `resolveApiBase()` trong [`lib/services/website_service.dart`](lib/services/website_service.dart) — **không cần sửa code** khi đổi dev ↔ server. Thứ tự ưu tiên:

| # | Điều kiện | BE dùng |
|---|---|---|
| 1 | Có `--dart-define=API_BASE=…` | Địa chỉ đó |
| 2 | Trang mở ở `localhost` / `127.0.0.1` | `kLocalApi` = `http://localhost:9999` |
| 3 | Còn lại (mở từ server / máy khác) | `kServerApi` = `http://192.168.122.16:9095` |

Đổi cổng BE local / địa chỉ server → sửa hằng `kLocalApi` / `kServerApi`.
Mọi API (danh sách site, status, screenshot, favicon, đăng nhập, submissions) dùng chung địa chỉ này.

**CORS:** backend phải trả header CORS cho origin của FE, cho **cả** `/api/websites/{id}/favicon` (favicon được tải bằng canvas, không dùng thẻ `<img>`; thiếu CORS → hiện icon glyph thay vì favicon).

---

## 3. API backend cần có

| Method | Path | Dùng cho | Ghi chú |
|---|---|---|---|
| GET | `/api/websites` | Danh sách site | Xem field bên dưới |
| GET | `/api/websites/status` | Trạng thái **tất cả** site (1 request) | Map theo `id` |
| GET | `/api/websites/{id}/favicon` | Favicon thật | `200` = ảnh, `204` = không có → hiện glyph |
| GET | `/api/screenshot?url=…&t=…` | Ảnh chụp site (preview) | `t` = cache-bust |
| GET | `/api/screenshot/meta?url=…` | Trạng thái ảnh chụp | `{ state: ok\|loading\|blank\|offline, capturedAt, hasImage }` |
| POST | `/api/screenshot/refresh[?url=…]` | Chụp lại (không `url` = tất cả) | Gọi khi bấm Refresh |

### Field của site (`GET /api/websites`)

| Field | Kiểu | Bắt buộc | Ý nghĩa |
|---|---|---|---|
| `id` | int | ✔ | |
| `name` | string | ✔ | |
| `url` | string | ✔ | |
| `departmentName` | string | | `KVH`, `PRO`, `HR`, `IT`, `MA`, `PC`, `TE`, `WH` (quyết định màu & thứ tự) |
| `type` | string | | Không hiển thị; chỉ dùng chọn hình placeholder preview |
| `status` | bool | | |
| `icon` | string | | Tên icon Lucide, vd `bar-chart`, `factory` (xem [mục 7](#icon)) |
| `iconUrl` | string | | URL favicon tuỳ chỉnh — BE ưu tiên dùng khi trả `/favicon` |
| `certWarning` | bool | | Chứng chỉ tự ký |

### Response `GET /api/websites/status`

Chấp nhận **một trong hai** dạng:

```jsonc
// Dạng mảng
[ { "id": 1, "online": true, "authRequired": false, "latencyMs": 28, "certWarning": false } ]

// Dạng map theo id
{ "1": { "online": true, "authRequired": false, "latencyMs": 28, "certWarning": false } }
```

- `online` thiếu/null → **Not checked** (xám), không tính là offline. Có thể dùng `status` thay `online`.
- Request lỗi → mọi site về **Not checked**.
- Lần gọi đầu, response thô được log ra console trình duyệt: `[status] raw response: …` (để đối chiếu format).

Logic: [`status_store.dart`](lib/services/status_store.dart) (`refreshAll`) → [`website_service.dart`](lib/services/website_service.dart) (`fetchStatus`).

---

## 4. Cấu trúc thư mục

```
lib/
├── main.dart                     # Khởi tạo: preload font, load theme, MaterialApp + ThemeCurtain
├── models/
│   ├── website.dart              # Website (id, name, url, departmentName, type, icon, iconUrl, certWarning, isPrivate, owner)
│   └── submission.dart           # Site người dùng thêm: visibility, trạng thái duyệt
├── services/
│   ├── website_service.dart      # Dio + mọi endpoint (baseUrl ở đây)
│   ├── status_store.dart         # Trạng thái từng site (ValueNotifier theo URL), lastSeen
│   ├── screenshot_store.dart     # Meta/ảnh chụp
│   ├── visit_store.dart          # Đếm lượt mở site
│   ├── auth_store.dart           # Đăng nhập (token backlog-be)
│   └── submission_store.dart     # Thêm / duyệt website (/api/submissions)
├── theme/
│   └── dash_theme.dart           # Token màu Light/Dark, DashPalette (chủ đề màu), StatusTone, màu phòng ban, font, Motion, ThemeController
├── calendar/
│   └── work_calendar.dart        # Lịch làm việc / ngày nghỉ công ty theo năm (nhập từ thông báo)
├── holiday/                      # Trang trí ngày lễ (xem mục 11)
│   ├── vn_lunar_calendar.dart    # Đổi dương → âm lịch VN (offline, múi giờ +7)
│   ├── vn_holiday.dart           # Danh sách ngày lễ, mốc thời gian, theme trang trí, HolidayController
│   ├── holiday_clock.dart        # Nhịp chung ~30 khung/giây, tự tắt khi không cần
│   ├── holiday_quality.dart      # Tự giảm hiệu ứng khi máy chậm
│   ├── holiday_art.dart          # Hoa, cành, núi Phú Sĩ, sóng; vẽ sẵn thành ảnh + gộp sprite
│   ├── holiday_kit.dart          # Khung cho 1 bộ hình riêng (mỗi theme 1 file)
│   ├── kit_mua_lan.dart, kit_pho_hoi.dart, kit_lang_que.dart   # Theme Múa lân, Phố hội, Làng quê
│   ├── kit_tri_an.dart, kit_di_san.dart   # Theme Tri ân (27/7), Di sản (24/11)
│   ├── kit_tools.dart            # Công cụ vẽ + hoa sen dùng chung cho kit
│   ├── holiday_decor.dart        # Chip header, quầng màu, hạt rơi, dây trang trí
│   └── holiday_props.dart        # Vật đặc trưng vẽ bằng Canvas (cây thông, ông già Noel, chậu mai…)
├── screens/
│   └── dashboard.dart            # Trang chính: header, toolbar, frequently visited, banner, lưới nhóm
└── widgets/
    ├── sidebar.dart              # Sidebar (mở rộng / thu gọn / màn hẹp), logo, System health
    ├── website_card.dart         # Card site
    ├── site_icons.dart           # SiteIcon (favicon → glyph), map tên icon Lucide
    ├── dash_ui.dart              # Helper dùng chung: chip, chip trạng thái, Cert warning, copy/open
    ├── theme_curtain.dart        # Hiệu ứng rèm cửa khi đổi theme
    ├── work_calendar_panel.dart  # Lịch làm việc: icon tờ lịch, popover tháng, dialog cả năm
    ├── theme_picker.dart         # Popover "Giao diện": Sáng/Tối + trang trí ngày lễ + lưới chủ đề màu
    ├── site_thumbnail.dart       # Ảnh preview + placeholder
    ├── preview_dialog.dart       # Dialog xem live (iframe)
    ├── iframe_view.dart
    ├── form_ui.dart              # Dialog/side panel, DashButton, DashTextField, chip trạng thái duyệt
    ├── login_dialog.dart         # Đăng nhập + ensureLoggedIn()
    ├── upload_dialog.dart        # Form Thêm website / Sửa & gửi lại
    ├── my_sites_panel.dart       # Panel "Website của tôi"
    ├── review_panel.dart         # Panel "Duyệt website" (admin)
    └── account_button.dart       # Avatar + menu tài khoản
assets/logo.png                   # Logo sidebar (128px, resize từ web/favicon.png)
web/icons/favicon-64.png          # Icon tab trình duyệt
```

File cũ không còn được import ở đâu (có thể xoá): `screens/port_screen.dart`, `widgets/animated_logo.dart`, `widgets/rocket_loading_screen.dart`, `widgets/glass_card.dart`, `theme/app_theme.dart`. `widgets/team_art.dart` chỉ còn dùng class `DeptHealth`.

---

## 5. Tính năng giao diện

### Header
- Tiêu đề + dòng tóm tắt: `● 16/16 online · median 20 ms · updated 14:25:27`
  (chấm xanh nếu không có site offline, đỏ nếu có).
- Màn rộng: **search + bộ lọc All/Online/Offline nằm cùng hàng tiêu đề** (tiết kiệm chiều cao). Màn hẹp: xuống hàng riêng.
- Nút **ẩn/hiện preview** (icon ảnh): bật/tắt ảnh preview của **tất cả** card cùng lúc, nhớ lựa chọn (`itpro.showPreview`).
- Nút **Lịch làm việc** (icon tờ lịch ghi ngày hôm nay): popover đếm ngược đến kỳ nghỉ kế tiếp + lịch tháng (kèm âm lịch), chọn ca Hành chính & Ca A / Ca B. Hôm nay = ô nền đậm có vòng sáng, ngày đã qua xám đi. **Xem cả năm** → dialog 12 tháng (kèm âm lịch) + thanh tiến độ năm và số ngày nghỉ còn lại. Có thông báo lịch năm mới → thêm 1 `WorkYear` vào `WorkCalendar.years` trong [`work_calendar.dart`](lib/calendar/work_calendar.dart).
- Nút **Giao diện** (icon bảng màu, chấm nhỏ = màu chủ đề đang dùng): mở popover chọn **Sáng/Tối** + **trang trí ngày lễ** ([mục 11](#holiday)) + **chủ đề màu** ([mục 6](#theme)).
- Nút **Refresh** (chụp lại ảnh + gọi lại status, khoá 10s).
- Phím tắt: `/` focus ô search, `Esc` xoá search.
- Tự refresh mỗi 60s; tạm dừng khi tab trình duyệt bị ẩn.

### Favorites
- Khung cùng kiểu khung phòng ban, tiêu đề **★ Favorites** (sao vàng) + số site.
- **Chỉ gồm site gắn sao ★** — bấm ☆ trên bất kỳ card nào để thêm, bấm ★ để gỡ. Luôn hiện (kể cả offline), không giới hạn, **không hết hạn** (lưu `itpro.starred`). Chưa gắn sao site nào → ẩn khung.
- Dữ liệu theo **từng trình duyệt** (localStorage), không đồng bộ giữa máy/người dùng.
- Mỗi ô **chính là `WebsiteCard`** (giống hệt card trong lưới). Không đủ chỗ → cuộn ngang.
- **Kéo thả để đổi thứ tự** (`_FavSlot`: `Draggable` + `DragTarget`): nhấn giữ card → kéo → thả lên ô khác. Kéo sang trái = chèn trước, sang phải = chèn sau. Thứ tự lưu ở `itpro.favOrder`.

### Thêm website · Đăng nhập · Duyệt
- **Đăng nhập** = mã NV + mật khẩu (bảng `HSE_Patrol_Account`). FE gọi `POST /api/auth/login` của dev_manager_be; BE kiểm mật khẩu, tạo session trong `F2_ProductionControl_Session` (DB `F2Database`, BE kết nối KVH → truy vấn chéo DB, đổi bằng `app.auth-db`) → trả token + user. Vai trò lấy từ quyền app `ITPRO`: **admin = IT** (K Common / PE IT), còn lại = người dùng.
- **Địa chỉ BE tự chọn** (`resolveApiBase()` trong [`website_service.dart`](lib/services/website_service.dart)) — không cần sửa code khi đổi dev ↔ server:

  | Mở dashboard ở | BE dùng |
  |---|---|
  | `localhost` / `127.0.0.1` (flutter run) | `http://localhost:9999` (BE máy dev) |
  | địa chỉ khác (server 192.168.122.16, …) | `http://192.168.122.16:9095` |
  | có `--dart-define=API_BASE=…` | địa chỉ đó (vd. chạy FE ở máy dev nhưng dùng BE server) |

  VS Code: chọn cấu hình chạy *FE · BE local* hoặc *FE · BE server* trong [`.vscode/launch.json`](.vscode/launch.json).
- **Nút `+ Thêm website`** (nút đặc duy nhất ở header; màn < 900px nằm ở thanh trên cạnh logo). Chưa đăng nhập → mở dialog đăng nhập trước.
- **Form** ([`upload_dialog.dart`](lib/widgets/upload_dialog.dart)): URL (tự thêm `http://`, bỏ `/` cuối, báo trùng) → Tên (tự gợi ý từ title trang) + Phòng ban → **Ảnh xem trước** (tuỳ chọn, PNG/JPG/WebP, không giới hạn dung lượng — tự thu nhỏ còn 1280px rồi gửi lên BE; **bỏ trống → tự chụp màn hình**) → **Ai có thể xem?**

  | | Ai xem | Người thường thêm | IT thêm |
  |---|---|---|---|
  | **Public** | Mọi người, không cần đăng nhập | **Chờ IT duyệt** | Hiện ngay |
  | **Private** | Chỉ người thêm + IT (phải đăng nhập) | Hiện ngay, có 🔒 | Hiện ngay |

  Người thường sửa site Public / đổi sang Public → quay về chờ duyệt. Lỗi từ BE (trùng URL, hết phiên…) hiện ngay trong form.
- **Avatar** (góc phải): menu *Website của tôi* · *Duyệt website* (IT) · *Đăng xuất*. Chấm vàng = có site chờ duyệt (IT), chấm đỏ = site của bạn bị từ chối.
- **Website của tôi** ([`my_sites_panel.dart`](lib/widgets/my_sites_panel.dart)): lọc Tất cả / Chờ duyệt / Đang hiển thị / Bị từ chối; bị từ chối hiện lý do + *Sửa & gửi lại*; rút lại / gỡ = xoá mềm, có *Hoàn tác* (`POST /restore`).
- **Duyệt website** (IT, [`review_panel.dart`](lib/widgets/review_panel.dart)): hàng chờ (gửi sớm nhất trước); *Phê duyệt* / *Từ chối* (bắt buộc lý do); tab *Đã xử lý*; *Hoàn tác* = đưa về hàng chờ (`POST /reopen`).
- **API** (dev_manager_be, cần `Authorization: Bearer <token>`; quyền kiểm ở BE):

  | Method | Path | Dùng cho |
  |---|---|---|
  | GET | `/api/auth/me` | User + `role: admin\|user` |
  | GET | `/api/websites` · `/status` | Token tuỳ chọn: BE tự lọc site Private theo người xem |
  | GET | `/api/submissions/mine` | Site của tôi |
  | POST · PUT · DELETE | `/api/submissions` · `/{id}` | Thêm `{name,url,department,visibility,note,previewImage?,previewUrl?}` · sửa · xoá mềm |
  | POST | `/api/submissions/{id}/restore` | Hoàn tác xoá |
  | GET | `/api/submissions?status=pending\|reviewed` | Hàng chờ / đã xử lý (IT) |
  | POST | `/api/submissions/{id}/approve` · `/reject {reason}` · `/reopen` | Duyệt / từ chối / hoàn tác (IT) |

### Lưới card (nhóm theo phòng ban)
- Mỗi phòng ban là **một khung** bo 16px. Viền khung và chữ **Website Dashboard** ám nhẹ theo theme đang hiện (`ThemeTint`): trang trí ngày lễ trước, rồi tới chủ đề màu; Graphite ngày thường → viền đen (Light) / trắng (Dark). Mục đang chọn ở sidebar và tab All / Online / Offline cũng lấy màu trang trí (`HolidayColors`).
- Tiêu đề khung: `KVH  ● 3/3` — chấm xanh nếu tất cả online, đỏ nếu có site offline (chi tiết ở tooltip).
- **Xếp gọn (first-fit):** nhóm nhỏ (1–2 site) tự lấp chỗ trống cạnh nhóm khác → hầu hết không phải cuộn. Cột card luôn thẳng hàng.
- **Không lệch:** khung cùng hàng cao bằng nhau; card cùng hàng cao bằng nhau; khung ảnh preview luôn bám đáy card (tên/host dài 2 dòng không đẩy lệch ảnh).
- Thứ tự: KVH → PRO → HR → IT → MA → PC → TE → WH; trong nhóm: **offline lên đầu**, rồi theo tên.
- Banner đỏ phía trên lưới liệt kê site offline của phòng ban đang chọn.

### Card site (tối giản: tên · địa chỉ · preview)
- **Hàng trên:** icon (44px, favicon hoặc glyph Lucide) · **tên** · **chấm trạng thái** · host (mono, bỏ `http(s)://`) · 3 nút icon: **☆/★ gắn sao** (ghim lên Frequently visited), mở tab mới, Copy URL (đổi ✓ 1.4s).
- **Bên dưới: ảnh preview 16:9 luôn hiện**, nằm trong khung "cửa sổ trình duyệt" (`ScreenFrame`: viền, bo 8, thanh 3 chấm) trên mọi card (ảnh chụp từ BE; site offline → ảnh xám). Bấm ảnh = mở site (tab mới + ghi lượt).
  Chưa có ảnh chụp → hình placeholder + nút *Open live* (dialog xem live).
- Trạng thái chỉ là **1 dấu chấm**, chi tiết ở tooltip:
  xanh `Online · 5 ms` (< 100ms) · cam `Slow · 342 ms` / `Login required` / `Checking…` · đỏ `Offline` (viền card đỏ) · xám `Not checked`.
- Chứng chỉ tự ký: icon khiên cam cạnh chấm, tooltip *"Chứng chỉ tự ký – trình duyệt sẽ cảnh báo khi mở"* (vẫn tính là online).
- Không hiển thị phòng ban / `type` trên card (`type` chỉ dùng chọn hình placeholder).

### Sidebar
- Logo IT PRO, **All sites**, danh sách **DEPARTMENTS** (ô viết tắt màu phòng ban, số site, viên đỏ `↓n` nếu có offline), **System health x/y** + thanh tiến độ.
- Mục đang chọn: nền đặc **màu nhấn của chủ đề** (`brand`, Graphite = vàng) + chữ `onBrand` + bóng nhẹ.
- **Thu gọn/mở rộng** (nút `«` / `»`): 232px ↔ 64px, có animation, nhớ trạng thái. Khi thu gọn: chỉ còn ô viết tắt + tooltip.
- Màn < 900px: sidebar chuyển thành thanh ngang phía trên (logo + health + chip phòng ban).

---

<a id="theme"></a>

## 6. Theme Sáng/Tối, chủ đề màu & rèm cửa

### Chọn giao diện

Nút **Giao diện** ở header → popover ([`theme_picker.dart`](lib/widgets/theme_picker.dart)):

- **Sáng | Tối** — mặc định theo hệ điều hành; bấm → nhớ lựa chọn (`dash.themeMode`), đổi có hiệu ứng rèm.
- **Trang trí** — theme của ngày lễ đang diễn ra (xem [mục 11](#holiday)).
- **Chủ đề màu** — lưới 2 cột, mỗi ô có "cửa sổ thu nhỏ" vẽ bằng màu chủ đề. Bấm = đổi ngay (popover vẫn mở để thử tiếp), nhớ lựa chọn (`dash.palette`).

| Chủ đề | Lĩnh vực | Màu nhấn | | Chủ đề | Lĩnh vực | Màu nhấn |
|---|---|---|---|---|---|---|
| Graphite | Mặc định | `#FFC93C` | | Steel | Xưởng | `#0284C7` |
| Indigo | IT | `#4F46E5` | | Navy | KVH | `#1D4ED8` |
| Teal | MA | `#0D9488` | | Plum | HR | `#7C3AED` |
| Forest | PC | `#059669` | | Rose | TE | `#BE185D` |
| Copper | Product | `#C2410C` | | Bronze | Văn phòng | `#A16207` |

Nguyên tắc "sạch & tinh tế":

- Nền / viền / chữ chỉ **ám rất nhẹ** sắc độ chủ đề (HSL độ bão hoà thấp).
- Màu nhấn chỉ ở vài điểm: mục sidebar đang chọn, viền tour, vùng bôi chữ, chấm trên nút Giao diện.
- Nút chính (`ink`, vd. *Thêm website*) = **tông rất đậm** của màu nhấn (Sáng) / **tông rất nhạt** (Tối) thay cho đen/trắng thuần.
- Màu trạng thái (`StatusTone`) và màu phòng ban **không đổi** theo chủ đề.

Code ([`dash_theme.dart`](lib/theme/dash_theme.dart)):

- `DashPalette` (id, name, scope, light, dark). Graphite = bảng `DashColors.light/dark` viết tay; các chủ đề khác sinh bằng `DashColors.tinted(hue, brand, tint)`.
- **Thêm chủ đề:** thêm 1 dòng `DashPalette.tinted(...)` vào `DashPalette.all` (`hue` = sắc độ nền, `tint` = độ ám, `brand` = màu nhấn).
- `ThemeController.mode` + `ThemeController.palette`; `main.dart` dựng & cache `ThemeData` theo (chủ đề, sáng/tối).
- Đổi chủ đề **không dùng rèm**: bật `Motion.instant` trong đúng frame đổi màu để tránh hàng trăm animation chạy cùng lúc.

### Token màu
Mọi màu lấy từ theme, **không ghi cứng mã màu trong widget**:

| Nhóm | Truy cập | Gồm |
|---|---|---|
| `DashColors` | `context.dash` | `bg`, `surface`, `surface2`, `border`, `text`, `muted`, `textSoft`, `faint`, `hostText`, `ink`/`onInk` (nút chính), `navActive`, `brand`/`onBrand` (màu nhấn chủ đề) |
| `StatusTone` | `context.tone` | `okFg/okBg`, `slowFg/slowBg`, `offFg/offBg/offBorder`, `bannerBg/bannerText`, `idleFg/idleBg`, `dotOk/dotBad` |
| Màu phòng ban | `context.dept('KVH')` | `fg`, `bg` — Dark tự sáng chữ ~40%, nền = màu gốc 20% alpha |

Bảng Dark (Graphite): trung tính (nền `#0D1015`, card `#161A21`, viền `#2A303A`, chữ `#E8EAEE`), chip trạng thái dùng nền = màu chữ ~12% alpha.

Thêm màu mới → thêm field vào `DashColors`/`StatusTone` (cả `light`, `dark`, `DashColors.tinted`, `copyWith`, `lerp`).

### Hiệu ứng rèm cửa — [`theme_curtain.dart`](lib/widgets/theme_curtain.dart)

Đặt trong `MaterialApp.builder`; nút Sáng/Tối trong popover gọi `ThemeCurtain.of(context)?.toggle()`. Màu nền rèm lấy theo chủ đề đang dùng.

| Nhịp | Thời gian | Diễn biến |
|---|---|---|
| 1. Khép rèm | 280ms | 2 tấm rèm **màu nền theme hiện tại** trượt từ 2 bên vào giữa — bắt đầu ngay khi bấm |
| 2. Đổi màu | 220ms | Rèm kín → đổi theme **ngầm phía sau**; màu rèm chuyển **dần** nền cũ → nền mới |
| 3. Mở rèm | 340ms | Rèm trượt ra, lộ theme mới |

Thiết kế có chủ đích:
- **Không chụp màn hình** (`toImage`) — trên Flutter web CanvasKit việc chụp gây nháy 1 frame + trễ lúc bấm.
- **Không có bước nhảy độ sáng**: rèm khép cùng màu nền cũ, đổi màu từ từ khi kín, mở ra cùng màu nền mới → không chớp sáng/tối.
- Frame rebuild nặng (đổi toàn bộ màu) **nằm sau rèm kín** → người dùng không thấy giật.
- `Motion.instant = true` trong đúng frame đổi theme: các `AnimatedContainer`… đổi màu ngay thay vì tự animate ngầm 200ms phía sau rèm.
- Chặn click khi đang đổi; người dùng bật **giảm chuyển động** → đổi ngay, không rèm.
- `themeAnimationDuration: Duration.zero` — **không** để `MaterialApp` tự lerp `ThemeData` (gây rebuild toàn trang mỗi frame).

Chỉnh tốc độ: hằng `_close`, `_morph`, `_open` trong `ThemeCurtainState`.

---

## 7. Màu, font, icon

### Màu phòng ban

> **Hiện KHÔNG dùng trên UI** (khung, card, icon, sidebar đều trung tính đen/trắng/xám).
> Bảng dưới chỉ còn quyết định **thứ tự** phòng ban (`deptRank`); giữ lại để bật lại khi cần.

(Light: fg / bg)

| | fg | bg | | fg | bg |
|---|---|---|---|---|---|
| KVH | `#1D4ED8` | `#E8EEFD` | MA | `#0F766E` | `#E2F4F1` |
| PRO | `#C2410C` | `#FDEEE4` | PC | `#15803D` | `#E4F4E9` |
| HR | `#7C3AED` | `#F1EAFE` | TE | `#BE185D` | `#FCE7F1` |
| IT | `#4338CA` | `#E8E8FB` | WH | `#475569` | `#EDF0F4` |

Phòng ban khác → dùng màu WH. Alias: `PRODUCTION` → PRO, `WAREHOUSE` → WH.
Vàng `#FFC93C` (`Brand.yellow`): màu nhấn của chủ đề Graphite, sao ★ Favorites, badge admin. Mục đang chọn dùng `c.brand` (đổi theo chủ đề).

### Font (`google_fonts`, preload lúc khởi động)
- **Inter** — nội dung · **Space Grotesk** — tiêu đề/số liệu (`displayText()`) · **JetBrains Mono** — URL/host (`monoText()`).
- Font tải từ Google lúc chạy → máy không có internet sẽ dùng font hệ thống.

<a id="icon"></a>
### Icon — Lucide (`lucide_icons_flutter`)
Toàn bộ icon dùng **Lucide** (nét mảnh, đồng bộ). Không dùng `Icons.*` của Material trong dashboard.

Icon site — field `icon` trong config, hoặc tự đoán theo tên site, không khớp → `globe`:

| Site | `icon` | | Site | `icon` |
|---|---|---|---|---|
| Cost Monitoring | `bar-chart` | | HR | `users` |
| Fixed Asset | `package` | | MA Monitoring | `monitor` |
| HeatGuide | `flame` | | Packing PO | `clipboard-list` |
| HeatPress | `layers-2` / `press` | | TE | `wrench` |
| Molybden | `layers` | | KVH PJ | `folder` |
| Utility | `zap` | | S-Patrol | `shield-check` |
| Follow Sale Press | `trending-up` | | Warehouse | `warehouse` |
| Production Control | `factory` | | *(khác)* | `globe` |

Thêm icon: sửa `kSiteIcons` (và `_byName` nếu muốn tự đoán) trong [`site_icons.dart`](lib/widgets/site_icons.dart).

**Favicon:** `SiteIcon` hiện glyph ngay, tải favicon nền; `200` → thay bằng ảnh, `204`/lỗi → giữ glyph (ghi nhớ trong phiên, không gọi lại).

---

## 8. Dữ liệu lưu ở trình duyệt

| Key (localStorage) | Nội dung |
|---|---|
| `itpro.visits` | `{ siteId: [timestamp ms…] }`, giữ 30 ngày — đếm lượt mở (hiện không hiển thị) |
| `itpro.sidebarCollapsed` | `'1'` / `'0'` |
| `itpro.showPreview` | `'1'` / `'0'` — hiện/ẩn preview mọi card (mặc định hiện) |
| `itpro.favOrder` | `[siteId, …]` — thứ tự kéo thả của Favorites |
| `itpro.starred` | `[siteId, …]` — site gắn sao (hiện ở Favorites, không hết hạn) |
| `itpro.auth` | Token đăng nhập + tên / vai trò hiển thị (**không** lưu mật khẩu). Vai trò được xác nhận lại qua `/api/auth/me` mỗi lần mở trang |
| `flutter.dash.themeMode` | `light` / `dark` (không có = theo hệ điều hành) |
| `flutter.dash.palette` | id chủ đề màu: `graphite`, `it`, `ma`, `pc`, `product`, `factory`, `kvh`, `hr`, `te`, `classic` (không có = Graphite) |
| `flutter.dash.lastSeen.v2` | Lần cuối mỗi site online |
| `flutter.workcal.shift` | Ca đang chọn khi xem lịch làm việc: `dayA` (Hành chính & Ca A) / `b` (Ca B) |
| `flutter.holiday_effects_off` | `true` = người dùng đã tắt trang trí ngày lễ (bấm chip ngày lễ ở header) |
| `flutter.holiday_backdrop_off` | `true` = đã tắt riêng hình nền trang trí (dây, hạt rơi, sidebar vẫn còn) |
| `flutter.holiday_theme.<ngày lễ>` | Theme trang trí đã chọn cho dịp đó, vd. `flutter.holiday_theme.newYear` = `fireworks` |
| `flutter.holiday_motion` | Mức đã tự giảm + ngày, vd. `lite@2027-01-30` (hết ngày thì thử lại mức đầy đủ) |
| `flutter.holiday_motion_always` | `true` = người dùng chọn *Vẫn chạy đầy đủ*, không tự giảm |

(Key có tiền tố `flutter.` do `shared_preferences` thêm vào.)

---

## 9. Hiệu năng — những điều KHÔNG nên làm

Rút ra khi tối ưu lag đổi phòng ban / đổi theme:

| Đừng | Vì sao | Thay bằng |
|---|---|---|
| `IntrinsicHeight` + widget đổi cỡ động (`AnimatedSize`) hoặc `LayoutBuilder` bên trong | **Overflow** (ước lượng ≠ cỡ thật) / lỗi intrinsic | Hiện chỉ dùng `IntrinsicHeight` để các khung & card cùng hàng cao bằng nhau — card **không** được chứa `AnimatedSize`/`LayoutBuilder` |
| `RenderRepaintBoundary.toImage()` để làm hiệu ứng | Trên web gây nháy 1 frame + trễ | Vẽ hình đơn giản (`CustomPainter`) |
| Animate `ThemeData` (`themeAnimationDuration`) | Rebuild + layout toàn trang mỗi frame | Đổi tức thì, che bằng rèm |
| `WebHtmlElementStrategy.fallback` cho icon nhỏ | Mỗi icon thành 1 platform view `<img>` → rất nặng | `.never` (+ CORS ở BE) |
| `BoxShadow` trong suốt luôn bật | Vẫn tốn 1 lượt blur | Chỉ thêm shadow khi hover |
| Gọi `GoogleFonts.*()` trong mỗi `build` | Tra font + đăng ký load hàng trăm lần | `displayText()` / `monoText()` (đã cache) |
| `height` cố định cho widget có nội dung thay đổi (skeleton) | Overflow khi đổi cỡ icon/font | `mainAxisSize: MainAxisSize.min` |
| `setState` / `InkWell.onHover` để đổi nền khi hover | Mỗi lần chuột vào/ra rebuild cả mục (~17ms ở debug) | `HoverSurface` ([`dash_ui.dart`](lib/widgets/dash_ui.dart)) cho card, nút, ô Frequently visited; `_HoverTile` cho sidebar — `ValueNotifier` + `CustomPainter(repaint:)` → hover chỉ repaint |

Card bọc `RepaintBoundary` → hover 1 card không repaint cả lưới.

---

## 10. Lưu ý & việc còn tồn đọng

- [ ] **Gỡ khối debug** trong [`main.dart`](lib/main.dart): `FlutterError.onError = … forceReport: true` (in đầy đủ mọi lỗi, chỉ chạy ở debug).
- **Màn hình chờ** khi mở / tải lại trang nằm trong [`web/index.html`](web/index.html) (logo IT PRO, nền theo Sáng/Tối đã lưu), tự ẩn khi Flutter vẽ xong khung đầu; quá 20 giây → hiện nút *Tải lại*. Đổi màu nền trong `DashColors` → sửa cả ở đó.
- Rời tab lâu, quay lại thấy trang tải lại: trình duyệt đã dọn tab để tiết kiệm RAM (Memory Saver / Sleeping tabs), không phải lỗi app. Kiểm tra: Console → `document.wasDiscarded`.
- [ ] Dialog Preview chưa rà kỹ ở Dark.
- [ ] Xoá các widget cũ không dùng (xem [mục 4](#4-cấu-trúc-thư-mục)).
- Nếu bản **release** vẫn lag: Chrome DevTools → **Performance** → ghi lại thao tác → xem frame dài.

---

<a id="holiday"></a>

## 11. Trang trí ngày lễ

Dashboard **tự đổi giao diện** theo ngày lễ Việt Nam (+ Noel) — không cần BE, không cần asset (mọi hình vẽ bằng `CustomPainter`). Ngày thường: không vẽ gì, không chiếm chỗ.

### Mốc thời gian (gồm cả 2 đầu)

| Ngày lễ | Hiển thị | Lịch | Hạt rơi | Dây trang trí | Vật đặc trưng |
|---|---|---|---|---|---|
| Tết Nguyên Đán | 23 tháng Chạp → mùng 10 tháng Giêng | Âm | Cánh + bông mai, đào | Cành mai đào kết hoa + lồng đèn đỏ | Chậu mai treo lì xì, bánh chưng, bình đào (nền: cành mai, cành đào ở 2 góc dưới) |
| Giỗ Tổ Hùng Vương | 9/3 → 10/3 | Âm | Sao vàng + giấy đỏ | Cờ đuôi nheo | Cột cờ, chậu sen |
| Trung thu | 10/8 → 15/8 | Âm | Lồng đèn bay lên | Lồng đèn cam | Bánh trung thu, ấm trà, đèn ông sao + trăng rằm |
| Quốc tế Phụ nữ | 7/3 → 8/3 | Dương | Cánh hoa hồng | — | Bình hoa hồng, hộp quà |
| 30/4 – 1/5 | 28/4 → 1/5 | Dương | Sao vàng + giấy đỏ | Cờ đuôi nheo | Cột cờ, chậu sen |
| Thương binh Liệt sĩ (27/7) | 26/7 → 27/7 | Dương | Cánh sen, đốm sáng (thưa) | Đèn hoa sen, nụ sen | Đèn hoa đăng, nến (nền: đài tưởng niệm, hàng tùng, sông thả đèn, đầm sen) |
| Quốc khánh | 31/8 → 2/9 | Dương | Sao vàng + giấy đỏ | Cờ đuôi nheo | Cột cờ, chậu sen |
| Phụ nữ Việt Nam | 19/10 → 20/10 | Dương | Cánh hoa hồng | — | Bình hoa hồng, hộp quà |
| Ngày Văn hóa (24/11) | 23/11 → 24/11 | Dương | Cánh sen, mặt trời Đông Sơn, vụn vàng | Nón lá, quạt giấy, nút thắt | Trống đồng có chim Lạc xoay, đàn nguyệt (nền: Khuê Văn Các, bia tiến sĩ, thuyền Đông Sơn, dải hoa văn) |
| Noel | 1/12 → 27/12 | Dương | Tuyết | Bóng đèn nhấp nháy | Cây thông, hộp quà, ông già Noel vẫy tay |
| Tết dương lịch — **Bình minh** (mặc định) | 28/12 → 3/1 | Dương | Cánh anh đào, vụn vàng | Dây thừng shimenawa, giấy shide, hoa mơ, đèn chochin | Kadomatsu + thẻ gỗ ghi năm, daruma lắc lư (nền: núi Phú Sĩ, mặt trời đỏ, sóng seigaiha, cành mơ) |
| Tết dương lịch — **Pháo hoa** | 28/12 → 3/1 | Dương | Giấy kim tuyến | Bóng đèn nhấp nháy | Chùm bóng bay, số năm mạ vàng + pháo hoa |
| Tết (cả hai) — **Múa lân** | 2 dịp Tết | | Xác pháo, đồng tiền, cánh đào | Lồng đèn, dây pháo, đồng tiền | Đầu lân lắc lư, trống (nền: lân nhảy mai hoa thung, đình làng, dây pháo, cành đào) |
| Tết (cả hai) — **Phố hội** | 2 dịp Tết | | Hoa giấy, đốm sáng | Lồng đèn nhiều màu, hoa giấy | Giàn lồng đèn, cô gái áo dài (nền: phố cổ, Chùa Cầu, sông hoa đăng, thuyền) |
| Tết (cả hai) — **Làng quê** | 2 dịp Tết | | Lá tre, cánh + bông đào | Bánh chưng, câu đối, cá chép, đèn trên dây tre | Nồi bánh chưng trên bếp lửa, cây nêu (nền: cổng làng, nhà tranh, ruộng lúa, trâu, luỹ tre) |

- **Chọn theme:** nút *Giao diện* → *Trang trí*. Danh sách **tự đổi theo ngày lễ đang diễn ra** (bảng dưới) + công tắc bật / tắt cho mọi ngày lễ. Dưới các ô có ghi khoảng ngày và dịp lễ kế tiếp. Công tắc **Hình nền** tắt riêng phong cảnh sau các card. Lựa chọn nhớ riêng từng dịp; ngày thường không trang trí nên không có ô nào.

| Ngày lễ | Theme trong *Trang trí* (đầu tiên = mặc định) |
|---|---|
| Tết dương lịch | Bình minh, Pháo hoa, Mai đào, Múa lân, Phố hội, Làng quê |
| Tết Nguyên Đán | Mai đào, Múa lân, Phố hội, Làng quê, Bình minh |
| Giỗ Tổ, 30/4 – 1/5, Quốc khánh | Quốc lễ |
| Thương binh Liệt sĩ 27/7 | Tri ân |
| Trung thu | Trung thu |
| 8/3, 20/10 | Hoa hồng |
| Ngày Văn hóa 24/11 | Di sản |
| Noel | Giáng sinh |

- Trùng nhau → ưu tiên theo thứ tự enum `VnHoliday` (Tết trước).
- App kiểm tra lại mỗi 5 phút → qua nửa đêm tự đổi, không cần reload.
- Âm lịch tính offline (thuật toán Hồ Ngọc Đức, múi giờ +7).

### Hiển thị ở đâu

| Thành phần | Vị trí |
|---|---|
| Chip lời chúc (`HolidayBadge`) | Cạnh tiêu đề *Website Dashboard*. Tooltip = lời chúc. **Bấm = tắt/bật mọi hiệu ứng** (nhớ ở `flutter.holiday_effects_off`) |
| Quầng màu + phong cảnh (cành hoa, núi Phú Sĩ, trăng, pháo hoa) | **Sau** nội dung → chỉ lộ ở khoảng trống, không che card |
| Dây trang trí | Gọn trong ~16px mép trên vùng nội dung |
| Hạt rơi | Thưa, rõ ở vùng tiêu đề, **mờ dần và tan hẳn trước lưới card** |
| Vật đặc trưng | Sidebar mở rộng: thẻ cuối sidebar (ẩn khi màn thấp < 700px). Sidebar **thu gọn**: ô mini 48px trên dòng health, vật chính ↔ bạn đồng hành (ông già Noel, đèn ông sao) thay nhau hiện mỗi 6s, tooltip = lời chúc (ẩn khi màn < 600px). **Bấm vào thẻ / ô mini → mở lịch làm việc cả năm**. Màn < 900px: góc phải dưới (không nhận click) |

Chỉ phủ vùng nội dung, không đè sidebar. Hệ điều hành bật **giảm chuyển động** → khung tĩnh.

### Hiệu năng

- Hình nặng (cành hoa, núi, chậu cây…) vẽ **1 lần** thành ảnh rồi dán lại (`bake`); hạt rơi + dây trang trí gộp trong 1 ảnh sprite, vẽ bằng 1–2 lệnh `drawRawAtlas` / khung ([`holiday_art.dart`](lib/holiday/holiday_art.dart)).
- Chạy theo 1 timer chung ~30 khung/giây (vật ở sidebar ~15), **không** dùng `AnimationController.repeat()`: ticker bắt cả trang vẽ lại 60–144 lần/giây ([`holiday_clock.dart`](lib/holiday/holiday_clock.dart)).
- Tự dừng khi có dialog che, khi tắt hiệu ứng, khi hệ điều hành bật giảm chuyển động.
- **Tự giảm khi máy chậm** ([`holiday_quality.dart`](lib/holiday/holiday_quality.dart)): đo số khung thật sự lên màn và thời gian vẽ mỗi khung, từng đợt 2 giây. Kém 3 đợt liền (~10 giây sau khi mở trang) → giảm 1 nấc:

  | Nấc | Chuyển động |
  |---|---|
  | Đầy đủ | ~30 khung/giây |
  | Giảm bớt | ~15 khung/giây, chip không còn vệt sáng |
  | Đứng yên | Hình tĩnh, không tốn gì thêm (rất chậm → xuống thẳng nấc này) |

  Khi đã giảm, *Giao diện* → *Trang trí* có ghi lý do + nút **Vẫn chạy đầy đủ**. Tab ẩn, máy ngủ, khựng 1 lúc rồi hết → không tính. Bản debug (`flutter run`) không đo; muốn thử thật: chạy `--release` rồi bật CPU throttling trong DevTools của trình duyệt.

### Xem thử ngày lễ khác (không cần đổi giờ máy)

```bash
# Thêm vào URL:  ?holiday=tet   (midAutumn, hungKings, reunification, nationalDay,
#                                womensDay, vnWomensDay, remembranceDay, cultureDay,
#                                newYear, christmas, off)
http://localhost:5000/?holiday=tet
# Chọn theme:    &style=japan   (phải thuộc ngày lễ đó, xem bảng ở trên)
http://localhost:5000/?holiday=tet&style=japan
# Xem mức giảm:  &motion=lite  hoặc  &motion=still
http://localhost:5000/?holiday=tet&motion=still

# Hoặc khi build / run:
flutter run -d chrome --web-port=5000 --dart-define=HOLIDAY=midAutumn
```

### Sửa / thêm ngày lễ

- **Đổi mốc thời gian:** hàm `_match` trong [`vn_holiday.dart`](lib/holiday/vn_holiday.dart).
- **Thêm ngày lễ:** thêm 1 giá trị vào enum `VnHoliday` (tên, lời chúc, `themes`) + 1 nhánh trong `_match`.
- **Thêm / bớt theme của 1 ngày lễ:** sửa danh sách `themes` trong `VnHoliday`; ô chọn trong *Trang trí* tự có.
- **Thêm theme mới:** viết 1 file `kit_*.dart` kế thừa `HolidayKit` ([`holiday_kit.dart`](lib/holiday/holiday_kit.dart): hạt rơi, dây mép trên, phong cảnh, vật chính, bạn đồng hành) → thêm 1 giá trị vào enum `HolidayTheme` → thêm vào `themes` của ngày lễ.
- **Độ dày hạt rơi:** biến `density` trong `_FrontPainter._particles` ([`holiday_decor.dart`](lib/holiday/holiday_decor.dart)) — số càng lớn càng thưa.
