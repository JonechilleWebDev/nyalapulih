// lib/app/modules/trees/controllers/plant_tree_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyalapulih/app/core/service/field_capture_service.dart';
import 'package:nyalapulih/data/repositories/trees_repository.dart';

class PlantTreeController extends GetxController {
  final TreesRepository repository;
  final FieldCaptureService captureService;

  PlantTreeController({
    required this.repository,
    FieldCaptureService? captureService,
  }) : captureService = captureService ?? FieldCaptureService();

  final treeCodeController = TextEditingController();
  final groupNameController = TextEditingController();
  final speciesController = TextEditingController();
  final notesController = TextEditingController();

  final createNewGroup = true.obs;
  final selectedLocationId = 1.obs; // Sesuaikan dengan dropdown lokasi tanam
  final selectedGroupId = RxnInt();
  final selectedTempGroupId = RxnString();
  final selectedGroupName = ''.obs;
  final availableGroups = <Map<String, dynamic>>[].obs;
  Map<String, dynamic>? presetGroup;

  final isCapturing = false.obs;
  final isSubmitting = false.obs;
  final captureResult = Rxn<FieldCaptureResult>();

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map && arguments['presetGroup'] is Map) {
      presetGroup = Map<String, dynamic>.from(arguments['presetGroup'] as Map);
      final group = presetGroup!;
      final groupId = int.tryParse((group['id_t_groups'] ?? '').toString());
      createNewGroup.value = false;
      selectedGroupId.value = groupId;
      selectedTempGroupId.value = groupId == null
          ? (group['temp_group_id'] ?? group['id_t_groups'])?.toString()
          : null;
      selectedGroupName.value = (group['group_name'] ?? '').toString();
      groupNameController.text = selectedGroupName.value;
      speciesController.text = (group['species'] ?? '').toString();
      selectedLocationId.value =
          int.tryParse((group['id_p_location'] ?? 1).toString()) ?? 1;
    }
    loadGroups();
  }

  Future<void> loadGroups() async {
    try {
      availableGroups.assignAll(await repository.loadTreeGroups());
    } catch (error) {
      Get.snackbar(
        'Gagal Memuat Kelompok',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void selectGroup(Map<String, dynamic>? group) {
    if (group == null) {
      selectedGroupId.value = null;
      selectedTempGroupId.value = null;
      selectedGroupName.value = '';
      speciesController.clear();
      return;
    }
    final groupId = int.tryParse((group['id_t_groups'] ?? '').toString());
    selectedGroupId.value = groupId;
    selectedTempGroupId.value = groupId == null
        ? (group['temp_group_id'] ?? group['id_t_groups'])?.toString()
        : null;
    selectedGroupName.value = (group['group_name'] ?? '').toString();
    speciesController.text = (group['species'] ?? '').toString();
    selectedLocationId.value =
        int.tryParse((group['id_p_location'] ?? 1).toString()) ?? 1;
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

    final code = treeCodeController.text.trim();
    final species = speciesController.text.trim();
    final groupName = groupNameController.text.trim();
    final capture = captureResult.value;

    if (code.isEmpty) {
      Get.snackbar('Validasi', 'Kode pohon wajib diisi');
      return;
    }
    if (createNewGroup.value && (groupName.isEmpty || species.isEmpty)) {
      Get.snackbar('Validasi', 'Nama grup baru dan jenis bibit wajib diisi');
      return;
    }
    if (!createNewGroup.value &&
        selectedGroupId.value == null &&
        selectedTempGroupId.value == null) {
      Get.snackbar('Validasi', 'Pilih kelompok pohon terlebih dahulu');
      return;
    }
    if (capture == null) {
      Get.snackbar(
        'Validasi',
        'Ambil foto kamera & lokasi GPS terlebih dahulu',
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final sentOnline = await repository.submitNewTree(
        existingGroupId: createNewGroup.value ? null : selectedGroupId.value,
        existingTempGroupId: createNewGroup.value
            ? null
            : selectedTempGroupId.value,
        existingGroupName: selectedGroupName.value,
        locationId: selectedLocationId.value,
        newGroupName: createNewGroup.value ? groupName : null,
        species: species,
        treeCode: code,
        capture: capture,
        initialNotes: notesController.text,
      );

      Get.back(result: true);
      Get.snackbar(
        sentOnline ? 'Berhasil Terkirim' : 'Tersimpan Lokal (Offline)',
        sentOnline
            ? 'Data pohon & foto awal berhasil dikirim ke server.'
            : 'Data masuk antrean sync dan akan dikirim saat online.',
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
    treeCodeController.dispose();
    groupNameController.dispose();
    speciesController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
