import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/core/theme/app_colors.dart';
import '../../../../app/core/values/api_config.dart';
import '../../../../data/models/tree_log_model.dart';
import '../../../../data/models/tree_model.dart';
import '../controllers/tree_detail_controller.dart';

class TreeDetailView extends GetView<TreeDetailController> {
  const TreeDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final tree = controller.tree;
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        title: Text('Detail ${tree.treeCode}'),
        actions: [
          IconButton(
            tooltip: 'Tambah pantauan',
            onPressed: controller.openLogForm,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: controller.loadLogs,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _TreeSummary(tree: tree),
            const SizedBox(height: 18),
            _TreeMapCard(tree: tree),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Riwayat Pemantauan',
                    style: TextStyle(
                      color: AppColors.dark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Obx(
                  () => Text(
                    '${controller.logs.length} log',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                );
              }
              if (controller.logs.isEmpty) {
                return _EmptyLogs(onAdd: controller.openLogForm);
              }
              return Column(
                children: controller.logs
                    .map(
                      (log) => _LogTimelineItem(
                        log: log,
                        onDelete: () =>
                            _confirmDeleteLog(context, log, controller),
                        onEdit: () => _editLog(context, log, controller),
                        onVerify: (status) => controller.verifyLog(log, status),
                      ),
                    )
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TreeSummary extends StatelessWidget {
  const _TreeSummary({required this.tree});
  final TreeModel tree;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.park_rounded,
                  color: AppColors.accent,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tree.treeCode,
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      tree.species,
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.groups_2_outlined,
            label: 'Kelompok',
            value: tree.groupName,
          ),
          _InfoRow(
            icon: Icons.place_outlined,
            label: 'Lokasi',
            value: tree.locationName,
          ),
          _InfoRow(
            icon: Icons.my_location_rounded,
            label: 'Koordinat',
            value:
                '${tree.latitude.toStringAsFixed(5)}, ${tree.longitude.toStringAsFixed(5)}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.dark),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.dark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.dark, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeMapCard extends StatelessWidget {
  const _TreeMapCard({required this.tree});

  final TreeModel tree;

  @override
  Widget build(BuildContext context) {
    final hasValidLocation =
        tree.latitude.isFinite &&
        tree.longitude.isFinite &&
        tree.latitude >= -90 &&
        tree.latitude <= 90 &&
        tree.longitude >= -180 &&
        tree.longitude <= 180 &&
        (tree.latitude != 0 || tree.longitude != 0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.map_outlined, color: AppColors.accent, size: 20),
              SizedBox(width: 8),
              Text(
                'Lokasi Pohon',
                style: TextStyle(
                  color: AppColors.dark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 210,
              child: hasValidLocation
                  ? Stack(
                      children: [
                        FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              tree.latitude,
                              tree.longitude,
                            ),
                            initialZoom: 16,
                            minZoom: 3,
                            maxZoom: 19,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.nyalapulih',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(tree.latitude, tree.longitude),
                                  width: 44,
                                  height: 52,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: AppColors.accent,
                                    size: 44,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface.withValues(
                                alpha: 0.9,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              child: Text(
                                '© OpenStreetMap contributors',
                                style: TextStyle(
                                  color: AppColors.dark,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : const ColoredBox(
                      color: AppColors.primary,
                      child: Center(
                        child: Text(
                          'Koordinat lokasi belum tersedia',
                          style: TextStyle(color: AppColors.dark),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${tree.latitude.toStringAsFixed(5)}, ${tree.longitude.toStringAsFixed(5)}',
            style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _LogTimelineItem extends StatelessWidget {
  const _LogTimelineItem({
    required this.log,
    required this.onDelete,
    required this.onEdit,
    required this.onVerify,
  });
  final TreeLogModel log;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final ValueChanged<String> onVerify;

  String get _statusLabel {
    switch (log.healthStatus) {
      case 'sehat':
        return 'Sehat';
      case 'butuh_perawatan':
        return 'Butuh Perawatan';
      case 'mati':
        return 'Mati';
      default:
        return log.healthStatus;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocal = log.syncStatus == 'local';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              Container(width: 2, height: 76, color: AppColors.primary),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _statusLabel,
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isLocal ? 'Lokal' : log.verificationStatus,
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (log.syncStatus != 'local' &&
                        int.tryParse(log.id) != null)
                      PopupMenuButton<String>(
                        tooltip: 'Aksi log',
                        onSelected: (action) {
                          if (action == 'edit') onEdit();
                          if (action == 'approve') onVerify('approved');
                          if (action == 'reject') onVerify('rejected');
                          if (action == 'delete') onDelete();
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Ubah log'),
                          ),
                          if (log.verificationStatus == 'pending') ...[
                            const PopupMenuItem(
                              value: 'approve',
                              child: Text('Setujui'),
                            ),
                            const PopupMenuItem(
                              value: 'reject',
                              child: Text('Tolak'),
                            ),
                          ],
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Hapus log'),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  log.recordedAt.isEmpty
                      ? 'Waktu belum tersedia'
                      : log.recordedAt,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                _LogPhoto(log: log),
                if (log.heightCm != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Tinggi pohon: ${log.heightCm} cm',
                    style: const TextStyle(color: AppColors.dark, fontSize: 12),
                  ),
                ],
                if (log.notes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    log.notes,
                    style: const TextStyle(color: AppColors.dark, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmDeleteLog(
  BuildContext context,
  TreeLogModel log,
  TreeDetailController controller,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.bgMain,
      title: const Text('Hapus log pemantauan?'),
      content: const Text('Log beserta file foto di server akan dihapus.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.bgMain,
          ),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await controller.deleteLog(log);
  }
}

Future<void> _editLog(
  BuildContext context,
  TreeLogModel log,
  TreeDetailController controller,
) async {
  final fields = <String, TextEditingController>{
    'health_status': TextEditingController(text: log.healthStatus),
    'height_cm': TextEditingController(text: log.heightCm?.toString() ?? ''),
    'notes': TextEditingController(text: log.notes),
    'captured_lat': TextEditingController(text: log.latitude.toString()),
    'captured_lng': TextEditingController(text: log.longitude.toString()),
    'captured_at': TextEditingController(text: log.recordedAt),
  };
  try {
    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: const Text('Ubah Log Pemantauan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.entries
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: entry.value,
                      maxLines: entry.key == 'notes' ? 3 : 1,
                      style: const TextStyle(color: AppColors.dark),
                      decoration: InputDecoration(
                        labelText: switch (entry.key) {
                          'health_status' => 'Status kesehatan',
                          'height_cm' => 'Tinggi (cm)',
                          'notes' => 'Catatan',
                          'captured_lat' => 'Latitude',
                          'captured_lng' => 'Longitude',
                          _ => 'Waktu (YYYY-MM-DD HH:mm:ss)',
                        },
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              const validStatuses = {'sehat', 'butuh_perawatan', 'mati'};
              final status = fields['health_status']!.text.trim();
              final heightText = fields['height_cm']!.text.trim();
              final height = heightText.isEmpty
                  ? null
                  : int.tryParse(heightText);
              final latitude = double.tryParse(
                fields['captured_lat']!.text.trim(),
              );
              final longitude = double.tryParse(
                fields['captured_lng']!.text.trim(),
              );
              if (!validStatuses.contains(status) ||
                  (heightText.isNotEmpty && (height == null || height < 0)) ||
                  latitude == null ||
                  longitude == null ||
                  fields['captured_at']!.text.trim().isEmpty) {
                Get.snackbar('Validasi', 'Periksa kembali data log.');
                return;
              }
              Navigator.pop(dialogContext, {
                'id_t_logs': int.tryParse(log.id),
                'health_status': status,
                'height_cm': height,
                'notes': fields['notes']!.text.trim(),
                'captured_lat': latitude,
                'captured_lng': longitude,
                'captured_at': fields['captured_at']!.text.trim(),
              });
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgMain,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (payload != null) {
      await controller.updateLog(payload);
    }
  } finally {
    for (final field in fields.values) {
      field.dispose();
    }
  }
}

class _LogPhoto extends StatelessWidget {
  const _LogPhoto({required this.log});

  final TreeLogModel log;

  @override
  Widget build(BuildContext context) {
    final imageSource = log.photoUrl.isNotEmpty ? log.photoUrl : log.photoPath;
    final isLocal = log.photoUrl.isEmpty && _isLocalPhotoPath(log.photoPath);
    final photoUri = Uri.tryParse(imageSource);
    final hasPhoto = imageSource.isNotEmpty;
    final image = !hasPhoto
        ? _photoUnavailable()
        : isLocal && !kIsWeb
        ? Image.file(
            File(imageSource),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _photoUnavailable(),
          )
        : isLocal
        ? _photoUnavailable()
        : Image.network(
            _resolvePhotoUrl(imageSource, photoUri),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _photoUnavailable(),
          );

    return GestureDetector(
      onTap: !hasPhoto
          ? null
          : () => showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: AppColors.bgMain,
                insetPadding: const EdgeInsets.all(16),
                child: InteractiveViewer(
                  child: isLocal && !kIsWeb
                      ? Image.file(
                          File(imageSource),
                          errorBuilder: (context, error, stackTrace) =>
                              _photoUnavailable(),
                        )
                      : isLocal
                      ? _photoUnavailable()
                      : Image.network(
                          _resolvePhotoUrl(imageSource, photoUri),
                          errorBuilder: (context, error, stackTrace) =>
                              _photoUnavailable(),
                        ),
                ),
              ),
            ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 180, height: 120, child: image),
      ),
    );
  }

  String _resolvePhotoUrl(String path, Uri? uri) {
    if (uri?.hasScheme == true) return path;
    final baseUri = Uri.parse(ApiConfig.baseUrl);
    final segments = [...baseUri.pathSegments];
    if (segments.isNotEmpty && segments.last.toLowerCase() == 'api') {
      segments.removeLast();
    }
    final mediaPath = segments.isEmpty ? '/' : '/${segments.join('/')}/';
    final mediaBaseUri = baseUri.replace(path: mediaPath);
    return mediaBaseUri
        .resolve(path.replaceFirst(RegExp(r'^/+'), ''))
        .toString();
  }

  bool _isLocalPhotoPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('uploads/') ||
        normalized.startsWith('/uploads/')) {
      return false;
    }
    return RegExp(r'^[a-zA-Z]:/').hasMatch(normalized) ||
        const [
          '/data/',
          '/storage/',
          '/mnt/',
          '/var/',
          '/private/',
          '/tmp/',
          '/run/user/',
          '/Users/',
          '/home/',
        ].any(normalized.startsWith);
  }

  Widget _photoUnavailable() {
    return const ColoredBox(
      color: AppColors.primary,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: AppColors.dark),
      ),
    );
  }
}

class _EmptyLogs extends StatelessWidget {
  const _EmptyLogs({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.history_rounded, size: 42, color: AppColors.accent),
          const SizedBox(height: 10),
          const Text(
            'Belum ada riwayat pemantauan',
            style: TextStyle(
              color: AppColors.dark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambahkan log pertama untuk mulai memantau pohon ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
