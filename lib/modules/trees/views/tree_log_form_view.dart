// lib/app/modules/trees/views/tree_log_form_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyalapulih/app/core/theme/app_colors.dart';
import 'package:nyalapulih/shared/widgets/capture_preview_card.dart';

import '../controllers/tree_log_controller.dart';

class TreeLogFormView extends GetView<TreeLogController> {
  const TreeLogFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text('Pemantauan ${controller.treeCode}')),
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

            // 2. Pilihan Status Kesehatan
            const Text(
              'Status Kesehatan Pohon',
              style: TextStyle(
                color: AppColors.dark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _statusChip('sehat', 'Sehat'),
                _statusChip('butuh_perawatan', 'Butuh Perawatan'),
                _statusChip('mati', 'Mati'),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Tinggi & Catatan Perawatan
            TextField(
              controller: controller.heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tinggi Pohon saat ini (cm)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan Kondisi / Perawatan',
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
                      : 'Simpan Log Pemantauan',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String value, String label) {
    final selected = controller.healthStatus.value == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      onSelected: (_) => controller.healthStatus.value = value,
    );
  }
}