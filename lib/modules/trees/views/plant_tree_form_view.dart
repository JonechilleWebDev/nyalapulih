// lib/app/modules/trees/views/plant_tree_form_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyalapulih/app/core/theme/app_colors.dart';
import 'package:nyalapulih/shared/widgets/capture_preview_card.dart';

import '../controllers/plant_tree_controller.dart';

class PlantTreeFormView extends GetView<PlantTreeController> {
  const PlantTreeFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: const Text('Tanam Pohon Baru')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 1. Pemicu Kamera & GPS + Preview
            CapturePreviewCard(
              captureResult: controller.captureResult.value,
              isCapturing: controller.isCapturing.value,
              onCapturePressed: controller.capturePhotoAndGps,
            ),
            const SizedBox(height: 16),

            // 2. Mode Grup Tanam
            if (controller.presetGroup == null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Buat Kelompok Tanam Baru',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                value: controller.createNewGroup.value,
                onChanged: (val) {
                  controller.createNewGroup.value = val;
                  if (val) controller.selectGroup(null);
                },
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.groups_2_rounded, color: AppColors.dark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kelompok: ${controller.selectedGroupName.value}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),

            if (controller.createNewGroup.value) ...[
              TextField(
                controller: controller.groupNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Grup Tanam (contoh: Klaster Cemara A2)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.speciesController,
                decoration: const InputDecoration(
                  labelText: 'Jenis Bibit / Spesies (contoh: Cemara Gunung)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ] else if (controller.presetGroup == null) ...[
              Obx(() {
                final selectedValue =
                    controller.selectedTempGroupId.value ??
                    controller.selectedGroupId.value?.toString();
                return DropdownButtonFormField<String>(
                  initialValue: selectedValue,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Kelompok Tanam',
                    border: OutlineInputBorder(),
                  ),
                  items: controller.availableGroups.map((group) {
                    final value =
                        (group['temp_group_id'] ?? group['id_t_groups'] ?? '')
                            .toString();
                    return DropdownMenuItem(
                      value: value,
                      child: Text(
                        '${group['group_name'] ?? 'Kelompok'} • ${group['species'] ?? '-'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    final group = controller.availableGroups.firstWhere(
                      (item) =>
                          (item['temp_group_id'] ?? item['id_t_groups'] ?? '')
                              .toString() ==
                          value,
                    );
                    controller.selectGroup(group);
                  },
                );
              }),
              const SizedBox(height: 12),
            ],

            // 3. Identitas Pohon
            TextField(
              controller: controller.treeCodeController,
              decoration: const InputDecoration(
                labelText: 'Kode Pohon (contoh: PHN-015)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan Penanaman Awal (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // 4. Tombol Simpan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.bgMain,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  controller.isSubmitting.value
                      ? 'Menyimpan...'
                      : 'Simpan Data Penanaman',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
