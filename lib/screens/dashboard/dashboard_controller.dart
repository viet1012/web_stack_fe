import 'dart:async';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';

import '../../holiday/holiday_quality.dart';
import '../../models/website.dart';
import '../../services/auth_store.dart';
import '../../services/screenshot_store.dart';
import '../../services/status_store.dart';
import '../../services/submission_store.dart';
import '../../services/visit_store.dart';
import '../../services/website_service.dart';
import '../../widgets/site_icons.dart' show SiteIcon;
import 'dashboard_data.dart';

/// Dữ liệu của dashboard: danh sách site từ BE + trạng thái ([store]), ảnh
/// chụp ([shots]) và lượt mở ([visits]).
///
/// - Tự kiểm tra lại mỗi [refreshInterval]; tab ẩn thì tạm dừng, quay lại mà
///   đã quá hạn thì kiểm tra ngay.
/// - Đăng nhập / đăng xuất, thêm / duyệt / xoá site → tải lại danh sách (quyền
///   xem thay đổi). Site mới xuất hiện → lấy ảnh chụp ngay.
/// - [notifyListeners] khi danh sách / trạng thái tải / tài khoản đổi.
///   Trạng thái từng site thì nghe trực tiếp [store].
class DashboardController extends ChangeNotifier {
  DashboardController() {
    _lastAccount = auth.user?.username;
    _lastAdmin = auth.user?.isAdmin;
    auth.addListener(_onAccountChanged);
    submissions.changes.addListener(reloadSites);

    _visibilitySub = html.document.onVisibilityChange.listen((_) {
      if (html.document.hidden == true) return;
      HolidayQuality.settle();
      final last = store.lastRun;
      if (last == null || DateTime.now().difference(last) >= refreshInterval) {
        refresh(manual: false);
      }
    });
    _refreshTimer = Timer.periodic(refreshInterval, (_) {
      if (html.document.hidden != true) refresh(manual: false);
    });
  }

  static const refreshInterval = Duration(seconds: 60);

  /// Sau khi bấm Refresh: khoá nút 10s (tránh spam chụp lại).
  static const refreshCooldown = Duration(seconds: 10);

  final store = StatusStore();
  final shots = ScreenshotStore();
  final visits = VisitStore()..load();

  /// Site hiển thị = GET /api/websites. BE đã lọc theo người xem: site hệ
  /// thống + site người dùng đã duyệt (Public) + Private của mình (admin: hết).
  List<Website> get sites => _sites;
  List<Website> _sites = [];

  /// Tăng mỗi khi [sites] đổi (làm khoá cache cho danh sách đã lọc).
  int get listVersion => _listVersion;
  int _listVersion = 0;

  bool get loading => _loading;
  bool _loading = true;

  /// Lỗi lần tải đầu (null = không lỗi).
  String? get loadError => _loadError;
  String? _loadError;

  /// Gọi sau mỗi lần [initialLoad] thành công (để mở hướng dẫn, tắt hiệu ứng
  /// xuất hiện…).
  VoidCallback? onInitialLoad;

  final ValueNotifier<bool> coolingDown = ValueNotifier(false);

  Timer? _refreshTimer;
  Timer? _cooldownTimer;
  StreamSubscription<html.Event>? _visibilitySub;
  bool _fetching = false;
  bool _disposed = false;
  String? _lastAccount;
  bool? _lastAdmin;

  /// Site cần ảnh chụp tự động = mọi site KHÔNG có ảnh xem trước tự tải lên.
  List<String> get _shotUrls => [
    for (final w in _sites)
      if (w.previewImage == null) w.url.trim(),
  ];

  Set<String> get _urls => _sites.map((e) => e.url.trim()).toSet();

  void _setSites(List<Website> data) {
    _sites = [...data];
    _listVersion++;
  }

  // ============================================================
  // LOAD / REFRESH
  // ============================================================

  Future<void> initialLoad() async {
    _loading = true;
    _loadError = null;
    notifyListeners();

    await store.loadLastSeen();

    try {
      final data = await WebsiteService.fetchWebsites();
      if (_disposed) return;
      _setSites(data);
      _loading = false;
      notifyListeners();
      onInitialLoad?.call();

      store.refreshAll(_sites);
      shots.fetchAll(_shotUrls);
    } catch (e) {
      debugPrint('[INITIAL LOAD ERROR] $e');
      if (_disposed) return;
      _loading = false;
      _loadError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  /// manual = true: POST /api/screenshot/refresh (tất cả) + check-status lại,
  ///   hiện "Checking…" cho mọi card, khoá nút 10s.
  /// auto (60s): chỉ check-status, giữ trạng thái cũ, cập nhật tại chỗ.
  Future<void> refresh({bool manual = true}) async {
    if (_disposed || _fetching || store.running) return;
    if (manual && coolingDown.value) return;
    if (_loadError != null && _sites.isEmpty) return initialLoad();

    if (manual) {
      coolingDown.value = true;
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer(refreshCooldown, () {
        if (!_disposed) coolingDown.value = false;
      });
    }

    var listChanged = false;
    _fetching = true;
    try {
      final data = await WebsiteService.fetchWebsites();
      if (_disposed) return;
      if (!sameWebsiteList(_sites, data)) {
        listChanged = true;
        _setSites(data);
        notifyListeners();
        store.retain(_urls);
        shots.retain(_urls);
      }
    } catch (e) {
      debugPrint('[REFRESH ERROR] $e');
    } finally {
      _fetching = false;
    }

    if (_disposed) return;
    final urls = _shotUrls;
    if (manual) {
      // POST /screenshot/refresh xong (BE đã quên "không có icon") → tải lại icon.
      shots.refreshAll(urls).whenComplete(SiteIcon.forgetMissing);
    } else if (listChanged) {
      shots.fetchAll(urls);
    }
    await store.refreshAll(_sites, markChecking: manual);
  }

  /// Tải lại danh sách (quyền xem đổi). Site mới → lấy ảnh chụp + kiểm tra.
  Future<void> reloadSites() async {
    if (_disposed || _loading) return;
    try {
      final data = await WebsiteService.fetchWebsites();
      if (_disposed || sameWebsiteList(_sites, data)) return;
      final before = _urls;
      _setSites(data);
      notifyListeners();
      final keep = _urls;
      store.retain(keep);
      shots.retain(keep);
      final fresh = _sites
          .where((w) => !before.contains(w.url.trim()))
          .toList();
      for (final w in fresh) {
        if (w.previewImage == null) shots.fetchOne(w.url.trim());
      }
      if (fresh.isNotEmpty) store.refreshAll(_sites);
    } catch (e) {
      debugPrint('[RELOAD SITES ERROR] $e');
    }
  }

  void _onAccountChanged() {
    final u = auth.user;
    if (u?.username == _lastAccount && u?.isAdmin == _lastAdmin) return;
    _lastAccount = u?.username;
    _lastAdmin = u?.isAdmin;
    // Đổi quyền → ẩn/hiện nút Sửa trên card (kể cả khi danh sách site không
    // đổi nên reloadSites không báo).
    notifyListeners();
    reloadSites();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    _cooldownTimer?.cancel();
    _visibilitySub?.cancel();
    auth.removeListener(_onAccountChanged);
    submissions.changes.removeListener(reloadSites);
    store.dispose();
    shots.dispose();
    visits.dispose();
    coolingDown.dispose();
    super.dispose();
  }
}
