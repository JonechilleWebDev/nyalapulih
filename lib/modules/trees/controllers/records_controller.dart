import 'dart:io';

import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../data/repositories/trees_repository.dart';
import '../../home/controllers/home_controller.dart';

class RecordsController extends GetxController {
  final TreesRepository repository;

  RecordsController({required this.repository});

  final locations = <Map<String, dynamic>>[].obs;
  final reports = <Map<String, dynamic>>[].obs;
  final isLoadingLocations = true.obs;
  final isLoadingReports = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadLocations();
    loadReports();
  }

  Future<void> loadLocations() async {
    isLoadingLocations.value = true;
    try {
      locations.assignAll(await repository.loadPlantLocations());
    } catch (error) {
      _showError('Gagal Memuat Lokasi', error);
    } finally {
      isLoadingLocations.value = false;
    }
  }

  Future<void> loadReports() async {
    isLoadingReports.value = true;
    try {
      reports.assignAll(await repository.loadReports());
    } catch (error) {
      _showError('Gagal Memuat Laporan', error);
    } finally {
      isLoadingReports.value = false;
    }
  }

  Future<void> saveLocation(Map<String, dynamic> payload) async {
    try {
      if (payload.containsKey('id_p_location')) {
        await repository.updatePlantLocation(payload);
      } else {
        await repository.createPlantLocation(payload);
      }
      await loadLocations();
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Data lokasi berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError('Gagal Menyimpan Lokasi', error);
    }
  }

  Future<void> deleteLocation(int id) async {
    try {
      await repository.deletePlantLocation(id);
      locations.removeWhere(
        (location) =>
            int.tryParse((location['id_p_location'] ?? '').toString()) == id,
      );
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Lokasi berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError('Tidak Dapat Menghapus Lokasi', error);
    }
  }

  Future<void> createReport({
    required int locationId,
    required String title,
    required List<int> pdfBytes,
    required String fileName,
  }) async {
    try {
      await repository.createReport(
        locationId: locationId,
        title: title,
        pdfBytes: pdfBytes,
        fileName: fileName,
      );
      await loadReports();
      Get.snackbar(
        'Berhasil',
        'Laporan PDF berhasil diunggah.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError('Gagal Membuat Laporan', error);
    }
  }

  Future<void> updateReport(Map<String, dynamic> payload) async {
    try {
      await repository.updateReport(payload);
      await loadReports();
      Get.snackbar(
        'Berhasil',
        'Judul laporan berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError('Gagal Memperbarui Laporan', error);
    }
  }

  Future<void> deleteReport(int id) async {
    try {
      await repository.deleteReport(id);
      reports.removeWhere(
        (report) => int.tryParse((report['id_report'] ?? '').toString()) == id,
      );
      Get.snackbar(
        'Berhasil',
        'Laporan berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError('Gagal Menghapus Laporan', error);
    }
  }

  Future<void> downloadReport(int id) async {
    try {
      final bytes = await repository.downloadReport(id);
      final directory = await getApplicationDocumentsDirectory();
      final reportsDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}reports',
      );
      await reportsDirectory.create(recursive: true);
      final file = File(
        '${reportsDirectory.path}${Platform.pathSeparator}laporan-$id.pdf',
      );
      await file.writeAsBytes(bytes, flush: true);
      Get.snackbar(
        'Unduhan Selesai',
        'File disimpan di ${file.path}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } catch (error) {
      _showError('Gagal Mengunduh Laporan', error);
    }
  }

  void _showError(String title, Object error) {
    Get.snackbar(
      title,
      error.toString().replaceFirst('Exception: ', ''),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> _refreshHome() async {
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadHomeData();
    }
  }
}
