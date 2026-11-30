// lib/app/core/values/api_config.dart
import 'package:get_storage/get_storage.dart';

class ApiConfig {
  ApiConfig._();

  static final GetStorage _storage = GetStorage();
  static const String _baseUrlKey = 'server_base_url';

  /// Default Base URL:
  /// - Emulator Android + `php -S 0.0.0.0:8000 -t api` -> 'http://10.0.2.2:8000'
  /// - Emulator Android + Apache Laragon -> 'http://10.0.2.2/nyalapulih/api'
  /// - HP Fisik (Wi-Fi/Hotspot sama) -> ganti ke IP Laptop, misal 'http://192.168.1.10:8000'
  static const String defaultBaseUrl = 'http://localhost:80/nyalapulih/api';
  /// static const String defaultBaseUrl = 'http://127.0.0.1:8000';

  /// Mengambil Base URL aktif (mendukung fitur "Ganti URL Server" di tab Profile)
  static String get baseUrl {
    final saved = _storage.read<String>(_baseUrlKey);
    if (saved != null && saved.trim().isNotEmpty) {
      return saved.trim().replaceAll(RegExp(r'/+$'), '');
    }
    return defaultBaseUrl;
  }

  /// Simpan URL server baru secara lokal saat demo pindah jaringan/hotspot
  static Future<void> setBaseUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isEmpty) {
      await _storage.remove(_baseUrlKey);
    } else {
      await _storage.write(_baseUrlKey, cleaned);
    }
  }

  /// Kembalikan ke URL server default
  static Future<void> resetBaseUrl() async {
    await _storage.remove(_baseUrlKey);
  }

  // ===========================================================================
  // 1. AUTH (/auth)
  // ===========================================================================
  static String get register => '$baseUrl/auth/register.php';
  static String get login => '$baseUrl/auth/login.php';
  static String get logout => '$baseUrl/auth/logout.php';

  // ===========================================================================
  // 2. USER (/user)
  // ===========================================================================
  static String get profile => '$baseUrl/user/profile.php';
  static String get changePassword => '$baseUrl/user/change-password.php';

  // ===========================================================================
  // 3. HOME & SYNC (/home & /sync)
  // ===========================================================================
  static String get homeSummary => '$baseUrl/home/summary.php';
  static String get syncBatch => '$baseUrl/sync/batch.php';

  // ===========================================================================
  // 4. PLANT LOCATIONS (/plant-locations)
  // ===========================================================================
  static String get plantLocationsList => '$baseUrl/plant-locations/list.php';
  static String plantLocationDetail(int id) =>
      '$baseUrl/plant-locations/detail.php?id=$id';
  static String get plantLocationCreate =>
      '$baseUrl/plant-locations/create.php';
  static String get plantLocationUpdate =>
      '$baseUrl/plant-locations/update.php';
  static String plantLocationDelete(int id) =>
      '$baseUrl/plant-locations/delete.php?id=$id';

  // ===========================================================================
  // 5. TREE GROUPS (/tree-groups)
  // ===========================================================================
  static String get treeGroupsList => '$baseUrl/tree-groups/list.php';
  static String treeGroupDetail(int id) =>
      '$baseUrl/tree-groups/detail.php?id=$id';
  static String get treeGroupCreate => '$baseUrl/tree-groups/create.php';
  static String get treeGroupUpdate => '$baseUrl/tree-groups/update.php';
  static String treeGroupDelete(int id) =>
      '$baseUrl/tree-groups/delete.php?id=$id';

  // ===========================================================================
  // 6. TREES (/trees)
  // ===========================================================================
  static String get treesList => '$baseUrl/trees/list.php';
  static String treeDetail(int id) => '$baseUrl/trees/detail.php?id=$id';
  static String get treeCreate => '$baseUrl/trees/create.php';
  static String get treeUpdate => '$baseUrl/trees/update.php';
  static String treeDelete(int id) => '$baseUrl/trees/delete.php?id=$id';
  static String get treeVerify => '$baseUrl/trees/verify.php';

  // ===========================================================================
  // 7. TREE LOGS (/tree-logs)
  // ===========================================================================
  static String get treeLogsList => '$baseUrl/tree-logs/list.php';
  static String treeLogDetail(int id) => '$baseUrl/tree-logs/detail.php?id=$id';
  static String get treeLogCreate => '$baseUrl/tree-logs/create.php';
  static String get treeLogUpdate => '$baseUrl/tree-logs/update.php';
  static String treeLogDelete(int id) => '$baseUrl/tree-logs/delete.php?id=$id';
  static String get treeLogVerify => '$baseUrl/tree-logs/verify.php';

  // ===========================================================================
  // 8. REPORTS (/reports)
  // ===========================================================================
  static String get reportsList => '$baseUrl/reports/list.php';
  static String reportDetail(int id) => '$baseUrl/reports/detail.php?id=$id';
  static String get reportCreate => '$baseUrl/reports/create.php';
  static String get reportUpdate => '$baseUrl/reports/update.php';
  static String reportDelete(int id) => '$baseUrl/reports/delete.php?id=$id';
  static String reportDownload(int id) =>
      '$baseUrl/reports/download.php?id=$id';
}