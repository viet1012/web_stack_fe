import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../calendar/work_calendar.dart' show dateOnly;
import '../holiday/holiday_decor.dart';
import '../holiday/holiday_quality.dart';
import '../models/submission.dart';
import '../models/website.dart';
import '../services/auth_store.dart';
import '../services/screenshot_store.dart';
import '../services/status_store.dart';
import '../services/submission_store.dart';
import '../services/visit_store.dart';
import '../services/website_service.dart';
import '../theme/dash_theme.dart';
import '../theme/responsive.dart';
import '../widgets/site_icons.dart' show SiteIcon;
import '../widgets/account_button.dart';
import '../widgets/dash_ui.dart';
import '../widgets/form_ui.dart' show showSidePanel;
import '../widgets/login_dialog.dart';
import '../widgets/my_sites_panel.dart';
import '../widgets/onboarding_tour.dart';
import '../widgets/preview_dialog.dart';
import '../widgets/review_panel.dart';
import '../widgets/upload_dialog.dart';
import '../widgets/sidebar.dart';
import '../widgets/site_thumbnail.dart' show Shimmer;
import '../widgets/team_art.dart' show DeptHealth;
import '../widgets/theme_picker.dart';
import '../widgets/website_card.dart';
import '../widgets/work_calendar_panel.dart';

enum StatusFilter { all, online, offline }

/// Neo các vùng được giới thiệu trong hướng dẫn người mới (OnboardingTour).
class _TourKeys {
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

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // DATA
  // ============================================================

  /// Site hiển thị = GET /api/websites. BE đã lọc theo người xem: site hệ
  /// thống + site người dùng đã duyệt (Public) + Private của mình (admin: hết).
  List<Website> all = [];
  List<Website> _remote = [];
  int _listVersion = 0;

  void _mergeAll() {
    all = [..._remote];
    _listVersion++;
  }

  /// Site cần ảnh chụp tự động = mọi site KHÔNG có ảnh xem trước tự tải lên.
  List<String> get _shotUrls => [
    for (final w in all)
      if (w.previewImage == null) w.url.trim(),
  ];

  /// Đăng nhập/đăng xuất, thêm/duyệt/xoá site → tải lại danh sách từ BE
  /// (quyền xem thay đổi). Site mới xuất hiện → lấy ảnh chụp ngay.
  String? _lastAccount;
  bool? _lastAdmin;

  void _onAccountChanged() {
    final u = auth.user;
    if (u?.username == _lastAccount && u?.isAdmin == _lastAdmin) return;
    _lastAccount = u?.username;
    _lastAdmin = u?.isAdmin;
    // Đổi quyền → ẩn/hiện nút Sửa trên card (kể cả khi danh sách site
    // không đổi nên _reloadSites không setState).
    if (mounted) setState(() {});
    _reloadSites();
  }

  Future<void> _reloadSites() async {
    if (!mounted || loading) return;
    try {
      final data = await WebsiteService.fetchWebsites();
      if (!mounted || isSameWebsiteList(_remote, data)) return;
      final before = all.map((e) => e.url.trim()).toSet();
      setState(() {
        _remote = data;
        _mergeAll();
      });
      final keep = all.map((e) => e.url.trim()).toSet();
      store.retain(keep);
      shots.retain(keep);
      final fresh = all.where((w) => !before.contains(w.url.trim())).toList();
      for (final w in fresh) {
        if (w.previewImage == null) shots.fetchOne(w.url.trim());
      }
      if (fresh.isNotEmpty) store.refreshAll(all);
    } catch (e) {
      debugPrint('[RELOAD SITES ERROR] $e');
    }
  }

  final StatusStore store = StatusStore();
  final ScreenshotStore shots = ScreenshotStore();
  final VisitStore visits = VisitStore()..load();

  String selectedDepartment = kAllDept;
  StatusFilter statusFilter = StatusFilter.all;
  String query = '';

  /// Sidebar thu gọn (màn rộng), nhớ trong localStorage.
  static const _collapsedKey = 'itpro.sidebarCollapsed';
  bool _sidebarCollapsed = () {
    try {
      return html.window.localStorage[_collapsedKey] == '1';
    } catch (_) {
      return false;
    }
  }();

  void _toggleSidebar() {
    setState(() => _sidebarCollapsed = !_sidebarCollapsed);
    try {
      html.window.localStorage[_collapsedKey] = _sidebarCollapsed ? '1' : '0';
    } catch (_) {}
  }

  /// Ẩn/hiện ảnh preview của TẤT CẢ card (mặc định hiện), nhớ trong localStorage.
  static const _previewKey = 'itpro.showPreview';
  bool _showPreview = () {
    try {
      return html.window.localStorage[_previewKey] != '0';
    } catch (_) {
      return true;
    }
  }();

  /// Thứ tự kéo-thả của Favorites (danh sách id), lưu localStorage.
  static const _favOrderKey = 'itpro.favOrder';
  List<int> _favOrder = () {
    try {
      final raw = html.window.localStorage[_favOrderKey];
      if (raw == null || raw.isEmpty) return <int>[];
      return (jsonDecode(raw) as List)
          .whereType<num>()
          .map((e) => e.toInt())
          .toList();
    } catch (_) {
      return <int>[];
    }
  }();

  /// Site được gắn sao (hiện ở Favorites), lưu localStorage.
  /// Không hết hạn — chỉ mất khi bỏ sao hoặc xoá dữ liệu trình duyệt.
  static const _starKey = 'itpro.starred';
  final Set<int> _starred = () {
    try {
      final raw = html.window.localStorage[_starKey];
      if (raw == null || raw.isEmpty) return <int>{};
      return (jsonDecode(raw) as List)
          .whereType<num>()
          .map((e) => e.toInt())
          .toSet();
    } catch (_) {
      return <int>{};
    }
  }();

  void _toggleStar(Website w) {
    setState(() {
      if (!_starred.remove(w.id)) _starred.add(w.id);
    });
    try {
      html.window.localStorage[_starKey] = jsonEncode(_starred.toList());
    } catch (_) {}
  }

