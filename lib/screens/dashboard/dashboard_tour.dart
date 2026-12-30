import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../widgets/onboarding_tour.dart';
import '../../widgets/sidebar.dart';
import 'widgets/dept_example.dart';

/// Neo các vùng được giới thiệu trong hướng dẫn người mới (OnboardingTour).
class TourKeys {
  final sidebar = GlobalKey(debugLabel: 'tour.sidebar');
  final status = GlobalKey(debugLabel: 'tour.status');
  final search = GlobalKey(debugLabel: 'tour.search');
  final filter = GlobalKey(debugLabel: 'tour.filter');
  final preview = GlobalKey(debugLabel: 'tour.preview');
  final calendar = GlobalKey(debugLabel: 'tour.calendar');
  final theme = GlobalKey(debugLabel: 'tour.theme');
  final refresh = GlobalKey(debugLabel: 'tour.refresh');
  final help = GlobalKey(debugLabel: 'tour.help');
  final frequent = GlobalKey(debugLabel: 'tour.frequent');
  final card = GlobalKey(debugLabel: 'tour.card');
  final upload = GlobalKey(debugLabel: 'tour.upload');
  final account = GlobalKey(debugLabel: 'tour.account');
}

/// Các bước hướng dẫn dashboard. [narrow] = màn hẹp (phòng ban dạng chip),
/// [sidebarCollapsed] = sidebar đang thu gọn (ô icon).
List<TourStep> dashboardTourSteps(
  TourKeys keys, {
  required bool narrow,
  required bool sidebarCollapsed,
}) => [
  const TourStep(
    icon: LucideIcons.sparkles,
    title: 'Chào mừng đến IT PRO',
    body:
        'Website Dashboard tập hợp toàn bộ website nội bộ của các phòng '
        'ban và tự kiểm tra site nào đang online / offline.\n'
        'Hướng dẫn nhanh này giới thiệu các nút chức năng (khoảng 1 phút). '
        'Dùng phím ← → để chuyển bước, Esc để thoát.',
  ),
  TourStep(
    target: keys.sidebar,
    icon: LucideIcons.layoutGrid,
    title: 'Phòng ban',
    body:
        'Bấm vào tên 1 phòng ban để chỉ xem website của phòng đó. '
        'Bấm "All sites" để xem lại tất cả.',
    example: DeptExample(
      mode: narrow
          ? DeptExampleMode.chip
          : (sidebarCollapsed ? DeptExampleMode.rail : DeptExampleMode.row),
    ),
    items: [
      if (narrow || !sidebarCollapsed) ...[
        (
          LucideIcons.wifiOff,
          'Nhãn ĐỎ (biểu tượng wifi gạch chéo + số): số website của '
              'phòng đang KHÔNG truy cập được. Ví dụ trên: phòng KVH có '
              '2 site đang lỗi.',
        ),
        (
          LucideIcons.hash,
          'Số XÁM: tổng số website của phòng (ví dụ trên: 5 site).',
        ),
      ] else
        (
          LucideIcons.wifiOff,
          'Số ĐỎ ở góc ô: số website của phòng đang KHÔNG truy cập được. '
              'Di chuột lên ô để xem tên phòng và số site.',
        ),
      (
        LucideIcons.circleCheck,
        'Không có nhãn đỏ = mọi site của phòng đều hoạt động bình thường.',
      ),
      if (!narrow)
        (
          sidebarCollapsed
              ? LucideIcons.panelLeftOpen
              : LucideIcons.panelLeftClose,
          'Nút thu gọn / mở rộng thanh bên — phím tắt '
              '${Sidebar.shortcutLabel}',
        ),
    ],
  ),
  TourStep(
    target: keys.status,
    icon: LucideIcons.activity,
    title: 'Tình trạng chung',
    body:
        'Cho biết nhanh hệ thống đang ổn hay không. Di chuột lên dòng '
        'này để xem giải thích chi tiết.',
    items: const [
      (
        LucideIcons.circleCheck,
        '21/24 online: 21 trên tổng 24 site đang truy cập được',
      ),
      (
        LucideIcons.gauge,
        'Phản hồi ~180 ms: thời gian một site thường mất để trả lời. '
            'Càng nhỏ càng nhanh (1000 ms = 1 giây)',
      ),
      (
        LucideIcons.clock,
        'Cập nhật lúc …: lần kiểm tra gần nhất. Trang tự kiểm tra lại '
            'mỗi 60 giây',
      ),
    ],
  ),
  TourStep(
    target: keys.search,
    icon: LucideIcons.search,
    title: 'Tìm kiếm',
    body: 'Tìm theo tên, URL hoặc tên phòng ban.',
    items: const [
      (LucideIcons.keyboard, 'Nhấn / ở bất kỳ đâu để nhảy vào ô tìm kiếm'),
      (LucideIcons.x, 'Esc để xoá nội dung tìm kiếm'),
    ],
  ),
  TourStep(
    target: keys.filter,
    icon: LucideIcons.listFilter,
    title: 'Lọc theo trạng thái',
    body:
        'All / Online / Offline. Con số bên cạnh là số site khớp phòng '
        'ban và từ khoá đang chọn.',
  ),
  TourStep(
    target: keys.preview,
    icon: LucideIcons.image,
    title: 'Ẩn / hiện ảnh xem trước',
    body:
        'Bật/tắt ảnh chụp màn hình trên tất cả thẻ website. Tắt đi để '
        'danh sách gọn hơn. Lựa chọn được ghi nhớ.',
  ),
  TourStep(
    target: keys.calendar,
    icon: LucideIcons.calendarDays,
    title: 'Lịch làm việc',
    body:
        'Xem ngày nghỉ lễ, nghỉ công ty và số ngày còn lại đến kỳ nghỉ '
        'kế tiếp. Chọn đúng ca của bạn (Hành chính & Ca A hoặc Ca B); '
        'lựa chọn được ghi nhớ. Bấm "Xem cả năm" để mở lịch 12 tháng.',
  ),
  TourStep(
    target: keys.theme,
    icon: LucideIcons.palette,
    title: 'Giao diện & chủ đề màu',
    body:
        'Chọn Sáng / Tối và chủ đề màu theo lĩnh vực (IT, MA, PC, '
        'Product, Xưởng…). Lựa chọn được ghi nhớ cho lần sau.',
  ),
  TourStep(
    target: keys.refresh,
    icon: LucideIcons.refreshCw,
    title: 'Làm mới',
    body:
        'Chụp lại ảnh và kiểm tra lại toàn bộ site ngay. Sau khi bấm, nút '
        'tạm khoá 10 giây để tránh bấm liên tục.',
  ),
  TourStep(
    target: keys.upload,
    icon: LucideIcons.plus,
    title: 'Thêm website',
    body:
        'Đăng ký website nội bộ của bạn lên dashboard (cần đăng nhập). '
        'Chọn ai được xem:',
    items: const [
      (
        LucideIcons.globe,
        'Public: ai cũng xem được — hiện sau khi admin phê duyệt',
      ),
      (
        LucideIcons.lock,
        'Private: chỉ bạn và admin thấy — hiện ngay, không cần duyệt',
      ),
    ],
  ),
  TourStep(
    target: keys.account,
    icon: LucideIcons.circleUser,
    title: 'Tài khoản',
    body:
        'Đăng nhập để thêm website và xem site Private của bạn. Sau khi '
        'đăng nhập, bấm vào avatar để mở:',
    items: const [
      (
        LucideIcons.folderOpen,
        'Website của tôi: theo dõi trạng thái duyệt, sửa & gửi lại',
      ),
      (
        LucideIcons.shieldCheck,
        'Duyệt website (chỉ admin): phê duyệt / từ chối site Public',
      ),
    ],
  ),
  TourStep(
    target: keys.frequent,
    icon: LucideIcons.star,
    title: 'Favorites',
    body: 'Các site bạn đã gắn sao ★.',
    items: const [
      (LucideIcons.grab, 'Kéo thả thẻ để đổi thứ tự'),
      (LucideIcons.star, 'Bỏ sao để gỡ site khỏi khung này'),
    ],
  ),
  TourStep(
    target: keys.card,
    icon: LucideIcons.panelsTopLeft,
    title: 'Thẻ website',
    body:
        'Chấm màu cạnh tên cho biết trạng thái: xanh = online, cam = chậm '
        '/ cần đăng nhập / đang kiểm tra, đỏ = offline, xám = chưa kiểm tra. '
        'Di chuột lên chấm để xem chi tiết.',
    items: const [
      (LucideIcons.star, 'Gắn sao để thêm site vào Favorites'),
      (LucideIcons.externalLink, 'Mở site trong tab mới'),
      (LucideIcons.copy, 'Sao chép địa chỉ URL'),
      (
        LucideIcons.mousePointerClick,
        'Bấm vào ảnh xem trước cũng mở site. Ảnh trống → nút "Open live" '
            'để xem trực tiếp',
      ),
    ],
  ),
  TourStep(
    target: keys.help,
    icon: LucideIcons.circleHelp,
    title: 'Xem lại hướng dẫn',
    body: 'Bấm nút này (hoặc phím ?) bất cứ lúc nào để xem lại hướng dẫn.',
  ),
];
