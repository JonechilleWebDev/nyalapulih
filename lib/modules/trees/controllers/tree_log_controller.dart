// lib/app/modules/trees/controllers/tree_log_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyalapulih/app/core/service/field_capture_service.dart';
import 'package:nyalapulih/data/repositories/trees_repository.dart';

class TreeLogController extends GetxController {
  final TreesRepository repository;
  final FieldCaptureService captureService;

  TreeLogController({
    required this.repository,
    FieldCaptureService? captureService,
  }) : captureService = captureService ?? FieldCaptureService();

  // Dikirim lewat Get.arguments saat membuka form dari Detail Pohon
  late final int treeId;
  late final String treeCode;
  late final String species;
  late final String groupName;

  final heightController = TextEditingController();
  final notesController = TextEditingController();

  final healthStatus = 'sehat'.obs; // 'sehat' | 'butuh_perawatan' | 'mati'
  final isCapturing = false.obs;
  final isSubmitting = false.obs;
  final captureResult = Rxn<FieldCaptureResult>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    treeId = int.tryParse((args['id_tree'] ?? 0).toString()) ?? 0;
    treeCode = (args['tree_code'] ?? 'PHN-000').toString();
    species = (args['species'] ?? '-').toString();
    groupName = (args['group_name'] ?? 'Tanpa Grup').toString();
  }

  Future<void> capturePhotoAndGps() async {
    if (isCapturing.value) return;
    isCapturing.value = true;
    try {
      final result = await captureService.capturePhotoAndLocation();
      if (result != null) {
        captureResult.value = result;
      }
    } catch (e) {
      Get.snackbar(
        'Gagal Mengambil Bukti',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCapturing.value = false;
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;

    final capture = captureResult.value;
    if (capture == null) {
      Get.snackbar('Validasi', 'Ambil foto kamera & lokasi GPS terlebih dahulu');
      return;
    }

    int? heightCm;
    if (heightController.text.trim().isNotEmpty) {
      heightCm = int.tryParse(heightController.text.trim());
      if (heightCm == null || heightCm < 0) {
        Get.snackbar('Validasi', 'Tinggi pohon harus berupa angka cm valid');
        return;
      }
    }

    isSubmitting.value = true;
    try {
      final sentOnline = await repository.submitTreeLog(
        treeId: treeId,
        treeCode: treeCode,
        species: species,
        groupName: groupName,
        healthStatus: healthStatus.value,
        heightCm: heightCm,
        notes: notesController.text,
        capture: capture,
      );

      Get.back(result: true);
      Get.snackbar(
        sentOnline ? 'Log Terkirim' : 'Log Tersimpan Lokal',
        sentOnline
            ? 'Pemantauan berhasil dikirim dan menunggu verifikasi.'
            : 'Pemantauan masuk antrean sync offline.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Menyimpan',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    heightController.dispose();
    notesController.dispose();
    super.onClose();
  }
}