  /// Sắp [items] theo thứ tự người dùng kéo thả.
  /// Site chưa từng được kéo → đứng sau, giữ thứ tự gốc.
  List<Website> _applyFavOrder(List<Website> items) {
    int rank(Website w) {
      final i = _favOrder.indexOf(w.id);
      return i < 0 ? 1 << 20 : i;
    }

    final base = {for (var i = 0; i < items.length; i++) items[i].id: i};
    return [...items]..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : base[a.id]!.compareTo(base[b.id]!);
    });
  }

  /// Thả [dragId] vào vị trí của [targetId] trong danh sách đang hiển thị.
  void _moveFav(List<Website> shown, int dragId, int targetId) {
    if (dragId == targetId) return;
    final ids = shown.map((w) => w.id).toList();
    final from = ids.indexOf(dragId);
    final to = ids.indexOf(targetId);
    if (from < 0 || to < 0) return;
    ids.removeAt(from);
    // Kéo sang phải → chèn SAU ô đích; kéo sang trái → chèn TRƯỚC ô đích.
    ids.insert(
      from < to ? ids.indexOf(targetId) + 1 : ids.indexOf(targetId),
      dragId,
    );

    setState(() {
      _favOrder = [...ids, ..._favOrder.where((id) => !ids.contains(id))];
    });
    try {
      html.window.localStorage[_favOrderKey] = jsonEncode(_favOrder);
    } catch (_) {}
  }

  void _togglePreviewAll() {
    setState(() => _showPreview = !_showPreview);
    try {
      html.window.localStorage[_previewKey] = _showPreview ? '1' : '0';
    } catch (_) {}
  }

  // ============================================================
  // ONBOARDING TOUR
  // ============================================================

  final _tk = _TourKeys();
  bool _touring = false;

  Future<void> _startTour() async {
    if (!mounted || _touring) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final narrow = MediaQuery.sizeOf(context).width < 900;
    _touring = true;
    try {
      await OnboardingTour.show(context, [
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
          target: _tk.sidebar,
          icon: LucideIcons.layoutGrid,
          title: 'Phòng ban',
          body:
              'Bấm vào tên 1 phòng ban để chỉ xem website của phòng đó. '
              'Bấm "All sites" để xem lại tất cả.',
          example: _DeptExample(
            mode: narrow
                ? _DeptExampleMode.chip
                : (_sidebarCollapsed
                      ? _DeptExampleMode.rail
                      : _DeptExampleMode.row),
          ),
          items: [
            if (narrow || !_sidebarCollapsed) ...[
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
                _sidebarCollapsed
                    ? LucideIcons.panelLeftOpen
                    : LucideIcons.panelLeftClose,
                'Nút thu gọn / mở rộng thanh bên — phím tắt '
                    '${Sidebar.shortcutLabel}',
              ),
          ],
        ),
        TourStep(
          target: _tk.status,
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
          target: _tk.search,
          icon: LucideIcons.search,
          title: 'Tìm kiếm',
          body: 'Tìm theo tên, URL hoặc tên phòng ban.',
          items: const [
            (
              LucideIcons.keyboard,
              'Nhấn / ở bất kỳ đâu để nhảy vào ô tìm kiếm',
            ),
            (LucideIcons.x, 'Esc để xoá nội dung tìm kiếm'),
          ],
        ),
        TourStep(
          target: _tk.filter,
          icon: LucideIcons.listFilter,
          title: 'Lọc theo trạng thái',
          body:
              'All / Online / Offline. Con số bên cạnh là số site khớp phòng '
              'ban và từ khoá đang chọn.',
        ),
        TourStep(
          target: _tk.preview,
          icon: LucideIcons.image,
          title: 'Ẩn / hiện ảnh xem trước',
          body:
              'Bật/tắt ảnh chụp màn hình trên tất cả thẻ website. Tắt đi để '
              'danh sách gọn hơn. Lựa chọn được ghi nhớ.',
        ),
        TourStep(
          target: _tk.calendar,
          icon: LucideIcons.calendarDays,
          title: 'Lịch làm việc',
          body:
              'Xem ngày nghỉ lễ, nghỉ công ty và số ngày còn lại đến kỳ nghỉ '
              'kế tiếp. Chọn đúng ca của bạn (Hành chính & Ca A hoặc Ca B); '
              'lựa chọn được ghi nhớ. Bấm "Xem cả năm" để mở lịch 12 tháng.',
        ),
        TourStep(
          target: _tk.theme,
          icon: LucideIcons.palette,
          title: 'Giao diện & chủ đề màu',
          body:
              'Chọn Sáng / Tối và chủ đề màu theo lĩnh vực (IT, MA, PC, '
              'Product, Xưởng…). Lựa chọn được ghi nhớ cho lần sau.',
        ),
        TourStep(
          target: _tk.refresh,
          icon: LucideIcons.refreshCw,
          title: 'Làm mới',
          body:
              'Chụp lại ảnh và kiểm tra lại toàn bộ site ngay. Sau khi bấm, nút '
              'tạm khoá 10 giây để tránh bấm liên tục.',
        ),
        TourStep(
          target: _tk.upload,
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
          target: _tk.account,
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
          target: _tk.frequent,
          icon: LucideIcons.star,
          title: 'Favorites',
          body: 'Các site bạn đã gắn sao ★.',
          items: const [
            (LucideIcons.grab, 'Kéo thả thẻ để đổi thứ tự'),
            (LucideIcons.star, 'Bỏ sao để gỡ site khỏi khung này'),
          ],
        ),
        TourStep(
          target: _tk.card,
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
          target: _tk.help,
          icon: LucideIcons.circleHelp,
          title: 'Xem lại hướng dẫn',
          body:
              'Bấm nút này (hoặc phím ?) bất cứ lúc nào để xem lại hướng dẫn.',
        ),
      ]);
    } finally {
      _touring = false;
    }
  }

  bool loading = true;
  String? loadError;

  /// Stagger fade-in chỉ chạy 1 lần lúc load đầu.
  bool _stagger = true;

  // ============================================================
  // REFRESH
  // ============================================================

  static const Duration _refreshInterval = Duration(seconds: 60);
  Timer? _refreshTimer;
  bool _fetching = false;
  StreamSubscription<html.Event>? _visibilitySub;

  /// Sau khi bấm Refresh: khóa nút 10s (tránh spam chụp lại).
  static const Duration _refreshCooldown = Duration(seconds: 10);
  final ValueNotifier<bool> _coolingDown = ValueNotifier(false);
  Timer? _cooldownTimer;

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  // ============================================================
  // SEARCH
  // ============================================================

  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode(debugLabel: 'search');
  Timer? _searchDebounce;

  // ============================================================
  // INIT / DISPOSE
  // ============================================================

  @override
  void initState() {
    super.initState();

    store.addListener(_onStoreChanged);
    store.runVersion.addListener(_onRunFinished);
    _lastAccount = auth.user?.username;
    _lastAdmin = auth.user?.isAdmin;
    auth.addListener(_onAccountChanged);
    submissions.changes.addListener(_reloadSites);
    HardwareKeyboard.instance.addHandler(_onKey);

    // Tạm dừng auto-refresh khi tab bị ẩn; quay lại thì check nếu đã quá hạn.
    _visibilitySub = html.document.onVisibilityChange.listen((_) {
      if (html.document.hidden == true) return;
      HolidayQuality.settle();
      final last = store.lastRun;
      if (last == null || DateTime.now().difference(last) >= _refreshInterval) {
        _refresh(manual: false);
      }
    });

    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      if (html.document.hidden != true) _refresh(manual: false);
    });

    _initialLoad();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _visibilitySub?.cancel();
    _searchDebounce?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    store.removeListener(_onStoreChanged);
    store.runVersion.removeListener(_onRunFinished);
    auth.removeListener(_onAccountChanged);
    submissions.changes.removeListener(_reloadSites);
    store.dispose();
    shots.dispose();
    visits.dispose();
    _cooldownTimer?.cancel();
    _coolingDown.dispose();
    _spin.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _initialLoad() async {
    setState(() {
      loading = true;
      loadError = null;
    });

    await store.loadLastSeen();

    try {
      final data = await WebsiteService.fetchWebsites();
      if (!mounted) return;

      setState(() {
        _remote = data;
        _mergeAll();
        loading = false;
      });

      // Tắt stagger sau lần hiển thị đầu.
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) _stagger = false;
      });

      // Lần đầu vào trang → tự mở hướng dẫn (sau khi card đã hiện xong).
      if (!OnboardingTour.seen) {
        Future.delayed(const Duration(milliseconds: 1600), _startTour);
      }

      store.refreshAll(all);
      shots.fetchAll(_shotUrls);
    } catch (e) {
      debugPrint('[INITIAL LOAD ERROR] $e');
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  /// manual = true: POST /api/screenshot/refresh (tất cả) + check-status lại,
  ///   hiện "Checking…" cho mọi card, khóa nút 10s.
  /// auto (60s): chỉ check-status, giữ trạng thái cũ, cập nhật tại chỗ.
  Future<void> _refresh({bool manual = true}) async {
    if (!mounted || _fetching || store.running) return;
    if (manual && _coolingDown.value) return;
    if (loadError != null && _remote.isEmpty) return _initialLoad();

    if (manual) {
      _coolingDown.value = true;
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer(_refreshCooldown, () {
        if (mounted) _coolingDown.value = false;
      });
    }

    var listChanged = false;
    _fetching = true;
    try {
      final data = await WebsiteService.fetchWebsites();
      if (!mounted) return;

      if (!isSameWebsiteList(_remote, data)) {
        listChanged = true;
        setState(() {
          _remote = data;
          _mergeAll();
        });
        final keep = all.map((e) => e.url.trim()).toSet();
        store.retain(keep);
        shots.retain(keep);
      }
    } catch (e) {
      debugPrint('[REFRESH ERROR] $e');
    } finally {
      _fetching = false;
    }

    if (!mounted) return;
    final urls = _shotUrls;

    if (manual) {
      // POST /screenshot/refresh xong (BE đã quên "không có icon") → tải lại icon.
      shots.refreshAll(urls).whenComplete(SiteIcon.forgetMissing);
    } else if (listChanged) {
      shots.fetchAll(urls);
    }

    await store.refreshAll(all, markChecking: manual);
  }

  bool isSameWebsiteList(List<Website> a, List<Website> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.id != y.id ||
          x.name != y.name ||
          x.url != y.url ||
          x.type != y.type ||
          x.icon != y.icon ||
          x.iconUrl != y.iconUrl ||
          x.departmentName != y.departmentName ||
          x.isPrivate != y.isPrivate ||
          x.owner != y.owner ||
          x.ownerName != y.ownerName ||
          x.previewImage != y.previewImage ||
          x.customIcon != y.customIcon) {
        return false;
      }
    }
    return true;
  }

  // ============================================================
  // STORE LISTENERS
  // ============================================================

  void _onStoreChanged() {
    if (store.running && !_spin.isAnimating && !Motion.reduced(context)) {
      _spin.repeat();
    } else if (!store.running && _spin.isAnimating) {
      _spin.stop();
      _spin.value = 0;
    }
  }

  /// Card tự update tại chỗ (chấm online, độ trễ…). Chỉ dựng lại cả lưới khi
  /// có site ĐỔI online ↔ offline (thứ tự offline-lên-đầu / bộ lọc thay đổi)
  /// → check định kỳ 60s không làm lưới "reload" khi không có gì đổi.
  String? _statusSig;

  String _statusSignature() {
    final b = StringBuffer();
    for (final w in all) {
      final s = _st(w);
      b
        ..write(w.id)
        ..write(s.isOffline ? 'x' : (s.isReachable ? 'o' : '?'))
        ..write(',');
    }
    return b.toString();
  }

  void _onRunFinished() {
    if (!mounted) return;
    final sig = _statusSignature();
    if (sig == _statusSig) return;
    _statusSig = sig;
    setState(() {});
  }

  // ============================================================
  // KEYBOARD: "/" focus search
  // ============================================================

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    // Ctrl+B (⌘B trên Mac): đóng/mở sidebar — hoạt động cả khi đang gõ search.
    final kb = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyB &&
        (kb.isControlPressed || kb.isMetaPressed) &&
        !kb.isShiftPressed &&
        !kb.isAltPressed) {
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
      if (MediaQuery.sizeOf(context).width < 900) return false; // màn hẹp
      _toggleSidebar();
      return true;
    }

    // "?" (Shift + /): mở hướng dẫn — trừ khi đang gõ trong ô tìm kiếm.
    if (event.character == '?') {
      if (_searchFocus.hasFocus) return false;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
      _startTour();
      return true;
    }

    if (event.character != '/' &&
        event.logicalKey != LogicalKeyboardKey.slash) {
      return false;
    }
    if (_searchFocus.hasFocus) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;

    _searchFocus.requestFocus();
    _searchCtrl.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchCtrl.text.length,
    );
    return true;
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => query = value.trim().toLowerCase());
    });
  }

  // ============================================================
  // DERIVED DATA
  // ============================================================

  SiteStatus _st(Website w) => store.get(w.url.trim());

  bool _inDept(Website w) =>
      selectedDepartment == kAllDept || w.departmentName == selectedDepartment;

  bool _matchQuery(Website w) =>
      query.isEmpty ||
      '${w.name} ${w.url} ${w.departmentName}'.toLowerCase().contains(query);

  Object? _memoKey;
  List<Website> _memo = const [];

  List<Website> get filtered {
    final key = Object.hash(
      _listVersion,
      selectedDepartment,
      statusFilter,
      query,
      store.runVersion.value,
    );
    if (key == _memoKey) return _memo;

    final list = all.where((w) {
      if (!_inDept(w) || !_matchQuery(w)) return false;
      final s = _st(w);
      if (statusFilter == StatusFilter.online && !s.isReachable) return false;
      if (statusFilter == StatusFilter.offline && !s.isOffline) return false;
      return true;
    }).toList();

    // Thứ tự phòng ban (để nhóm) → offline lên đầu trong nhóm → tên.
    list.sort((a, b) {
      final d = deptRank(
        a.departmentName,
      ).compareTo(deptRank(b.departmentName));
      if (d != 0) return d;
      final n = a.departmentName.compareTo(b.departmentName);
      if (n != 0) return n;
      final oa = _st(a).isOffline ? 0 : 1;
      final ob = _st(b).isOffline ? 0 : 1;
      if (oa != ob) return oa.compareTo(ob);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    _memoKey = key;
    _memo = list;
    return list;
  }

  List<DeptHealth> _deptHealth() {
    final names =
        all
            .map((e) => e.departmentName)
            .where((e) => e.trim().isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) {
            final r = deptRank(a).compareTo(deptRank(b));
            return r != 0 ? r : a.compareTo(b);
          });

    DeptHealth build(String name, Iterable<Website> sites) {
      var online = 0;
      var offline = 0;
      var checking = 0;
      var unknown = 0;
      var total = 0;
      for (final w in sites) {
        total++;
        final s = store.get(w.url);
        if (s.isReachable) online++;
        if (s.isOffline) offline++;
        if (s.isChecking) checking++;
        if (s.isUnknown) unknown++;
      }
      return DeptHealth(
        name: name,
        total: total,
        online: online,
        offline: offline,
        checking: checking,
        unknown: unknown,
      );
    }

    return [
      build(kAllDept, all),
      for (final n in names) build(n, all.where((w) => w.departmentName == n)),
    ];
  }

  int? _medianLatency() {
    final l = [
      for (final w in all)
        if (_st(w).isReachable && _st(w).latencyMs != null) _st(w).latencyMs!,
    ]..sort();
    if (l.isEmpty) return null;
    final mid = l.length ~/ 2;
    return l.length.isOdd ? l[mid] : ((l[mid - 1] + l[mid]) / 2).round();
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  void _open(Website w) {
    openWebsite(w);
    visits.record(w.id);
  }

  void _openLive(Website w) {
    showPreviewDialog(
      context,
      website: w,
      status: store.of(w.url.trim()),
      onRecapture: () => shots.refreshOne(w.url.trim()),
    );
  }

  void _selectDept(String v) {
    if (v == selectedDepartment) return;
    setState(() => selectedDepartment = v);
  }

  // ------------------------------------------------------------
  // THÊM WEBSITE / TÀI KHOẢN (xem services/submission_store.dart)
  // ------------------------------------------------------------

  /// Phòng ban cho form: thứ tự chuẩn + phòng ban lạ có trong dữ liệu.
  /// Trùng chỉ khác hoa/thường (PRO / Pro) → giữ 1, ưu tiên cách viết đang
  /// được nhiều site dùng nhất (để site mới vào đúng nhóm trên lưới).
  List<String> get _formDepartments {
    final used = <String, int>{};
    for (final w in _remote) {
      final d = w.departmentName.trim();
      if (d.isNotEmpty) used[d] = (used[d] ?? 0) + 1;
    }
    final byKey = <String, String>{};
    for (final d in [...kDeptColors.keys, ...used.keys]) {
      final k = d.toLowerCase();
      final cur = byKey[k];
      if (cur == null || (used[d] ?? 0) > (used[cur] ?? 0)) byKey[k] = d;
    }
    final names = byKey.values.toList()
      ..sort((a, b) {
        final r = deptRank(a).compareTo(deptRank(b));
        return r != 0 ? r : a.compareTo(b);
      });
    return names;
  }

  Future<void> _upload({Submission? edit}) async {
    final ok = await ensureLoggedIn(
      context,
      reason: 'Đăng nhập để thêm website lên dashboard.',
    );
    if (!ok || !mounted) return;
    await showUploadDialog(
      context,
      departments: _formDepartments,
      systemSites: _remote,
      edit: edit,
      onOpenMine: _openMySites,
    );
  }

  /// IT sửa trực tiếp 1 site bất kỳ trên dashboard (cả site hệ thống lẫn
  /// site người dùng thêm). BE kiểm quyền admin.
  Future<void> _editSite(Website w) async {
    if (!auth.isAdmin) return;
    await showUploadDialog(
      context,
      departments: _formDepartments,
      systemSites: _remote,
      edit: Submission.fromWebsite(w),
    );
  }

  void _login() => ensureLoggedIn(context);

  void _openMySites() {
    if (!auth.loggedIn) return;
    submissions.load();
    showSidePanel(
      context,
      builder: (panel) => MySitesPanel(
        onAdd: () {
          Navigator.of(panel).pop();
          _upload();
        },
        onEdit: (s) {
          Navigator.of(panel).pop();
          _upload(edit: s);
        },
      ),
    );
  }

  void _openReview() {
    if (!auth.isAdmin) return;
    submissions.load();
    showSidePanel(context, width: 520, builder: (_) => const ReviewPanel());
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < Bp.tablet;
    final pad = width < Bp.tiny ? 12.0 : (width < Bp.phone ? 16.0 : 24.0);
    // Đủ chỗ (sidebar + tiêu đề + search 240 + filter + refresh) → 1 hàng.
    final sideW = narrow
        ? 0.0
        : (_sidebarCollapsed ? Sidebar.railWidth : Sidebar.wideWidth);
    // + nút Thêm website & tài khoản (~290px), nút lịch → ngưỡng cao hơn.
    final inlineTools = width - sideW >= 1142;
    // Vùng nội dung hẹp: Thêm website / Đăng nhập / Refresh chỉ còn icon.
    final compactActions = width - sideW < 1000;

    // Thêm website + tài khoản: màn rộng ở header, màn hẹp ở thanh trên cùng
    // (cạnh logo) để tiêu đề không bị bóp.
    Widget actions({required bool compact}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _UploadButton(key: _tk.upload, compact: compact, onTap: _upload),
        const SizedBox(width: 10),
        AccountButton(
          key: _tk.account,
          compact: compact,
          onLogin: _login,
          onMySites: _openMySites,
          onReview: _openReview,
        ),
      ],
    );

    Widget sidebar({required bool compact}) => ListenableBuilder(
      key: _tk.sidebar,
      listenable: store,
      builder: (context, _) => HolidayColors(
        child: Sidebar(
          departments: _deptHealth(),
          selected: selectedDepartment,
          online: all.where((w) => _st(w).isReachable).length,
          total: all.length,
          compact: compact,
          collapsed: _sidebarCollapsed,
          onToggleCollapsed: _toggleSidebar,
          onSelect: _selectDept,
          actions: compact ? actions(compact: width < Bp.phone) : null,
        ),
      ),
    );

    final scroll = CustomScrollView(
      slivers: [
        if (narrow) SliverToBoxAdapter(child: sidebar(compact: true)),

        // Header (màn rộng: search + filter nằm cùng hàng tiêu đề)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, narrow ? 12 : 16, pad, 0),
            child: ListenableBuilder(
              listenable: store,
              builder: (context, _) => _Header(
                tourKeys: _tk,
                onHelp: _startTour,
                tools: inlineTools
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (i, t) in _toolbarItems(
                            searchWidth: 240,
                          ).indexed) ...[
                            if (i > 0) const SizedBox(width: 10),
                            t,
                          ],
                        ],
                      )
                    : null,
                online: all.where((w) => _st(w).isReachable).length,
                offline: all.where((w) => _st(w).isOffline).length,
                total: all.length,
                medianMs: _medianLatency(),
                running: store.running,
                lastRun: store.lastRun,
                coolingDown: _coolingDown,
                spin: _spin,
                onRefresh: () => _refresh(manual: true),
                showPreview: _showPreview,
                onTogglePreview: _togglePreviewAll,
                actions: narrow ? null : actions(compact: compactActions),
              ),
            ),
          ),
        ),

        // Favorites
        SliverToBoxAdapter(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => _frequent(pad),
          ),
        ),

        // Toolbar (chỉ khi không gom được vào header)
        if (!inlineTools)
          SliverToBoxAdapter(
            child: ListenableBuilder(
              listenable: store,
              builder: (context, _) => _toolbar(pad, narrow),
            ),
          ),

        // Offline banner
        SliverToBoxAdapter(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => _offlineBanner(pad),
          ),
        ),

        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 12, pad, pad),
          sliver: _body(),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: c.bg,
      // Màn rộng: sidebar nằm ĐÈ lên nội dung (Stack). Nội dung chỉ đổi lề
      // trái 1 lần khi bấm đóng/mở → lưới card layout lại đúng 1 lần, còn
      // animation độ rộng chỉ chạy trên sidebar → mượt, không lag.
      // HolidayLayers: trang trí ngày lễ (tự ẩn ngày thường) chỉ phủ vùng
      // nội dung, không đè sidebar.
      body: narrow
          ? HolidayLayers(cornerProp: true, child: scroll)
          : Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(left: sideW),
                    // Sidebar rộng / thu gọn đều tự có vật trang trí
                    // (thẻ cảnh / ô mini) → không đặt thêm ở góc nội dung.
                    child: HolidayLayers(child: scroll),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: sidebar(compact: false),
                ),
              ],
            ),
    );
  }

  // ------------------------------------------------------------
  // FAVORITES
  // ------------------------------------------------------------

  /// Chỉ hiện site user đã gắn sao (kể cả offline). Không gắn sao → ẩn khung.
  Widget _frequent(double pad) {
    final items = _applyFavOrder(
      all.where((w) => _starred.contains(w.id)).toList(),
    );
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.dash;

    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
      // Cùng kiểu khung phòng ban: viền ám nhẹ màu theme, bo 16.
      child: ThemeTint(
        builder: (context, tint, child) => Container(
          key: _tk.frequent,
          padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tint.frame),
          ),
          child: child,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tiêu đề: ★ Favorites · số site
            Padding(
              padding: const EdgeInsets.fromLTRB(3, 0, 3, 9),
              child: Tooltip(
                message:
                    'Site bạn đã gắn sao ★. Kéo thả để đổi thứ tự, bỏ sao để '
                    'gỡ khỏi khung.',
                child: Row(
                  children: [
                    const Icon(LucideIcons.star, size: 15, color: Brand.yellow),
                    const SizedBox(width: 7),
                    Text(
                      'Favorites',
                      style: displayText(
                        size: 15,
                        weight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${items.length}',
                      style: TextStyle(
                        color: c.muted,
                        fontSize: 12.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Dùng lại WebsiteCard (giống hệt card trong lưới: preview, chấm
            // trạng thái, nút mở/copy, theo nút ẩn/hiện preview ở header).
            // Độ rộng card theo cùng quy tắc lưới (tối thiểu 260px); nhiều hơn
            // số card vừa 1 hàng → xuống hàng (không cuộn ngang, vì trên web
            // chuột không cuộn ngang được → site thứ 7+ bị khuất).
            LayoutBuilder(
              builder: (context, cons) {
                const gap = 12.0;
                const minW = 260.0;
                final fit = ((cons.maxWidth + gap) / (minW + gap))
                    .floor()
                    .clamp(1, 99);
                final cardW = (cons.maxWidth - gap * (fit - 1)) / fit;

                Widget rowOf(int start) {
                  final end = (start + fit).clamp(0, items.length);
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = start; i < end; i++) ...[
                          if (i > start) const SizedBox(width: gap),
                          _favCard(items, i, cardW),
                        ],
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var s = 0; s < items.length; s += fit) ...[
                      if (s > 0) const SizedBox(height: gap),
                      rowOf(s),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _favCard(List<Website> items, int i, double cardW) {
    final w = items[i];
    return SizedBox(
      width: cardW,
      // Giữ icon ⠿ ở cạnh trái rồi kéo thả để đổi thứ tự (lưu itpro.favOrder).
      child: _FavSlot(
        id: w.id,
        width: cardW,
        onDrop: (dragId) => _moveFav(items, dragId, w.id),
        cardBuilder: (handle) => RepaintBoundary(
          child: WebsiteCard(
            key: ValueKey('freq-${w.id}'),
            website: w,
            status: store.of(w.url.trim()),
            meta: shots.of(w.url.trim()),
            showPreview: _showPreview,
            onOpen: () => _open(w),
            onOpenLive: () => _openLive(w),
            starred: _starred.contains(w.id),
            onToggleStar: () => _toggleStar(w),
            onEdit: auth.isAdmin ? () => _editSite(w) : null,
            moveHandle: handle,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // TOOLBAR
  // ------------------------------------------------------------

  Widget _toolbar(double pad, bool narrow) {
    // Điện thoại: search 1 hàng, bộ lọc 1 hàng trải hết chiều ngang
    // (3 nút chia đều → dễ bấm bằng ngón tay, không lệch trái).
    if (Bp.isPhone(context)) {
      final items = _toolbarItems(searchWidth: double.infinity, expand: true);
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [items[0], const SizedBox(height: 8), items[1]],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: _toolbarItems(searchWidth: narrow ? double.infinity : 320),
      ),
    );
  }

  /// Search + segmented; dùng chung cho toolbar riêng và header (màn rộng).
  List<Widget> _toolbarItems({
    required double searchWidth,
    bool expand = false,
  }) {
    var nAll = 0, nOn = 0, nOff = 0;
    for (final w in all) {
      if (!_inDept(w) || !_matchQuery(w)) continue;
      nAll++;
      final s = _st(w);
      if (s.isReachable) nOn++;
      if (s.isOffline) nOff++;
    }

    return [
      SizedBox(
        key: _tk.search,
        width: searchWidth,
        child: _SearchField(
          controller: _searchCtrl,
          focusNode: _searchFocus,
          onChanged: _onSearchChanged,
        ),
      ),
      HolidayColors(
        child: _Segmented(
          key: _tk.filter,
          value: statusFilter,
          expand: expand,
          onChanged: (v) => setState(() => statusFilter = v),
          items: [
            (StatusFilter.all, 'All', nAll),
            (StatusFilter.online, 'Online', nOn),
            (StatusFilter.offline, 'Offline', nOff),
          ],
        ),
      ),
    ];
  }

  // ------------------------------------------------------------
  // OFFLINE BANNER
  // ------------------------------------------------------------

  Widget _offlineBanner(double pad) {
    final off = all.where((w) => _inDept(w) && _st(w).isOffline).toList();
    if (off.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.tone.bannerBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.tone.offBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                LucideIcons.circleAlert,
                size: 18,
                color: context.tone.offFg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${off.length} site offline: ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text: off
                          .map((w) => '${w.name} (${displayHost(w.url)})')
                          .join(', '),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: context.tone.bannerText,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // GRID
  // ------------------------------------------------------------

  Widget _body() {
    if (loading) {
      return _cardGrid(
        itemCount: 8,
        itemBuilder: (_, _) => const _SkeletonCard(),
      );
    }

    if (loadError != null && _remote.isEmpty) {
      return SliverToBoxAdapter(
        child: _EmptyState(
          icon: LucideIcons.wifiOff,
          title: 'Could not load websites',
          message: loadError!,
          action: FilledButton.icon(
            onPressed: _initialLoad,
            style: FilledButton.styleFrom(
              backgroundColor: context.dash.ink,
              foregroundColor: context.dash.onInk,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            icon: const Icon(LucideIcons.refreshCw, size: 16),
            label: const Text('Retry'),
          ),
        ),
      );
    }

    final data = filtered;
    if (data.isEmpty) {
      return SliverToBoxAdapter(
        child: _EmptyState(
          icon: LucideIcons.searchX,
          title: 'No websites match',
          message: store.running && statusFilter != StatusFilter.all
              ? 'Status check in progress…'
              : 'Try another department, filter or search.',
        ),
      );
    }

    // Nhóm theo phòng ban (data đã sort theo phòng ban).
    final groups = <String, List<Website>>{};
    for (final w in data) {
      groups.putIfAbsent(w.departmentName, () => []).add(w);
    }

    // Thứ tự card toàn cục (cho stagger).
    final order = {for (var i = 0; i < data.length; i++) data[i].id: i};

    // Card đầu tiên làm mẫu cho bước "Thẻ website" của hướng dẫn.
    Widget card(Website w) => _Entrance(
      key: w.id == data.first.id ? _tk.card : ValueKey('card-${w.id}'),
      index: order[w.id] ?? 0,
      enabled: _stagger,
      // Hover/animation trong 1 card không repaint cả grid.
      child: RepaintBoundary(
        child: WebsiteCard(
          website: w,
          status: store.of(w.url.trim()),
          meta: shots.of(w.url.trim()),
          showPreview: _showPreview,
          onOpen: () => _open(w),
          onOpenLive: () => _openLive(w),
          starred: _starred.contains(w.id),
          onToggleStar: () => _toggleStar(w),
          onEdit: auth.isAdmin ? () => _editSite(w) : null,
        ),
      ),
    );

    Widget header(String dept) => ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final inDept = all.where((w) => w.departmentName == dept);
        return _GroupHeader(
          name: dept.isEmpty ? 'Other' : dept,
          online: inDept.where((w) => _st(w).isReachable).length,
          offline: inDept.where((w) => _st(w).isOffline).length,
          total: inDept.length,
        );
      },
    );

    return _PackedGroups(
      groups: groups.entries.map((e) => (e.key, e.value)).toList(),
      cardBuilder: card,
      headerBuilder: header,
    );
  }

  /// grid-template-columns: repeat(auto-fill, minmax(270px, 1fr)); gap 14.
  /// Chia theo hàng để card có thể cao khác nhau (preview mở).
  Widget _cardGrid({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    const gap = 14.0;
    const minW = 270.0;
    return SliverLayoutBuilder(
      builder: (context, cons) {
        final cols = ((cons.crossAxisExtent + gap) / (minW + gap))
            .floor()
            .clamp(1, 99);
        final rows = (itemCount / cols).ceil();
        return SliverList.builder(
          itemCount: rows,
          itemBuilder: (context, r) => Padding(
            padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: gap),
                  Expanded(
                    child: r * cols + j < itemCount
                        ? itemBuilder(context, r * cols + j)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// PACKED GROUPS: nhóm nhỏ nằm cạnh nhau trên cùng 1 lưới cột
// ============================================================

/// Lưới auto-fill minmax(270px, 1fr), gap 14. Mỗi nhóm phòng ban là 1 khối
/// rộng đúng số card của nó (tối đa = số cột); các khối được xếp first-fit
/// vào hàng còn chỗ → nhóm 1–2 site không để trống cả hàng.
/// Cột card luôn thẳng hàng giữa các khối.
class _PackedGroups extends StatelessWidget {
  final List<(String, List<Website>)> groups;
  final Widget Function(Website) cardBuilder;
  final Widget Function(String dept) headerBuilder;

  const _PackedGroups({
    required this.groups,
    required this.cardBuilder,
    required this.headerBuilder,
  });

  /// Khoảng cách giữa card trong khung / giữa các khung.
  static const gap = 12.0;
  static const blockGap = 14.0;

  /// Lề trong khung (+1px viền).
  static const framePad = 11.0;
  static const minW = 260.0;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, cons) {
        final width = cons.crossAxisExtent;
        // 1 cột = 1 card + phần khung; khung span n = n cột + (n-1) blockGap.
        const overhead = framePad * 2 + 2;
        final cols = ((width + blockGap) / (minW + overhead + blockGap))
            .floor()
            .clamp(1, 99);
        final colW = (width - blockGap * (cols - 1)) / cols;

        // First-fit: đặt khối vào hàng đầu tiên còn đủ cột, giữ thứ tự phòng ban.
        final rows = <List<(String, List<Website>, int)>>[];
        final free = <int>[];
        for (final (dept, sites) in groups) {
          final span = sites.length.clamp(1, cols);
          var r = free.indexWhere((f) => f >= span);
          if (r < 0) {
            rows.add([]);
            free.add(cols);
            r = rows.length - 1;
          }
          rows[r].add((dept, sites, span));
          free[r] -= span;
        }

        return SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, r) => Padding(
            padding: EdgeInsets.only(
              bottom: r == rows.length - 1 ? 0 : blockGap,
            ),
            // Các khung trên cùng hàng CAO BẰNG NHAU (mép trên/dưới thẳng).
            // Card không còn AnimatedSize nên IntrinsicHeight an toàn; chỉ
            // chạy khi rebuild lưới (không chạy khi hover).
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (dept, sites, span)) in rows[r].indexed) ...[
                    if (i > 0) const SizedBox(width: blockGap),
                    SizedBox(
                      width: span * colW + (span - 1) * blockGap,
                      child: _block(
                        context,
                        dept,
                        sites,
                        span,
                        span * colW + (span - 1) * blockGap,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _block(
    BuildContext context,
    String dept,
    List<Website> sites,
    int span,
    double blockW,
  ) {
    final lines = (sites.length / span).ceil();
    // Trừ lề trong + viền 1px mỗi bên.
    final inner = blockW - framePad * 2 - 2;
    final cardW = (inner - gap * (span - 1)) / span;

    return ThemeTint(
      builder: (context, tint, child) => Container(
        padding: const EdgeInsets.fromLTRB(framePad, 9, framePad, framePad),
        decoration: BoxDecoration(
          // Không dùng màu phòng ban: viền chỉ ám nhẹ màu theme.
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tint.frame),
        ),
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 3, 9),
            child: headerBuilder(dept),
          ),
          if (lines == 1)
            // 1 hàng card (khung nằm chung hàng với khung khác): card giãn
            // hết chiều cao khung → card ở các khung cạnh nhau cũng bằng nhau.
            Expanded(child: _cardLine(sites, 0, span, cardW))
          else
            for (var l = 0; l < lines; l++)
              Padding(
                padding: EdgeInsets.only(bottom: l == lines - 1 ? 0 : gap),
                // Card trong cùng hàng cao bằng nhau.
                child: IntrinsicHeight(child: _cardLine(sites, l, span, cardW)),
              ),
        ],
      ),
    );
  }

  /// 1 hàng card, card giãn theo chiều cao hàng (ảnh preview bám đáy card).
  Widget _cardLine(List<Website> sites, int l, int span, double cardW) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var j = 0; j < span && l * span + j < sites.length; j++) ...[
        if (j > 0) const SizedBox(width: gap),
        SizedBox(width: cardW, child: cardBuilder(sites[l * span + j])),
      ],
    ],
  );
}

// ============================================================
// HEADER
// ============================================================

class _Header extends StatelessWidget {
  final int online;
  final int offline;
  final int total;
  final int? medianMs;
  final bool running;
  final DateTime? lastRun;
  final ValueListenable<bool> coolingDown;
  final Animation<double> spin;
  final VoidCallback onRefresh;

  /// Search + filter đặt cùng hàng (màn rộng). null → toolbar riêng bên dưới.
  final Widget? tools;

  final bool showPreview;
  final VoidCallback onTogglePreview;

  final _TourKeys tourKeys;
  final VoidCallback onHelp;

  /// Nút "Thêm website" + avatar/đăng nhập ở góc phải (null = màn hẹp, nằm
  /// ở thanh trên cùng).
  final Widget? actions;

  const _Header({
    required this.tourKeys,
    required this.onHelp,
    this.actions,
    this.tools,
    required this.showPreview,
    required this.onTogglePreview,
    required this.online,
    required this.offline,
    required this.total,
    required this.medianMs,
    required this.running,
    required this.lastRun,
    required this.coolingDown,
    required this.spin,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    final updated = running
        ? 'đang kiểm tra…'
        : (lastRun != null ? 'cập nhật lúc ${hms(lastRun!)}' : 'chưa kiểm tra');
    // medianMs = độ trễ trung vị của các site online, hiển thị dạng dễ hiểu
    // "phản hồi ~X ms"; giải thích chi tiết ở tooltip.
    final rest = [
      if (medianMs != null) 'phản hồi ~$medianMs ms',
      updated,
    ].join(' · ');
    final tip = [
      '$online/$total site đang hoạt động'
          '${offline > 0 ? ', $offline site không truy cập được' : ''}.',
      if (medianMs != null)
        'Phản hồi ~$medianMs ms: thời gian một site thường mất để trả lời '
            '(một nửa số site nhanh hơn, một nửa chậm hơn). Càng nhỏ càng nhanh.',
      'Tự kiểm tra lại mỗi 60 giây.',
    ].join('\n');

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: ThemeTint(
                      builder: (context, tint, _) => Text(
                        'Website Dashboard',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: displayText(
                          size: Bp.isTiny(context) ? 18 : 21,
                          weight: FontWeight.w700,
                          color: tint.title,
                          letterSpacing: -.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Chip ngày lễ (ngày thường → không chiếm chỗ).
                  HolidayBadge(compact: Bp.isTiny(context)),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                key: tourKeys.status,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: offline > 0 ? t.dotBad : t.dotOk,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Tooltip(
                      message: tip,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$online/$total online',
                              style: TextStyle(
                                color: c.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(text: ' · $rest'),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.muted,
                          fontSize: 13,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (tools != null) ...[const SizedBox(width: 12), tools!],
        const SizedBox(width: 8),
        // Cụm icon "xem": hướng dẫn · preview · lịch · theme · refresh (1 viền
        // chung).
        _ToolGroup(
          children: [
            _GroupIcon(
              key: tourKeys.help,
              tooltip: 'Hướng dẫn sử dụng (?)',
              onTap: onHelp,
              child: const Icon(LucideIcons.circleHelp),
            ),
            _GroupIcon(
              key: tourKeys.preview,
              tooltip: showPreview
                  ? 'Ẩn preview tất cả site'
                  : 'Hiện preview tất cả site',
              active: showPreview,
              onTap: onTogglePreview,
              child: Icon(
                showPreview ? LucideIcons.image : LucideIcons.imageOff,
              ),
            ),
            _CalendarButton(key: tourKeys.calendar),
            _ThemeToggle(key: tourKeys.theme),
            ValueListenableBuilder<bool>(
              key: tourKeys.refresh,
              valueListenable: coolingDown,
              builder: (_, cooling, _) => _RefreshButton(
                spin: spin,
                running: running,
                coolingDown: cooling,
                onTap: onRefresh,
              ),
            ),
          ],
        ),
        if (actions != null) ...[
          // Vách ngăn mảnh: nhóm "xem" (trái) ↔ nhóm "hành động" (phải).
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: c.border,
          ),
          actions!,
        ],
      ],
    );
  }
}

/// Nút chính duy nhất ở header: nền ink (đen ở Light / trắng ở Dark).
class _UploadButton extends StatelessWidget {
  final bool compact;
  final VoidCallback onTap;
  const _UploadButton({super.key, required this.compact, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Tooltip(
      message: 'Thêm website lên dashboard',
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.onInk,
          overlayColor: c.onInk,
          minimumSize: const Size(38, 38),
          fixedSize: compact ? const Size(38, 38) : null,
          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.plus, size: 17),
            if (!compact) ...[
              const SizedBox(width: 6),
              const Text('Thêm website'),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cụm nút icon chung 1 viền (cao 38px, bằng ô search / bộ lọc).
class _ToolGroup extends StatelessWidget {
  final List<Widget> children;
  const _ToolGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// 1 nút icon trong [_ToolGroup] (32×32, không viền riêng).
/// [active] = đang bật → nền xám nhạt + icon đậm. [onTap] null = disabled.
class _GroupIcon extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;
  final Color? color;

  const _GroupIcon({
    super.key,
    required this.child,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final fg = onTap == null ? c.faint : (color ?? (active ? c.text : c.muted));
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? c.surface2 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: c.surface2,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(size: 17, color: fg),
                child: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.fast),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khung popover chung của các nút ở header (chủ đề màu, lịch làm việc).
MenuStyle _popoverStyle(BuildContext context) {
  final c = context.dash;
  return MenuStyle(
    backgroundColor: WidgetStatePropertyAll(c.surface),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(14),
    shadowColor: WidgetStatePropertyAll(
      Colors.black.withValues(alpha: context.isDark ? .6 : .18),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.border),
      ),
    ),
  );
}

/// Nút lịch làm việc: icon là tờ lịch ghi ngày hôm nay; bấm → popover tháng.
/// Header dựng lại sau mỗi lần kiểm tra site (60s) → qua nửa đêm số tự đổi.
class _CalendarButton extends StatefulWidget {
  const _CalendarButton({super.key});

  @override
  State<_CalendarButton> createState() => _CalendarButtonState();
}

class _CalendarButtonState extends State<_CalendarButton> {
  final _menu = MenuController();
  late DateTime _today = dateOnly(DateTime.now());

  /// Dashboard hay mở qua đêm → sang ngày mới thì đổi số trên icon + ô hôm nay.
  late final _dayCheck = Timer.periodic(const Duration(minutes: 1), (_) {
    final now = dateOnly(DateTime.now());
    if (now != _today) setState(() => _today = now);
  });

  @override
  void initState() {
    super.initState();
    _dayCheck;
  }

  @override
  void dispose() {
    _dayCheck.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 8),
      style: _popoverStyle(context),
      menuChildren: [
        WorkCalendarPopover(
          key: ValueKey(today),
          onOpenYear: () {
            _menu.close();
            showWorkYearDialog(this.context);
          },
        ),
      ],
      builder: (context, menu, _) => _GroupIcon(
        tooltip: workCalendarTooltip(today),
        active: menu.isOpen,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        child: WorkCalendarIcon(today: today),
      ),
    );
  }
}

/// Nút "Giao diện": mở popover chọn Sáng/Tối + chủ đề màu (gộp 1 nút cho gọn).
/// Chấm nhỏ góc icon = màu nhấn của chủ đề đang dùng.
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 8),
      style: _popoverStyle(context),
      menuChildren: const [ThemePanel()],
      builder: (context, menu, _) => _GroupIcon(
        tooltip: 'Giao diện: Sáng/Tối & chủ đề màu',
        color: c.text,
        active: menu.isOpen,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(LucideIcons.palette),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.brand,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: menu.isOpen ? c.surface2 : c.surface,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Refresh: chụp lại ảnh + kiểm tra lại mọi site. Chỉ icon; đang chạy thì xoay.
class _RefreshButton extends StatelessWidget {
  final Animation<double> spin;
  final bool running;
  final bool coolingDown;
  final VoidCallback onTap;

  const _RefreshButton({
    required this.spin,
    required this.running,
    required this.coolingDown,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = running || coolingDown;
    final tip = running
        ? 'Đang kiểm tra…'
        : coolingDown
        ? 'Vừa làm mới — đợi vài giây'
        : 'Refresh: chụp lại ảnh & kiểm tra lại tất cả site';
    return _GroupIcon(
      tooltip: tip,
      color: context.dash.text,
      onTap: disabled ? null : onTap,
      child: RotationTransition(
        turns: spin,
        child: const Icon(LucideIcons.refreshCw),
      ),
    );
  }
}

// ============================================================
// GROUP HEADER (mỗi phòng ban)
// ============================================================

/// `KVH  ● 3/3` — chấm xanh nếu tất cả online, đỏ nếu có site offline.
class _GroupHeader extends StatelessWidget {
  final String name;
  final int online;
  final int offline;
  final int total;

  const _GroupHeader({
    required this.name,
    required this.online,
    required this.offline,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    return Row(
      children: [
        // Tên phòng ban dài + khung hẹp (điện thoại) → cắt "…" thay vì tràn.
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayText(
              size: 15,
              weight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: offline > 0
              ? '$online/$total online · $offline offline'
              : '$online/$total online',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: offline > 0 ? t.dotBad : t.dotOk,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$online/$total',
                style: TextStyle(
                  color: c.muted,
                  fontSize: 12.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FAV SLOT — kéo thả đổi thứ tự Frequently visited
// ============================================================

/// 1 ô trong Frequently visited: nhận thả (DragTarget); chỉ tay nắm ⠿ (cạnh trái)
/// card mới kéo được (Draggable).
/// - Giữ ⠿ rồi kéo: card bay theo chuột (bóng đổ), ô gốc mờ đi.
/// - Rê qua ô khác: ô đó hiện viền đậm → biết sẽ thả vào đâu.
/// - Phần còn lại của card bấm bình thường (mở site, nút sao/sửa/copy).
class _FavSlot extends StatefulWidget {
  final int id;
  final double width;

  /// Dựng card với tay nắm [handle] (null = card tĩnh, dùng làm bóng kéo).
  final Widget Function(Widget? handle) cardBuilder;
  final ValueChanged<int> onDrop;

  const _FavSlot({
    required this.id,
    required this.width,
    required this.cardBuilder,
    required this.onDrop,
  });

  @override
  State<_FavSlot> createState() => _FavSlotState();
}

class _FavSlotState extends State<_FavSlot> {
  bool _dragging = false;

  void _setDragging(bool v) {
    if (mounted && _dragging != v) setState(() => _dragging = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final id = widget.id;

    final handle = Draggable<int>(
      data: id,
      maxSimultaneousDrags: 1,
      // Card bay theo chuột: cùng cỡ, có bóng, hơi trong suốt.
      feedback: Material(
        color: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: .94,
          child: SizedBox(
            width: widget.width,
            child: IntrinsicHeight(
              child: widget.cardBuilder(const MoveHandleIcon()),
            ),
          ),
        ),
      ),
      onDragStarted: () => _setDragging(true),
      onDragEnd: (_) => _setDragging(false),
      child: const MoveHandleIcon(),
    );
    final card = widget.cardBuilder(handle);

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != id,
      onAcceptWithDetails: (d) => widget.onDrop(d.data),
      builder: (context, candidates, _) {
        final over = candidates.isNotEmpty;
        return Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: _dragging ? .3 : 1, child: card),
            // Viền chỉ chỗ thả.
            if (over)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.text, width: 2),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ============================================================
// SEARCH / SEGMENTED
// ============================================================

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  OutlineInputBorder _border(Color color, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: w),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          controller.clear();
          onChanged('');
          focusNode.unfocus();
        },
      },
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          style: TextStyle(color: c.text, fontSize: 13.5),
          cursorColor: c.text,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.surface,
            hintText: 'Search name, URL, department',
            hintStyle: TextStyle(color: c.muted, fontSize: 13.5),
            prefixIcon: Icon(LucideIcons.search, size: 18, color: c.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 38),
            suffixIcon: value.text.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '/',
                        style: TextStyle(color: c.muted, fontSize: 11.5),
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: 'Clear',
                    icon: Icon(LucideIcons.x, size: 16, color: c.muted),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 9),
            enabledBorder: _border(c.border),
            focusedBorder: _border(c.faint, 1.2),
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  final StatusFilter value;
  final ValueChanged<StatusFilter> onChanged;
  final List<(StatusFilter, String, int)> items;

  /// true = trải hết chiều ngang, các nút chia đều (điện thoại).
  final bool expand;

  const _Segmented({
    super.key,
    required this.value,
    required this.onChanged,
    required this.items,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final d = Motion.of(context, Motion.fast);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (key, label, count) in items)
            _wrap(
              Semantics(
                selected: key == value,
                button: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onChanged(key),
                    borderRadius: BorderRadius.circular(7),
                    child: AnimatedContainer(
                      duration: d,
                      curve: Motion.curve,
                      padding: EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: expand ? 8 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: key == value ? c.ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              color: key == value ? c.onInk : c.text,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$count',
                            style: TextStyle(
                              color: key == value
                                  ? c.onInk.withValues(alpha: .7)
                                  : (key == StatusFilter.offline && count > 0
                                        ? context.tone.offFg
                                        : c.muted),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _wrap(Widget child) => expand ? Expanded(child: child) : child;
}

// ============================================================
// ENTRANCE (stagger 1 lần)
// ============================================================

class _Entrance extends StatefulWidget {
  final int index;
  final bool enabled;
  final Widget child;

  const _Entrance({
    super.key,
    required this.index,
    required this.enabled,
    required this.child,
  });

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance> {
  late bool _shown = !widget.enabled;

  @override
  void initState() {
    super.initState();
    if (!_shown) {
      final delay = Duration(milliseconds: 40 * widget.index.clamp(0, 16));
      Future.delayed(delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return widget.child;
    final d = Motion.of(context, const Duration(milliseconds: 320));
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: d,
      curve: Motion.curve,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, .04),
        duration: d,
        curve: Motion.curve,
        child: widget.child,
      ),
    );
  }
}

// ============================================================
// DEPT EXAMPLE — hình minh hoạ phòng ban trong hướng dẫn
// ============================================================

enum _DeptExampleMode { row, rail, chip }

/// Phòng "KVH" mẫu: 5 site, 2 site offline — vẽ giống hệt sidebar thật
/// theo kiểu đang hiển thị (hàng mở rộng / ô thu gọn / chip màn hẹp).
class _DeptExample extends StatelessWidget {
  final _DeptExampleMode mode;
  const _DeptExample({required this.mode});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;

    Widget pill(String text, Color fg, Color bg, {IconData? icon}) => Container(
      constraints: const BoxConstraints(minWidth: 24),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 2),
          ],
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ],
      ),
    );

    Widget arrow(String label, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.arrowUp, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    switch (mode) {
      case _DeptExampleMode.row:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surface2,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      'KVH',
                      style: displayText(
                        size: 10,
                        weight: FontWeight.w700,
                        color: c.textSoft,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'KVH',
                      style: TextStyle(
                        color: c.textSoft,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  pill('2', t.offFg, t.offBg, icon: LucideIcons.wifiOff),
                  const SizedBox(width: 4),
                  pill('5', c.muted, c.surface2),
                  const SizedBox(width: 6),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Spacer(),
                arrow('2 site lỗi', t.offFg),
                const SizedBox(width: 10),
                arrow('tổng 5 site', c.muted),
                const SizedBox(width: 2),
              ],
            ),
          ],
        );

      case _DeptExampleMode.rail:
        return Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.surface2,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'KVH',
                    style: displayText(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: c.textSoft,
                    ),
                  ),
                ),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 15),
                    height: 15,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.offFg,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: c.bg, width: 1.5),
                    ),
                    child: const Text(
                      '2',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Icon(LucideIcons.arrowLeft, size: 12, color: t.offFg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Phòng KVH có 2 site lỗi',
                style: TextStyle(
                  color: t.offFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );

      case _DeptExampleMode.chip:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'KVH',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('5', style: TextStyle(color: c.muted, fontSize: 12)),
                  const SizedBox(width: 6),
                  Icon(LucideIcons.wifiOff, size: 11, color: t.offFg),
                  const SizedBox(width: 2),
                  Text(
                    '2',
                    style: TextStyle(
                      color: t.offFg,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Số xám 5 = tổng site · số đỏ 2 = site đang lỗi',
              style: TextStyle(color: c.muted, fontSize: 11.5),
            ),
          ],
        );
    }
  }
}

// ============================================================
// SKELETON / EMPTY
// ============================================================

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    Widget bar(double w, double h, [double r = 4]) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(r),
      ),
    );

    // Không đặt chiều cao cố định → tự cao theo nội dung, không thể overflow
    // dù đổi cỡ icon / font.
    // Cùng hình dạng card: ảnh 16:9 + hàng icon · tên · địa chỉ.
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Row(
              children: [
                bar(44, 44, 11),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(120, 11),
                    const SizedBox(height: 7),
                    bar(150, 9),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: ScreenFrame(child: Shimmer()),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: c.muted),
          const SizedBox(height: 12),
          Text(title, style: displayText(size: 16, color: c.text)),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.muted, fontSize: 13),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
