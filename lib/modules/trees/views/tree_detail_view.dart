import 'dart:io';

import 'package:flutter/material.dart';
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
                    .map((log) => _LogTimelineItem(log: log))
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
  const _LogTimelineItem({required this.log});
  final TreeLogModel log;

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

class _LogPhoto extends StatelessWidget {
  const _LogPhoto({required this.log});

  final TreeLogModel log;

  @override
  Widget build(BuildContext context) {
    final imageSource = log.photoUrl.isNotEmpty ? log.photoUrl : log.photoPath;
    final isLocal = log.photoUrl.isEmpty && log.photoPath.startsWith('/');
    final photoUri = Uri.tryParse(imageSource);
    final hasPhoto = imageSource.isNotEmpty;
    final image = !hasPhoto
        ? _photoUnavailable()
        : isLocal
        ? Image.file(
            File(imageSource),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _photoUnavailable(),
          )
        : Image.network(
            _resolvePhotoUrl(log.photoUrl, photoUri),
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
                  child: isLocal
                      ? Image.file(
                          File(imageSource),
                          errorBuilder: (context, error, stackTrace) =>
                              _photoUnavailable(),
                        )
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
    final baseUri = Uri.parse('${ApiConfig.baseUrl}/');
    return baseUri.resolve(path).toString();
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
