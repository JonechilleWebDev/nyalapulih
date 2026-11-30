import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/theme/app_colors.dart';
import '../controllers/tree_groups_controller.dart';

class TreeGroupsView extends GetView<TreeGroupsController> {
  const TreeGroupsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        title: const Text('Kelompok Pohon'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: controller.loadGroups,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editGroup(context),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.bgMain,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Grup'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }
        if (controller.groups.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada kelompok pohon.',
              style: TextStyle(color: AppColors.mutedText),
            ),
          );
        }
        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: controller.loadGroups,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: controller.groups.length,
            itemBuilder: (context, index) {
              final group = controller.groups[index];
              final id =
                  int.tryParse((group['id_t_groups'] ?? '').toString()) ?? 0;
              return Card(
                color: AppColors.cardSurface,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  title: Text(
                    (group['group_name'] ?? 'Kelompok').toString(),
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'ID #$id • ${group['species'] ?? '-'} • ${group['location_name'] ?? 'Lokasi #${group['id_p_location'] ?? '-'}'}\n'
                    'Pohon: ${group['total_planted'] ?? 0} • Hidup: ${group['alive_count'] ?? 0}',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.5,
                    ),
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        _editGroup(context, group);
                      } else if (action == 'delete' && id > 0) {
                        _confirmDelete(context, id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Future<void> _editGroup(
    BuildContext context, [
    Map<String, dynamic>? group,
  ]) async {
    final controllers = <String, TextEditingController>{
      'id_p_location': TextEditingController(
        text: (group?['id_p_location'] ?? '').toString(),
      ),
      'group_name': TextEditingController(
        text: (group?['group_name'] ?? '').toString(),
      ),
      'species': TextEditingController(
        text: (group?['species'] ?? '').toString(),
      ),
      'center_lat': TextEditingController(
        text: (group?['center_lat'] ?? '').toString(),
      ),
      'center_lng': TextEditingController(
        text: (group?['center_lng'] ?? '').toString(),
      ),
      'planted_at': TextEditingController(
        text:
            (group?['planted_at'] ??
                    DateTime.now().toIso8601String().replaceFirst('T', ' '))
                .toString()
                .split('.')
                .first,
      ),
    };

    try {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.bgMain,
          title: Text(group == null ? 'Tambah Kelompok' : 'Ubah Kelompok'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(controllers['id_p_location']!, 'ID Lokasi'),
                _field(controllers['group_name']!, 'Nama Kelompok'),
                _field(controllers['species']!, 'Spesies'),
                _field(controllers['center_lat']!, 'Latitude'),
                _field(controllers['center_lng']!, 'Longitude'),
                _field(
                  controllers['planted_at']!,
                  'Waktu Tanam (YYYY-MM-DD HH:mm:ss)',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final locationId = int.tryParse(
                  controllers['id_p_location']!.text.trim(),
                );
                final latitude = double.tryParse(
                  controllers['center_lat']!.text.trim(),
                );
                final longitude = double.tryParse(
                  controllers['center_lng']!.text.trim(),
                );
                final name = controllers['group_name']!.text.trim();
                final species = controllers['species']!.text.trim();
                final plantedAt = controllers['planted_at']!.text.trim();
                if (locationId == null ||
                    locationId <= 0 ||
                    latitude == null ||
                    longitude == null ||
                    name.isEmpty ||
                    species.isEmpty ||
                    plantedAt.isEmpty) {
                  Get.snackbar('Validasi', 'Lengkapi semua data kelompok.');
                  return;
                }
                Navigator.pop(dialogContext, {
                  if (group != null) 'id_t_groups': group['id_t_groups'],
                  'id_p_location': locationId,
                  'group_name': name,
                  'species': species,
                  'center_lat': latitude,
                  'center_lng': longitude,
                  'planted_at': plantedAt,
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
      if (result != null) {
        await controller.saveGroup(result);
      }
    } finally {
      for (final field in controllers.values) {
        field.dispose();
      }
    }
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: AppColors.dark),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: const Text('Hapus kelompok?'),
        content: const Text(
          'Kelompok yang masih memiliki pohon atau log tidak dapat dihapus.',
        ),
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
      await controller.deleteGroup(id);
    }
  }
}
