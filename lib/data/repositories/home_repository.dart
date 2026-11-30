// lib/data/repositories/home_repository.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/home_summary_model.dart';
import '../models/recent_activity_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/home_local_provider.dart';
import '../providers/home_provider.dart';

class HomeDashboardResult {
  final HomeSummaryModel summary;
  final bool isOnline;
  final int pendingSyncCount;

  const HomeDashboardResult({
    required this.summary,
    required this.isOnline,
    required this.pendingSyncCount,
  });
}

class HomeRepository {
  final HomeProvider remoteProvider;
  final HomeLocalProvider localProvider;
  final AuthProvider authProvider;

  HomeRepository({
    required this.remoteProvider,
    required this.localProvider,
    required this.authProvider,
  });

  Future<UserModel?> getCurrentUser() async {
    try {
      return await authProvider.getProfile();
    } catch (_) {
      return null;
    }
  }

  Future<HomeDashboardResult> loadDashboard() async {
    final pendingActivities = localProvider.getLocalPendingActivities();
    final pendingCount = localProvider.getPendingSyncCount();

    try {
      final remoteSummary = await remoteProvider.fetchDashboardSummary();
      await localProvider.saveSummaryCache(remoteSummary);

      final List<RecentActivityModel> mergedActivities = [
        ...pendingActivities,
        ...remoteSummary.recentActivities,
      ].take(5).toList();

      final mergedSummary = HomeSummaryModel(
        activeLocation: remoteSummary.activeLocation,
        totalTrees: remoteSummary.totalTrees + pendingActivities.length,
        totalGroups: remoteSummary.totalGroups,
        healthyCount: remoteSummary.healthyCount,
        needsCareCount: remoteSummary.needsCareCount,
        deadCount: remoteSummary.deadCount,
        recentActivities: mergedActivities,
      );

      return HomeDashboardResult(
        summary: mergedSummary,
        isOnline: true,
        pendingSyncCount: pendingCount,
      );
    } on SocketException {
      return _buildOfflineResult(pendingActivities, pendingCount);
    } on TimeoutException {
      return _buildOfflineResult(pendingActivities, pendingCount);
    } catch (_) {
      return _buildOfflineResult(pendingActivities, pendingCount);
    }
  }

  HomeDashboardResult _buildOfflineResult(
    List<RecentActivityModel> pendingActivities,
    int pendingCount,
  ) {
    final cached = localProvider.getSummaryCache() ?? HomeSummaryModel.empty();

    final List<RecentActivityModel> mergedActivities = [
      ...pendingActivities,
      ...cached.recentActivities,
    ].take(5).toList();

    final offlineSummary = HomeSummaryModel(
      activeLocation: cached.activeLocation,
      totalTrees: cached.totalTrees + pendingActivities.length,
      totalGroups: cached.totalGroups,
      healthyCount: cached.healthyCount,
      needsCareCount: cached.needsCareCount,
      deadCount: cached.deadCount,
      recentActivities: mergedActivities,
    );

    return HomeDashboardResult(
      summary: offlineSummary,
      isOnline: false,
      pendingSyncCount: pendingCount,
    );
  }

  Future<HomeDashboardResult> syncNow() async {
    final queue = localProvider.getPendingQueue();
    if (queue.isNotEmpty) {
      final List<Map<String, dynamic>> preparedBatch = [];

      for (final item in queue) {
        final copyItem = Map<String, dynamic>.from(item);
        copyItem.remove('queue_id');
        final rawPayload = copyItem['payload'];
        final payload = rawPayload is Map
            ? Map<String, dynamic>.from(rawPayload)
            : Map<String, dynamic>.from(copyItem);

        final localPhotoPath = payload['photo_path']?.toString() ?? '';
        if (localPhotoPath.isNotEmpty && payload['photo_base64'] == null) {
          if (kIsWeb) {
            throw StateError(
              'Foto antrean lama tidak dapat dibaca di browser. '
              'Ambil ulang foto untuk menyimpan ulang data.',
            );
          }
          final photoFile = File(localPhotoPath);
          if (!await photoFile.exists()) {
            throw FileSystemException(
              'Foto antrean tidak ditemukan',
              localPhotoPath,
            );
          }
          payload['photo_base64'] = base64Encode(await photoFile.readAsBytes());
          payload.remove('photo_path');
        }

        copyItem['payload'] = payload;
        preparedBatch.add(copyItem);
      }

      await remoteProvider.syncPendingBatch(preparedBatch);
      await localProvider.removePendingQueueItems(queue);
    }
    return loadDashboard();
  }
}
