import '../../models/website.dart';
import '../../services/status_store.dart';
import '../../theme/dash_theme.dart';
import '../../widgets/sidebar.dart' show kAllDept;
import '../../widgets/team_art.dart' show DeptHealth;

/// Hàm thuần tính số liệu hiển thị từ danh sách site + trạng thái
/// (không giữ state, không dựng widget).

enum StatusFilter { all, online, offline }

/// Trạng thái hiện tại của 1 site.
typedef StatusOf = SiteStatus Function(Website w);

/// Bộ lọc lưới: phòng ban + trạng thái + từ khoá (đã lowercase).
class SiteFilter {
  final String department;
  final StatusFilter status;
  final String query;

  const SiteFilter({
    this.department = kAllDept,
    this.status = StatusFilter.all,
    this.query = '',
  });

  SiteFilter copyWith({
    String? department,
    StatusFilter? status,
    String? query,
  }) => SiteFilter(
    department: department ?? this.department,
    status: status ?? this.status,
    query: query ?? this.query,
  );

  bool inDept(Website w) =>
      department == kAllDept || w.departmentName == department;

  bool matchesQuery(Website w) =>
      query.isEmpty ||
      '${w.name} ${w.url} ${w.departmentName}'.toLowerCase().contains(query);

  bool matchesStatus(SiteStatus s) => switch (status) {
    StatusFilter.all => true,
    StatusFilter.online => s.isReachable,
    StatusFilter.offline => s.isOffline,
  };

  @override
  bool operator ==(Object other) =>
      other is SiteFilter &&
      other.department == department &&
      other.status == status &&
      other.query == query;

  @override
  int get hashCode => Object.hash(department, status, query);
}

/// Site khớp [filter], sắp theo: thứ tự phòng ban (để nhóm) → offline lên
/// đầu trong nhóm → tên.
List<Website> filterAndSort(
  List<Website> sites,
  SiteFilter filter,
  StatusOf st,
) {
  final list = sites
      .where(
        (w) =>
            filter.inDept(w) &&
            filter.matchesQuery(w) &&
            filter.matchesStatus(st(w)),
      )
      .toList();
  list.sort((a, b) {
    final d = deptRank(a.departmentName).compareTo(deptRank(b.departmentName));
    if (d != 0) return d;
    final n = a.departmentName.compareTo(b.departmentName);
    if (n != 0) return n;
    final oa = st(a).isOffline ? 0 : 1;
    final ob = st(b).isOffline ? 0 : 1;
    if (oa != ob) return oa.compareTo(ob);
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return list;
}

/// Số site khớp phòng ban + từ khoá, theo trạng thái (con số trên bộ lọc).
({int all, int online, int offline}) countByStatus(
  List<Website> sites,
  SiteFilter filter,
  StatusOf st,
) {
  var all = 0, online = 0, offline = 0;
  for (final w in sites) {
    if (!filter.inDept(w) || !filter.matchesQuery(w)) continue;
    all++;
    final s = st(w);
    if (s.isReachable) online++;
    if (s.isOffline) offline++;
  }
  return (all: all, online: online, offline: offline);
}

/// Sức khoẻ từng phòng ban cho sidebar: "All sites" rồi các phòng theo thứ tự
/// chuẩn.
List<DeptHealth> deptHealth(List<Website> sites, StatusStore store) {
  final names =
      sites
          .map((e) => e.departmentName)
          .where((e) => e.trim().isNotEmpty)
          .toSet()
          .toList()
        ..sort(_byDeptRank);

  DeptHealth build(String name, Iterable<Website> group) {
    var online = 0, offline = 0, checking = 0, unknown = 0, total = 0;
    for (final w in group) {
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
    build(kAllDept, sites),
    for (final n in names) build(n, sites.where((w) => w.departmentName == n)),
  ];
}

/// Độ trễ trung vị (ms) của các site đang online; null = chưa có số liệu.
int? medianLatency(List<Website> sites, StatusOf st) {
  final l = [
    for (final w in sites)
      if (st(w) case SiteStatus(isReachable: true, :final latencyMs?))
        latencyMs,
  ]..sort();
  if (l.isEmpty) return null;
  final mid = l.length ~/ 2;
  return l.length.isOdd ? l[mid] : ((l[mid - 1] + l[mid]) / 2).round();
}

/// Phòng ban cho form thêm site: thứ tự chuẩn + phòng ban lạ có trong dữ liệu.
/// Trùng chỉ khác hoa/thường (PRO / Pro) → giữ 1, ưu tiên cách viết đang
/// được nhiều site dùng nhất (để site mới vào đúng nhóm trên lưới).
List<String> formDepartments(List<Website> sites) {
  final used = <String, int>{};
  for (final w in sites) {
    final d = w.departmentName.trim();
    if (d.isNotEmpty) used[d] = (used[d] ?? 0) + 1;
  }
  final byKey = <String, String>{};
  for (final d in [...kDeptColors.keys, ...used.keys]) {
    final k = d.toLowerCase();
    final cur = byKey[k];
    if (cur == null || (used[d] ?? 0) > (used[cur] ?? 0)) byKey[k] = d;
  }
  return byKey.values.toList()..sort(_byDeptRank);
}

/// 2 danh sách site giống hệt nhau (mọi trường hiển thị) → không cần dựng lại.
bool sameWebsiteList(List<Website> a, List<Website> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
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

/// Chuỗi đại diện online/offline của mọi site: chỉ đổi khi có site đổi
/// online ↔ offline (thứ tự / bộ lọc lưới thay đổi).
String statusSignature(List<Website> sites, StatusOf st) {
  final b = StringBuffer();
  for (final w in sites) {
    final s = st(w);
    b
      ..write(w.id)
      ..write(s.isOffline ? 'x' : (s.isReachable ? 'o' : '?'))
      ..write(',');
  }
  return b.toString();
}

int _byDeptRank(String a, String b) {
  final r = deptRank(a).compareTo(deptRank(b));
  return r != 0 ? r : a.compareTo(b);
}
