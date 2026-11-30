// lib/data/repositories/trees_repository.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:nyalapulih/app/core/service/field_capture_service.dart';

import '../../app/core/values/api_config.dart';
import '../models/tree_model.dart';
import '../models/tree_log_model.dart';
import '../providers/auth_provider.dart';
import '../providers/home_local_provider.dart';
import '../providers/trees_provider.dart';

class TreesLoadResult {
  final List<TreeModel> trees;
  final bool isOnline;

  const TreesLoadResult({required this.trees, required this.isOnline});
}

class TreesRepository {
  final TreesProvider remoteProvider;
  final HomeLocalProvider localProvider;
  final http.Client client;
  final GetStorage storage = GetStorage();

  static const String _treesCacheKey = 'cache_trees_list';

  TreesRepository({
    required this.remoteProvider,
    required this.localProvider,
    http.Client? client,
  }) : client = client ?? http.Client();

  List<TreeModel> _getCachedTrees() {
    final raw = storage.read<List<dynamic>>(_treesCacheKey) ?? [];
    return raw
        .map((e) => TreeModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _saveCachedTrees(List<TreeModel> trees) async {
    await storage.write(_treesCacheKey, trees.map((e) => e.toJson()).toList());
  }

  List<TreeModel> _getLocalPendingTrees() {
    final queue = localProvider.getPendingQueue();
    return queue
        .where(
          (item) =>
              (item['type'] == 'create_tree' || item['type'] == 'tree') &&
              item['payload'] != null,
        )
        .map((item) {
          final payload = Map<String, dynamic>.from(item['payload'] as Map);
          final preview = item['preview'] is Map
              ? Map<String, dynamic>.from(item['preview'] as Map)
              : <String, dynamic>{};

          return TreeModel.fromJson({
            'id_tree': payload['temp_tree_id'] ?? preview['id'] ?? '',
            'tree_code': payload['tree_code'] ?? preview['tree_code'] ?? '-',
            'id_p_location': payload['id_p_location'] ?? 1,
            'id_t_groups': payload['id_t_groups'] ?? 1,
            'group_name':
                preview['group_name'] ?? payload['group_name'] ?? 'Grup Lokal',
            'species': preview['species'] ?? payload['species'] ?? '-',
            'latitude': payload['latitude'] ?? 0.0,
            'longitude': payload['longitude'] ?? 0.0,
            'planted_at': payload['planted_at'] ?? preview['recorded_at'] ?? '',
            'current_status':
                preview['health_status'] ??
                payload['current_status'] ??
                'sehat',
            'verification_status': preview['verification_status'] ?? 'pending',
            'sync_status': 'local',
          });
        })
        .toList();
  }

  Future<TreesLoadResult> loadTrees() async {
    final pendingTrees = _getLocalPendingTrees();

    try {
      final remoteTrees = await remoteProvider.fetchTrees();
      await _saveCachedTrees(remoteTrees);

      return TreesLoadResult(
        trees: [...pendingTrees, ...remoteTrees],
        isOnline: true,
      );
    } on SocketException {
      return TreesLoadResult(
        trees: [...pendingTrees, ..._getCachedTrees()],
        isOnline: false,
      );
    } on TimeoutException {
      return TreesLoadResult(
        trees: [...pendingTrees, ..._getCachedTrees()],
        isOnline: false,
      );
    } catch (_) {
      return TreesLoadResult(
        trees: [...pendingTrees, ..._getCachedTrees()],
        isOnline: false,
      );
    }
  }

  Future<List<TreeLogModel>> loadTreeLogs(String treeId) async {
    final localLogs = localProvider
        .getPendingQueue()
        .where((item) {
          if (item['type'] != 'create_tree_log') return false;
          final payload = item['payload'];
          if (payload is! Map) return false;
          final payloadTreeId =
              (payload['id_tree'] ?? payload['temp_tree_id'] ?? '').toString();
          return payloadTreeId == treeId;
        })
        .map((item) {
          final payload = Map<String, dynamic>.from(item['payload'] as Map);
          final preview = item['preview'] is Map
              ? Map<String, dynamic>.from(item['preview'] as Map)
              : <String, dynamic>{};
          return TreeLogModel.fromJson({
            ...payload,
            'id': preview['id'],
            'recorded_at':
                payload['captured_at'] ?? preview['recorded_at'] ?? '',
            'verification_status': 'pending',
            'sync_status': 'local',
          });
        })
        .toList();

    try {
      final remoteLogs = await remoteProvider.fetchTreeLogs(treeId);
      return [...localLogs, ...remoteLogs];
    } on SocketException {
      return localLogs;
    } on TimeoutException {
      return localLogs;
    } catch (_) {
      return localLogs;
    }
  }

  Map<String, String> _authHeaders() {
    final token = storage.read(AuthProvider.tokenKey);
    if (token == null) {
      throw Exception('Token autentikasi tidak ditemukan');
    }
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Simpan penanaman pohon baru (+ grup baru opsional + foto bukti tanam awal).
  /// Mengembalikan true jika terkirim langsung ke server, false jika masuk antrean lokal.
  Future<bool> submitNewTree({
    int? existingGroupId,
    String? existingGroupName,
    int? locationId,
    String? newGroupName,
    required String species,
    required String treeCode,
    required FieldCaptureResult capture,
    String? initialNotes,
  }) async {
    final bool createNewGroup = existingGroupId == null;

    try {
      int targetGroupId;
      String resolvedGroupName;

      // 1. Buat grup baru jika dipilih opsi buat grup otomatis
      if (createNewGroup) {
        final groupRes = await client
            .post(
              Uri.parse(ApiConfig.treeGroupCreate),
              headers: _authHeaders(),
              body: jsonEncode({
                'id_p_location': locationId,
                'group_name': newGroupName,
                'species': species,
                'center_lat': capture.latitude,
                'center_lng': capture.longitude,
                'planted_at': capture.timestamp,
              }),
            )
            .timeout(const Duration(seconds: 8));

        final groupJson = jsonDecode(groupRes.body) as Map<String, dynamic>;
        if (groupRes.statusCode < 200 ||
            groupRes.statusCode >= 300 ||
            groupJson['success'] != true) {
          throw Exception(
            groupJson['message'] ?? 'Gagal membuat kelompok pohon',
          );
        }

        targetGroupId = int.parse(groupJson['data']['id_t_groups'].toString());
        resolvedGroupName = newGroupName ?? 'Grup Baru';
      } else {
        targetGroupId = existingGroupId;
        resolvedGroupName = existingGroupName ?? 'Grup Tanam';
      }

      // 2. Simpan data pohon ke /trees/create.php
      final createdTree = await remoteProvider.createTree({
        'id_t_groups': targetGroupId,
        'tree_code': treeCode,
        'latitude': capture.latitude,
        'longitude': capture.longitude,
        'planted_at': capture.timestamp,
      });

      // 3. Simpan foto bukti tanam awal ke /tree-logs/create.php (multipart)
      await remoteProvider.createTreeLog({
        'id_tree': createdTree.id,
        'health_status': 'sehat',
        'captured_lat': capture.latitude,
        'captured_lng': capture.longitude,
        'captured_at': capture.timestamp,
        'notes': (initialNotes != null && initialNotes.trim().isNotEmpty)
            ? initialNotes.trim()
            : 'Foto penanaman awal ($resolvedGroupName)',
      }, photoFilePath: capture.photoPath);

      return true;
    } on SocketException {
      await _queueNewTreeOffline(
        existingGroupId: existingGroupId,
        existingGroupName: existingGroupName,
        locationId: locationId,
        newGroupName: newGroupName,
        species: species,
        treeCode: treeCode,
        capture: capture,
        initialNotes: initialNotes,
      );
      return false;
    } on TimeoutException {
      await _queueNewTreeOffline(
        existingGroupId: existingGroupId,
        existingGroupName: existingGroupName,
        locationId: locationId,
        newGroupName: newGroupName,
        species: species,
        treeCode: treeCode,
        capture: capture,
        initialNotes: initialNotes,
      );
      return false;
    }
  }

  Future<void> _queueNewTreeOffline({
    int? existingGroupId,
    String? existingGroupName,
    int? locationId,
    String? newGroupName,
    required String species,
    required String treeCode,
    required FieldCaptureResult capture,
    String? initialNotes,
  }) async {
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final tempGroupId = existingGroupId == null ? 'tmp_grp_$nowMillis' : null;
    final tempTreeId = 'tmp_tree_$nowMillis';
    final groupLabel = newGroupName ?? existingGroupName ?? 'Grup Lokal';

    if (tempGroupId != null) {
      await localProvider.enqueueSyncItem({
        'type': 'create_tree_group',
        'payload': {
          'temp_group_id': tempGroupId,
          'id_p_location': locationId,
          'group_name': newGroupName,
          'species': species,
          'center_lat': capture.latitude,
          'center_lng': capture.longitude,
          'planted_at': capture.timestamp,
        },
      });
    }

    await localProvider.enqueueSyncItem({
      'type': 'create_tree',
      'payload': {
        if (tempGroupId != null) 'temp_group_id': tempGroupId,
        if (existingGroupId != null) 'id_t_groups': existingGroupId,
        'temp_tree_id': tempTreeId,
        'tree_code': treeCode,
        'latitude': capture.latitude,
        'longitude': capture.longitude,
        'planted_at': capture.timestamp,
      },
      'preview': {
        'id': tempTreeId,
        'tree_code': treeCode,
        'species': species,
        'group_name': groupLabel,
        'health_status': 'sehat',
        'verification_status': 'pending',
        'sync_status': 'local',
        'recorded_at': capture.timestamp,
      },
    });

    await localProvider.enqueueSyncItem({
      'type': 'create_tree_log',
      'payload': {
        'temp_tree_id': tempTreeId,
        'health_status': 'sehat',
        'captured_lat': capture.latitude,
        'captured_lng': capture.longitude,
        'captured_at': capture.timestamp,
        'photo_path': capture.photoPath,
        'notes': (initialNotes != null && initialNotes.trim().isNotEmpty)
            ? initialNotes.trim()
            : 'Foto penanaman awal ($groupLabel)',
      },
    });
  }

  /// Simpan log pemantauan berkala (tree_logs).
  /// Mengembalikan true jika terkirim online, false jika disimpan ke antrean lokal.
  Future<bool> submitTreeLog({
    required int treeId,
    required String treeCode,
    required String species,
    required String groupName,
    required String healthStatus,
    int? heightCm,
    String? notes,
    required FieldCaptureResult capture,
  }) async {
    try {
      await remoteProvider.createTreeLog({
        'id_tree': treeId,
        'health_status': healthStatus,
        if (heightCm != null) 'height_cm': heightCm,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'captured_lat': capture.latitude,
        'captured_lng': capture.longitude,
        'captured_at': capture.timestamp,
      }, photoFilePath: capture.photoPath);
      return true;
    } on SocketException {
      await _queueTreeLogOffline(
        treeId: treeId,
        treeCode: treeCode,
        species: species,
        groupName: groupName,
        healthStatus: healthStatus,
        heightCm: heightCm,
        notes: notes,
        capture: capture,
      );
      return false;
    } on TimeoutException {
      await _queueTreeLogOffline(
        treeId: treeId,
        treeCode: treeCode,
        species: species,
        groupName: groupName,
        healthStatus: healthStatus,
        heightCm: heightCm,
        notes: notes,
        capture: capture,
      );
      return false;
    }
  }

  Future<void> _queueTreeLogOffline({
    required int treeId,
    required String treeCode,
    required String species,
    required String groupName,
    required String healthStatus,
    int? heightCm,
    String? notes,
    required FieldCaptureResult capture,
  }) async {
    final localLogId = 'tmp_log_${DateTime.now().millisecondsSinceEpoch}';

    await localProvider.enqueueSyncItem({
      'type': 'create_tree_log',
      'payload': {
        'id_tree': treeId,
        'health_status': healthStatus,
        if (heightCm != null) 'height_cm': heightCm,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'captured_lat': capture.latitude,
        'captured_lng': capture.longitude,
        'captured_at': capture.timestamp,
        'photo_path': capture.photoPath,
      },
      'preview': {
        'id': localLogId,
        'tree_code': treeCode,
        'species': species,
        'group_name': groupName,
        'health_status': healthStatus,
        'verification_status': 'pending',
        'sync_status': 'local',
        'recorded_at': capture.timestamp,
      },
    });
  }
}
