import 'package:get/get.dart';

import '../../../../data/repositories/trees_repository.dart';
import '../../home/controllers/home_controller.dart';

class TreeGroupsController extends GetxController {
  final TreesRepository repository;

  TreeGroupsController({required this.repository});

  final groups = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadGroups();
  }

  Future<void> loadGroups() async {
    isLoading.value = true;
    try {
      groups.assignAll(await repository.loadTreeGroups());
    } catch (error) {
      Get.snackbar(
        'Gagal Memuat Grup',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveGroup(Map<String, dynamic> payload) async {
    if (isSaving.value) return;
    isSaving.value = true;
    try {
      if (payload.containsKey('id_t_groups')) {
        await repository.updateTreeGroup(payload);
      } else {
        await repository.createTreeGroup(payload);
      }
      await loadGroups();
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Data kelompok pohon berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Gagal Menyimpan',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteGroup(int id) async {
    try {
      await repository.deleteTreeGroup(id);
      groups.removeWhere(
        (group) => int.tryParse((group['id_t_groups'] ?? '').toString()) == id,
      );
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Kelompok pohon berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Tidak Dapat Menghapus',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _refreshHome() async {
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadHomeData();
    }
  }
}
