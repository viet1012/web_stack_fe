import 'dart:convert';
import 'dart:html' as html;

import '../../models/website.dart';

/// Lựa chọn hiển thị của dashboard, nhớ trong localStorage: sidebar thu gọn,
/// ẩn/hiện preview, site gắn sao và thứ tự kéo thả Favorites.
///
/// Chỉ giữ dữ liệu + ghi localStorage; màn hình gọi trong `setState` để dựng
/// lại. localStorage lỗi (chế độ riêng tư…) → dùng mặc định, không báo lỗi.
class DashboardPrefs {
  static const _collapsedKey = 'itpro.sidebarCollapsed';
  static const _previewKey = 'itpro.showPreview';
  static const _starKey = 'itpro.starred';
  static const _favOrderKey = 'itpro.favOrder';

  /// Sidebar thu gọn (màn rộng). Mặc định mở.
  bool sidebarCollapsed = _read(_collapsedKey) == '1';

  /// Ảnh preview của TẤT CẢ card. Mặc định hiện.
  bool showPreview = _read(_previewKey) != '0';

  /// Site được gắn sao (hiện ở Favorites). Không hết hạn — chỉ mất khi bỏ sao
  /// hoặc xoá dữ liệu trình duyệt.
  final Set<int> starred = _readIds(_starKey).toSet();

  /// Thứ tự kéo thả của Favorites (danh sách id).
  List<int> _favOrder = _readIds(_favOrderKey);

  void toggleSidebar() {
    sidebarCollapsed = !sidebarCollapsed;
    _write(_collapsedKey, sidebarCollapsed ? '1' : '0');
  }

  void togglePreview() {
    showPreview = !showPreview;
    _write(_previewKey, showPreview ? '1' : '0');
  }

  bool isStarred(Website w) => starred.contains(w.id);

  void toggleStar(Website w) {
    if (!starred.remove(w.id)) starred.add(w.id);
    _write(_starKey, jsonEncode(starred.toList()));
  }

  /// Site đã gắn sao trong [sites], theo thứ tự người dùng kéo thả.
  /// Site chưa từng được kéo → đứng sau, giữ thứ tự gốc.
  List<Website> favorites(List<Website> sites) {
    final items = sites.where(isStarred).toList();
    int rank(Website w) {
      final i = _favOrder.indexOf(w.id);
      return i < 0 ? 1 << 20 : i;
    }

    final base = {for (var i = 0; i < items.length; i++) items[i].id: i};
    return items..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : base[a.id]!.compareTo(base[b.id]!);
    });
  }

  /// Thả [dragId] vào vị trí của [targetId] trong danh sách đang hiển thị
  /// [shown]. Trả về false nếu không có gì đổi.
  bool moveFavorite(List<Website> shown, int dragId, int targetId) {
    if (dragId == targetId) return false;
    final ids = shown.map((w) => w.id).toList();
    final from = ids.indexOf(dragId);
    final to = ids.indexOf(targetId);
    if (from < 0 || to < 0) return false;
    ids.removeAt(from);
    // Kéo sang phải → chèn SAU ô đích; kéo sang trái → chèn TRƯỚC ô đích.
    ids.insert(
      from < to ? ids.indexOf(targetId) + 1 : ids.indexOf(targetId),
      dragId,
    );
    _favOrder = [...ids, ..._favOrder.where((id) => !ids.contains(id))];
    _write(_favOrderKey, jsonEncode(_favOrder));
    return true;
  }

  static String? _read(String key) {
    try {
      return html.window.localStorage[key];
    } catch (_) {
      return null;
    }
  }

  static void _write(String key, String value) {
    try {
      html.window.localStorage[key] = value;
    } catch (_) {}
  }

  static List<int> _readIds(String key) {
    try {
      final raw = _read(key);
      if (raw == null || raw.isEmpty) return <int>[];
      return (jsonDecode(raw) as List)
          .whereType<num>()
          .map((e) => e.toInt())
          .toList();
    } catch (_) {
      return <int>[];
    }
  }
}
