import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../holiday/holiday_decor.dart';
import '../../models/submission.dart';
import '../../models/website.dart';
import '../../services/auth_store.dart';
import '../../services/status_store.dart';
import '../../services/submission_store.dart';
import '../../theme/dash_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/account_button.dart';
import '../../widgets/dash_ui.dart' show openWebsite;
import '../../widgets/form_ui.dart' show showSidePanel;
import '../../widgets/login_dialog.dart';
import '../../widgets/my_sites_panel.dart';
import '../../widgets/onboarding_tour.dart';
import '../../widgets/preview_dialog.dart';
import '../../widgets/review_panel.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/upload_dialog.dart';
import '../../widgets/website_card.dart';
import 'dashboard_controller.dart';
import 'dashboard_data.dart';
import 'dashboard_prefs.dart';
import 'dashboard_tour.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/favorites_section.dart';
import 'widgets/filter_bar.dart';
import 'widgets/header_buttons.dart' show UploadButton;
import 'widgets/offline_banner.dart';
import 'widgets/placeholders.dart';
import 'widgets/site_groups.dart';

/// Màn hình chính: sidebar phòng ban · header · Favorites · bộ lọc · lưới
/// site theo phòng ban.
///
/// - Dữ liệu + tự làm mới: [DashboardController].
/// - Lựa chọn hiển thị nhớ trong localStorage: [DashboardPrefs].
/// - Lọc / sắp / thống kê: hàm thuần trong `dashboard_data.dart`.
/// - Widget con: thư mục `widgets/`.
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  final _data = DashboardController();
  final _prefs = DashboardPrefs();
  final _tk = TourKeys();

  SiteFilter _filter = const SiteFilter();

  /// Card hiện dần lần lượt — chỉ lần tải đầu.
  bool _stagger = true;
  bool _touring = false;

  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'search');
  Timer? _searchDebounce;

  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  StatusStore get _store => _data.store;
  List<Website> get _sites => _data.sites;
  SiteStatus _st(Website w) => _store.get(w.url.trim());

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();
    _data
      ..addListener(_onDataChanged)
      ..onInitialLoad = _onInitialLoad;
    _store.addListener(_onStoreChanged);
    _store.runVersion.addListener(_onRunFinished);
    HardwareKeyboard.instance.addHandler(_onKey);
    _data.initialLoad();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _store.removeListener(_onStoreChanged);
    _store.runVersion.removeListener(_onRunFinished);
    _data.dispose();
    _spin.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  void _onInitialLoad() {
    // Tắt stagger sau lần hiển thị đầu.
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _stagger = false;
    });
    // Lần đầu vào trang → tự mở hướng dẫn (sau khi card đã hiện xong).
    if (!OnboardingTour.seen) {
      Future.delayed(const Duration(milliseconds: 1600), _startTour);
    }
  }

  /// Icon Refresh xoay trong lúc đang kiểm tra.
  void _onStoreChanged() {
    if (_store.running && !_spin.isAnimating && !Motion.reduced(context)) {
      _spin.repeat();
    } else if (!_store.running && _spin.isAnimating) {
      _spin.stop();
      _spin.value = 0;
    }
  }

  /// Card tự update tại chỗ (chấm online, độ trễ…). Chỉ dựng lại cả lưới khi
  /// có site ĐỔI online ↔ offline (thứ tự offline-lên-đầu / bộ lọc thay đổi)
  /// → check định kỳ 60s không làm lưới "reload" khi không có gì đổi.
  String? _statusSig;

  void _onRunFinished() {
    if (!mounted) return;
    final sig = statusSignature(_sites, _st);
    if (sig == _statusSig) return;
    _statusSig = sig;
    setState(() {});
  }

  // ============================================================
  // KEYBOARD
  // ============================================================

  bool get _isTopRoute => ModalRoute.of(context)?.isCurrent ?? true;

  /// Ctrl/⌘+B: đóng/mở sidebar · `?`: hướng dẫn · `/`: nhảy vào ô tìm kiếm.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    // Hoạt động cả khi đang gõ search.
    final kb = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyB &&
        (kb.isControlPressed || kb.isMetaPressed) &&
        !kb.isShiftPressed &&
        !kb.isAltPressed) {
      if (!_isTopRoute) return false;
      if (MediaQuery.sizeOf(context).width < 900) return false; // màn hẹp
      _toggleSidebar();
      return true;
    }

    // "?" (Shift + /) — trừ khi đang gõ trong ô tìm kiếm.
    if (event.character == '?') {
      if (_searchFocus.hasFocus || !_isTopRoute) return false;
      _startTour();
      return true;
    }

    if (event.character != '/' &&
        event.logicalKey != LogicalKeyboardKey.slash) {
      return false;
    }
    if (_searchFocus.hasFocus || !_isTopRoute) return false;
    _searchFocus.requestFocus();
    _searchCtrl.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchCtrl.text.length,
    );
    return true;
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  Future<void> _startTour() async {
    if (!mounted || _touring || !_isTopRoute) return;
    _touring = true;
    try {
      await OnboardingTour.show(
        context,
        dashboardTourSteps(
          _tk,
          narrow: MediaQuery.sizeOf(context).width < 900,
          sidebarCollapsed: _prefs.sidebarCollapsed,
        ),
      );
    } finally {
      _touring = false;
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(
        () => _filter = _filter.copyWith(query: value.trim().toLowerCase()),
      );
    });
  }

  void _selectDept(String dept) {
    if (dept == _filter.department) return;
    setState(() => _filter = _filter.copyWith(department: dept));
  }

  void _setStatusFilter(StatusFilter v) =>
      setState(() => _filter = _filter.copyWith(status: v));

  void _toggleSidebar() => setState(_prefs.toggleSidebar);
  void _togglePreview() => setState(_prefs.togglePreview);
  void _toggleStar(Website w) => setState(() => _prefs.toggleStar(w));

  void _moveFavorite(List<Website> shown, int dragId, int targetId) {
    if (_prefs.moveFavorite(shown, dragId, targetId)) setState(() {});
  }

  void _open(Website w) {
    openWebsite(w);
    _data.visits.record(w.id);
  }

  void _openLive(Website w) => showPreviewDialog(
    context,
    website: w,
    status: _store.of(w.url.trim()),
    onRecapture: () => _data.shots.refreshOne(w.url.trim()),
  );

  // Thêm website / tài khoản (xem services/submission_store.dart).

  Future<void> _upload({Submission? edit}) async {
    final ok = await ensureLoggedIn(
      context,
      reason: 'Đăng nhập để thêm website lên dashboard.',
    );
    if (!ok || !mounted) return;
    await showUploadDialog(
      context,
      departments: formDepartments(_sites),
      systemSites: _sites,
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
      departments: formDepartments(_sites),
      systemSites: _sites,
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
  // DERIVED DATA
  // ============================================================

  Object? _memoKey;
  List<Website> _memo = const [];

  /// Site của lưới (đã lọc + sắp), tính lại khi danh sách / bộ lọc / kết quả
  /// kiểm tra đổi.
  List<Website> get _filtered {
    final key = (_data.listVersion, _filter, _store.runVersion.value);
    if (key == _memoKey) return _memo;
    _memoKey = key;
    return _memo = filterAndSort(_sites, _filter, _st);
  }

  int _count(bool Function(SiteStatus s) test) =>
      _sites.where((w) => test(_st(w))).length;

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < Bp.tablet;
    final pad = width < Bp.tiny ? 12.0 : (width < Bp.phone ? 16.0 : 24.0);
    final sideW = narrow
        ? 0.0
        : (_prefs.sidebarCollapsed ? Sidebar.railWidth : Sidebar.wideWidth);
    // Đủ chỗ (sidebar + tiêu đề + search 240 + filter + nút + Thêm website &
    // tài khoản ~290px) → search + filter gom lên hàng tiêu đề.
    final inlineTools = width - sideW >= 1142;
    // Vùng nội dung hẹp: Thêm website / Đăng nhập chỉ còn icon.
    final compactActions = width - sideW < 1000;

    final scroll = CustomScrollView(
      slivers: [
        if (narrow)
          SliverToBoxAdapter(
            child: _sidebar(
              compact: true,
              actions: _actions(compact: width < Bp.phone),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, narrow ? 12 : 16, pad, 0),
            child: _onStatus(
              () => _header(
                inlineTools: inlineTools,
                actions: narrow ? null : _actions(compact: compactActions),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _onStatus(() => _favorites(pad))),
        // Toolbar riêng khi không gom được vào header.
        if (!inlineTools)
          SliverToBoxAdapter(child: _onStatus(() => _toolbar(pad, narrow))),
        SliverToBoxAdapter(
          child: _onStatus(
            () => OfflineBanner(
              sites: _sites
                  .where((w) => _filter.inDept(w) && _st(w).isOffline)
                  .toList(),
              padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 12, pad, pad),
          sliver: _grid(),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: context.dash.bg,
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
                  child: _sidebar(compact: false),
                ),
              ],
            ),
    );
  }

  /// Dựng lại mỗi khi trạng thái site đổi.
  Widget _onStatus(Widget Function() builder) =>
      ListenableBuilder(listenable: _store, builder: (_, _) => builder());

  /// Thêm website + tài khoản: màn rộng ở header, màn hẹp ở thanh trên cùng
  /// (cạnh logo) để tiêu đề không bị bóp.
  Widget _actions({required bool compact}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      UploadButton(key: _tk.upload, compact: compact, onTap: _upload),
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

  Widget _sidebar({required bool compact, Widget? actions}) =>
      ListenableBuilder(
        key: _tk.sidebar,
        listenable: _store,
        builder: (context, _) => HolidayColors(
          child: Sidebar(
            departments: deptHealth(_sites, _store),
            selected: _filter.department,
            online: _count((s) => s.isReachable),
            total: _sites.length,
            compact: compact,
            collapsed: _prefs.sidebarCollapsed,
            onToggleCollapsed: _toggleSidebar,
            onSelect: _selectDept,
            actions: actions,
          ),
        ),
      );

  Widget _header({required bool inlineTools, Widget? actions}) =>
      DashboardHeader(
        summary: (
          online: _count((s) => s.isReachable),
          offline: _count((s) => s.isOffline),
          total: _sites.length,
          medianMs: medianLatency(_sites, _st),
          running: _store.running,
          lastRun: _store.lastRun,
        ),
        tourKeys: _tk,
        onHelp: _startTour,
        showPreview: _prefs.showPreview,
        onTogglePreview: _togglePreview,
        coolingDown: _data.coolingDown,
        spin: _spin,
        onRefresh: () => _data.refresh(manual: true),
        tools: inlineTools
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, t) in _filterItems(
                    searchWidth: 240,
                  ).indexed) ...[if (i > 0) const SizedBox(width: 10), t],
                ],
              )
            : null,
        actions: actions,
      );

  Widget _favorites(double pad) {
    final items = _prefs.favorites(_sites);
    return FavoritesSection(
      frameKey: _tk.frequent,
      padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
      sites: items,
      onMove: (dragId, targetId) => _moveFavorite(items, dragId, targetId),
      // Giữ icon ⠿ ở cạnh trái rồi kéo thả để đổi thứ tự.
      cardBuilder: (w, handle) =>
          _siteCard(w, key: ValueKey('freq-${w.id}'), moveHandle: handle),
    );
  }

  Widget _toolbar(double pad, bool narrow) {
    final padding = EdgeInsets.fromLTRB(pad, 14, pad, 0);
    // Điện thoại: search 1 hàng, bộ lọc 1 hàng trải hết chiều ngang
    // (3 nút chia đều → dễ bấm bằng ngón tay, không lệch trái).
    if (Bp.isPhone(context)) {
      final items = _filterItems(searchWidth: double.infinity, expand: true);
      return Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [items[0], const SizedBox(height: 8), items[1]],
        ),
      );
    }
    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: _filterItems(searchWidth: narrow ? double.infinity : 320),
      ),
    );
  }

  /// [ô tìm kiếm, bộ lọc trạng thái]; dùng chung cho toolbar riêng và header.
  List<Widget> _filterItems({
    required double searchWidth,
    bool expand = false,
  }) => [
    SizedBox(
      key: _tk.search,
      width: searchWidth,
      child: SearchField(
        controller: _searchCtrl,
        focusNode: _searchFocus,
        onChanged: _onSearchChanged,
      ),
    ),
    HolidayColors(
      child: StatusSegmented(
        key: _tk.filter,
        value: _filter.status,
        expand: expand,
        onChanged: _setStatusFilter,
        counts: countByStatus(_sites, _filter, _st),
      ),
    ),
  ];

  /// Card 1 site (dùng chung cho lưới và Favorites).
  Widget _siteCard(Website w, {Key? key, Widget? moveHandle}) =>
      // Hover/animation trong 1 card không repaint cả lưới.
      RepaintBoundary(
        child: WebsiteCard(
          key: key,
          website: w,
          status: _store.of(w.url.trim()),
          meta: _data.shots.of(w.url.trim()),
          showPreview: _prefs.showPreview,
          onOpen: () => _open(w),
          onOpenLive: () => _openLive(w),
          starred: _prefs.isStarred(w),
          onToggleStar: () => _toggleStar(w),
          onEdit: auth.isAdmin ? () => _editSite(w) : null,
          moveHandle: moveHandle,
        ),
      );

  /// Lưới site theo phòng ban (sliver), hoặc khung xương / thông báo trống.
  Widget _grid() {
    if (_data.loading) return const LoadingGrid();

    if (_data.loadError != null && _sites.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: LucideIcons.wifiOff,
          title: 'Could not load websites',
          message: _data.loadError!,
          action: FilledButton.icon(
            onPressed: _data.initialLoad,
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

    final data = _filtered;
    if (data.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: LucideIcons.searchX,
          title: 'No websites match',
          message: _store.running && _filter.status != StatusFilter.all
              ? 'Status check in progress…'
              : 'Try another department, filter or search.',
        ),
      );
    }

    // Nhóm theo phòng ban (data đã sắp theo phòng ban).
    final groups = <String, List<Website>>{};
    for (final w in data) {
      groups.putIfAbsent(w.departmentName, () => []).add(w);
    }
    // Thứ tự card toàn cục (cho stagger).
    final order = {for (var i = 0; i < data.length; i++) data[i].id: i};

    return SiteGroupsGrid(
      groups: [for (final e in groups.entries) (e.key, e.value)],
      // Card đầu tiên làm mẫu cho bước "Thẻ website" của hướng dẫn.
      cardBuilder: (w) => Entrance(
        key: w.id == data.first.id ? _tk.card : ValueKey('card-${w.id}'),
        index: order[w.id] ?? 0,
        enabled: _stagger,
        child: _siteCard(w),
      ),
      headerBuilder: (dept) => _onStatus(() {
        final inDept = _sites.where((w) => w.departmentName == dept);
        return DeptGroupHeader(
          name: dept.isEmpty ? 'Other' : dept,
          online: inDept.where((w) => _st(w).isReachable).length,
          offline: inDept.where((w) => _st(w).isOffline).length,
          total: inDept.length,
        );
      }),
    );
  }
}
