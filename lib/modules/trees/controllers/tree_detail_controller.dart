import 'package:get/get.dart';

import '../../../../data/models/tree_log_model.dart';
import '../../../../data/models/tree_model.dart';
import '../../../../data/repositories/trees_repository.dart';
import '../../../../app/routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';

class TreeDetailController extends GetxController {
  final TreesRepository repository;

  TreeDetailController({required this.repository});

  late final TreeModel tree;
  final logs = <TreeLogModel>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    tree = Get.arguments['tree'] as TreeModel;
    loadLogs();
  }

  Future<void> loadLogs() async {
    isLoading.value = true;
    try {
      logs.assignAll(await repository.loadTreeLogs(tree.id));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openLogForm() async {
    final result = await Get.toNamed(
      AppRoutes.treeLog,
      arguments: {
        'id_tree': tree.id,
        'tree_code': tree.treeCode,
        'species': tree.species,
        'group_name': tree.groupName,
      },
    );
    if (result == true) {
      await loadLogs();
    }
  }

  Future<void> deleteLog(TreeLogModel log) async {
    final id = int.tryParse(log.id);
    if (id == null || log.syncStatus == 'local') {
      Get.snackbar(
        'Tidak Dapat Menghapus',
        'Log lokal harus disinkronkan sebelum dapat dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await repository.deleteTreeLog(id);
      logs.removeWhere((item) => item.id == log.id);
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Log pemantauan dan foto terkait berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Gagal Menghapus Log',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> updateLog(Map<String, dynamic> payload) async {
    try {
      await repository.updateTreeLog(payload);
      await loadLogs();
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Log pemantauan berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Gagal Memperbarui Log',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> verifyLog(TreeLogModel log, String status) async {
    final id = int.tryParse(log.id);
    if (id == null) return;
    try {
      await repository.verifyTreeLog({
        'id_t_logs': id,
        'verification_status': status,
      });
      await loadLogs();
      await _refreshHome();
      Get.snackbar(
        'Berhasil',
        'Status verifikasi log diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Gagal Memverifikasi',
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
