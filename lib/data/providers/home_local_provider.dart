// lib/data/providers/home_local_provider.dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/home_summary_model.dart';
import '../models/recent_activity_model.dart';

class HomeLocalProvider {
  final GetStorage storage = GetStorage();

  static const String summaryCacheKey = 'cache_home_summary';
  static const String pendingSyncKey = 'pending_sync_queue';
  static const String cachedUserKey = 'cache_user_profile';

  // Simpan snapshot ringkasan terakhir agar tetap tampil saat offline
  Future<void> saveSummaryCache(HomeSummaryModel summary) async {
    await storage.write(summaryCacheKey, summary.toJson());
  }

  HomeSummaryModel? getSummaryCache() {
    final raw = storage.read(summaryCacheKey);
    if (raw == null) return null;
    return HomeSummaryModel.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  // Baca daftar antrean offline (dipakai bersama modul Pohon & Log)
  List<Map<String, dynamic>> getPendingQueue() {
    final raw = storage.read<List<dynamic>>(pendingSyncKey) ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  int getPendingSyncCount() {
    return getPendingQueue().length;
  }

  // Tambah item ke antrean offline (akan dipanggil saat tanam pohon / catat log offline)
  Future<void> enqueueSyncItem(Map<String, dynamic> item) async {
    final current = getPendingQueue();
    current.add({
      ...item,
      'queue_id':
          'sync_${DateTime.now().microsecondsSinceEpoch}_${current.length}',
    });
    await storage.write(pendingSyncKey, current);
  }

  Future<void> removePendingQueueItems(
    List<Map<String, dynamic>> completedItems,
  ) async {
    final completedIds = completedItems
        .map((item) => item['queue_id']?.toString())
        .whereType<String>()
        .toSet();
    final legacyItems = <String, int>{};
    for (final item in completedItems.where(
      (item) => item['queue_id'] == null,
    )) {
      final key = jsonEncode(item);
      legacyItems[key] = (legacyItems[key] ?? 0) + 1;
    }

    final remaining = <Map<String, dynamic>>[];
    for (final item in getPendingQueue()) {
      final queueId = item['queue_id']?.toString();
      if (queueId != null && completedIds.remove(queueId)) continue;

      final legacyKey = jsonEncode(item);
      final legacyCount = legacyItems[legacyKey] ?? 0;
      if (queueId == null && legacyCount > 0) {
        legacyItems[legacyKey] = legacyCount - 1;
        continue;
      }
      remaining.add(item);
    }

    await storage.write(pendingSyncKey, remaining);
  }

  // Bersihkan antrean setelah sinkronisasi sukses
  Future<void> clearPendingQueue() async {
    await storage.write(pendingSyncKey, <Map<String, dynamic>>[]);
  }

  // Ambil aktivitas lokal yang belum tersinkron untuk digabung ke daftar Home
  List<RecentActivityModel> getLocalPendingActivities() {
    final queue = getPendingQueue();
    return queue
        .where((item) => item['preview'] != null)
        .map(
          (item) => RecentActivityModel.fromJson(
            Map<String, dynamic>.from(item['preview'] as Map),
          ).copyWith(syncStatus: 'local'),
        )
        .toList();
  }
}
