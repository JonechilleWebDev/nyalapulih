import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/theme/app_colors.dart';
import '../../../../data/models/tree_model.dart';
import '../controllers/trees_controller.dart';

class TreesView extends GetView<TreesController> {
  const TreesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openPlantTreeForm,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.dark,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tanam Pohon',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: controller.loadTrees,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kelompok Tanam',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: AppColors.dark,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Pilih kelompok untuk melihat pohon di dalamnya',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(
                              () => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sage,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${controller.groups.length} Grup',
                                  style: const TextStyle(
                                    color: AppColors.dark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            IconButton(
                              tooltip: 'Kelola kelompok',
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(),
                              onPressed: controller.openGroupManagement,
                              icon: const Icon(
                                Icons.groups_2_outlined,
                                color: AppColors.dark,
                                size: 22,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Kelola lokasi dan laporan',
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(),
                              onPressed: controller.openRecordsManagement,
                              icon: const Icon(
                                Icons.folder_open_outlined,
                                color: AppColors.dark,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: controller.setGroupSearchQuery,
                      style: const TextStyle(color: AppColors.dark),
                      decoration: InputDecoration(
                        hintText: 'Cari nama grup, spesies, atau lokasi...',
                        hintStyle: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.dark,
                        ),
                        filled: true,
                        fillColor: AppColors.cardSurface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  }

                  final items = controller.filteredGroups;
                  if (items.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.groups_2_outlined,
                                size: 44,
                                color: AppColors.accent,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada kelompok tanam',
                                style: TextStyle(
                                  color: AppColors.dark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Gunakan kelola grup, atau buat grup baru saat mulai menanam pohon.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final group = items[index];
                      return _GroupCard(
                        group: group,
                        treeCount: controller.countTreesInGroup(group),
                        onTap: () => controller.openGroupTrees(group),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.treeCount,
    required this.onTap,
  });

  final Map<String, dynamic> group;
  final int treeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLocal = group['sync_status'] == 'local';
    final plantedAt = (group['planted_at'] ?? '').toString();
    return Card(
      color: AppColors.cardSurface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.groups_2_rounded,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (group['group_name'] ?? 'Kelompok Tanam').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${group['species'] ?? 'Spesies belum diketahui'} • ${group['location_name'] ?? 'Lokasi belum diketahui'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    if (plantedAt.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Tanam: $plantedAt',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: [
                        _GroupBadge(
                          label: '$treeCount Pohon',
                          background: AppColors.sage,
                        ),
                        _GroupBadge(
                          label: isLocal ? 'Lokal' : 'Tersinkron',
                          background: isLocal
                              ? AppColors.sage
                              : AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: AppColors.dark),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupBadge extends StatelessWidget {
  const _GroupBadge({required this.label, required this.background});

  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.dark,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

Future<void> confirmDeleteTree(
  BuildContext context,
  TreeModel tree,
  TreesController controller,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.bgMain,
      title: const Text('Hapus pohon?'),
      content: Text(
        'Data ${tree.treeCode} akan dihapus. Tindakan ini tidak dapat dibatalkan.',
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
    await controller.deleteTree(tree);
  }
}

Future<void> editTree(
  BuildContext context,
  TreeModel tree,
  TreesController controller,
) async {
  final fields = <String, TextEditingController>{
    'tree_code': TextEditingController(text: tree.treeCode),
    'id_t_groups': TextEditingController(text: tree.groupId.toString()),
    'latitude': TextEditingController(text: tree.latitude.toString()),
    'longitude': TextEditingController(text: tree.longitude.toString()),
    'planted_at': TextEditingController(text: tree.plantedAt),
  };
  try {
    final payload = await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: const Text('Ubah Data Pohon'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.entries
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: entry.value,
                      style: const TextStyle(color: AppColors.dark),
                      decoration: InputDecoration(
                        labelText: switch (entry.key) {
                          'tree_code' => 'Kode pohon',
                          'id_t_groups' => 'ID kelompok',
                          'latitude' => 'Latitude',
                          'longitude' => 'Longitude',
                          _ => 'Waktu tanam',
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
              final groupId = int.tryParse(fields['id_t_groups']!.text.trim());
              final lat = double.tryParse(fields['latitude']!.text.trim());
              final lng = double.tryParse(fields['longitude']!.text.trim());
              if (groupId == null ||
                  groupId <= 0 ||
                  lat == null ||
                  lng == null ||
                  fields['tree_code']!.text.trim().isEmpty ||
                  fields['planted_at']!.text.trim().isEmpty) {
                Get.snackbar('Validasi', 'Periksa kembali semua data pohon.');
                return;
              }
              Navigator.pop(dialogContext, {
                'id_tree': int.tryParse(tree.id),
                'id_t_groups': groupId,
                'tree_code': fields['tree_code']!.text.trim(),
                'latitude': lat,
                'longitude': lng,
                'planted_at': fields['planted_at']!.text.trim(),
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
      await controller.updateTree(payload);
    }
  } finally {
    for (final field in fields.values) {
      field.dispose();
    }
  }
}

class TreeCard extends StatelessWidget {
  const TreeCard({
    super.key,
    required this.tree,
    required this.onUpdateStatus,
    required this.onOpenDetail,
    required this.onDelete,
    required this.onEdit,
    required this.onVerify,
  });

  final TreeModel tree;
  final VoidCallback onUpdateStatus;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final ValueChanged<String> onVerify;

  Color _statusColor(String status) {
    switch (status) {
      case 'sehat':
        return Colors.green;
      case 'butuh_perawatan':
        return Colors.orange;
      case 'mati':
        return Colors.red;
      default:
        return AppColors.mutedText;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'sehat':
        return 'Sehat';
      case 'butuh_perawatan':
        return 'Butuh Perawatan';
      case 'mati':
        return 'Mati';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocal = tree.syncStatus == 'local';
    final statusColor = _statusColor(tree.currentStatus);

    return InkWell(
      onTap: onOpenDetail,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.park_rounded,
                    color: AppColors.accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tree.treeCode} • ${tree.species}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tree.groupName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (!isLocal)
                  PopupMenuButton<String>(
                    tooltip: 'Aksi pohon',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: AppColors.dark,
                    ),
                    onSelected: (action) {
                      if (action == 'edit') onEdit();
                      if (action == 'delete') onDelete();
                      if (action == 'approve') onVerify('approved');
                      if (action == 'reject') onVerify('rejected');
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Ubah pohon'),
                      ),
                      if (tree.verificationStatus == 'pending') ...[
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
                        child: Text('Hapus pohon'),
                      ),
                    ],
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isLocal
                        ? Colors.orange.withValues(alpha: 0.15)
                        : Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isLocal ? 'Lokal' : 'Tersinkron',
                    style: TextStyle(
                      color: isLocal
                          ? Colors.orange.shade800
                          : Colors.green.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _statusLabel(tree.currentStatus),
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '(${tree.latitude.toStringAsFixed(4)}, ${tree.longitude.toStringAsFixed(4)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onUpdateStatus,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.dark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Pantau',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
