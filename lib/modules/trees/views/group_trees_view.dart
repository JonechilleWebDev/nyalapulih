import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/theme/app_colors.dart';
import '../controllers/trees_controller.dart';
import 'trees_view.dart';

class GroupTreesView extends GetView<TreesController> {
  const GroupTreesView({super.key});

  @override
  Widget build(BuildContext context) {
    final group = controller.selectedGroup.value;
    final groupName = (group?['group_name'] ?? 'Kelompok Tanam').toString();

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        title: Text(groupName, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.openPlantTreeForm(
          presetGroup: controller.selectedGroup.value,
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.dark,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Pohon',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        final selected = controller.selectedGroup.value;
        if (selected == null) {
          return const Center(
            child: Text(
              'Pilih kelompok tanam untuk melihat daftar pohon.',
              style: TextStyle(color: AppColors.dark),
            ),
          );
        }
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        final trees = controller.treesInSelectedGroup;
        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: controller.loadTrees,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              _GroupSummaryCard(
                group: selected,
                treeCount: controller.countTreesInGroup(selected),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: controller.setSearchQuery,
                style: const TextStyle(color: AppColors.dark),
                decoration: InputDecoration(
                  hintText: 'Cari kode pohon...',
                  hintStyle: const TextStyle(color: AppColors.mutedText),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.dark,
                  ),
                  filled: true,
                  fillColor: AppColors.cardSurface,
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
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _StatusChip(
                      label: 'Semua',
                      selected: controller.selectedStatus.value == 'semua',
                      onTap: () => controller.setStatusFilter('semua'),
                    ),
                    const SizedBox(width: 8),
                    _StatusChip(
                      label: 'Sehat',
                      selected: controller.selectedStatus.value == 'sehat',
                      onTap: () => controller.setStatusFilter('sehat'),
                    ),
                    const SizedBox(width: 8),
                    _StatusChip(
                      label: 'Butuh Perawatan',
                      selected:
                          controller.selectedStatus.value == 'butuh_perawatan',
                      onTap: () =>
                          controller.setStatusFilter('butuh_perawatan'),
                    ),
                    const SizedBox(width: 8),
                    _StatusChip(
                      label: 'Mati',
                      selected: controller.selectedStatus.value == 'mati',
                      onTap: () => controller.setStatusFilter('mati'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (trees.isEmpty)
                const _EmptyGroupTrees()
              else
                ...trees.map(
                  (tree) => TreeCard(
                    tree: tree,
                    onUpdateStatus: () => controller.openTreeLogForm(tree),
                    onOpenDetail: () => controller.openTreeDetail(tree),
                    onDelete: () =>
                        confirmDeleteTree(context, tree, controller),
                    onEdit: () => editTree(context, tree, controller),
                    onVerify: (status) => controller.verifyTree(tree, status),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _GroupSummaryCard extends StatelessWidget {
  const _GroupSummaryCard({required this.group, required this.treeCount});

  final Map<String, dynamic> group;
  final int treeCount;

  @override
  Widget build(BuildContext context) {
    final plantedAt = (group['planted_at'] ?? '').toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (group['species'] ?? 'Spesies belum diketahui').toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.dark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _SummaryLine(
            label: 'Lokasi lahan',
            value: (group['location_name'] ?? 'Lokasi belum diketahui')
                .toString(),
          ),
          if (plantedAt.isNotEmpty)
            _SummaryLine(label: 'Tanggal tanam', value: plantedAt),
          _SummaryLine(label: 'Total pohon', value: '$treeCount'),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.dark, fontSize: 12),
          ),
        ),
        const Text(': ', style: TextStyle(color: AppColors.dark, fontSize: 12)),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.dark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
    onPressed: onTap,
    backgroundColor: selected ? AppColors.primary : AppColors.sage,
    side: BorderSide(color: AppColors.border),
    label: Text(
      label,
      style: TextStyle(
        color: selected ? AppColors.dark : AppColors.dark,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _EmptyGroupTrees extends StatelessWidget {
  const _EmptyGroupTrees();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: const Column(
      children: [
        Icon(Icons.park_outlined, size: 40, color: AppColors.dark),
        SizedBox(height: 10),
        Text(
          'Belum ada pohon dalam kelompok ini.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
