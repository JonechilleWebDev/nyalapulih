import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../data/models/tree_model.dart';
import '../../../../data/repositories/trees_repository.dart';
import '../../home/controllers/home_controller.dart';

class TreesController extends GetxController {
  final TreesRepository repository;

  TreesController({required this.repository});

  final isLoading = true.obs;
  final isOnline = true.obs;
  final selectedStatus = 'semua'.obs;
  final searchQuery = ''.obs;
  final groupSearchQuery = ''.obs;

  final trees = <TreeModel>[].obs;
  final groups = <Map<String, dynamic>>[].obs;
  final selectedGroup = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadTrees();
  }

  List<TreeModel> get filteredTrees {
    final query = searchQuery.value.trim().toLowerCase();
    final status = selectedStatus.value;

    return trees.where((tree) {
      final matchesStatus = status == 'semua' || tree.currentStatus == status;
      final matchesQuery =
          query.isEmpty ||
          tree.treeCode.toLowerCase().contains(query) ||
          tree.species.toLowerCase().contains(query) ||
          tree.groupName.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  List<Map<String, dynamic>> get filteredGroups {
    final query = groupSearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return groups.toList();
    return groups.where((group) {
      return [
        group['group_name'],
        group['species'],
        group['location_name'],
      ].any((value) => (value ?? '').toString().toLowerCase().contains(query));
    }).toList();
  }

  List<TreeModel> get treesInSelectedGroup {
    final group = selectedGroup.value;
    if (group == null) return [];
    final query = searchQuery.value.trim().toLowerCase();
    final status = selectedStatus.value;
    return trees.where((tree) {
      final matchesGroup = _treeMatchesGroup(tree, group);
      final matchesStatus = status == 'semua' || tree.currentStatus == status;
      final matchesQuery =
          query.isEmpty || tree.treeCode.toLowerCase().contains(query);
      return matchesGroup && matchesStatus && matchesQuery;
    }).toList();
  }

  int countTreesInGroup(Map<String, dynamic> group) =>
      trees.where((tree) => _treeMatchesGroup(tree, group)).length;

  bool _treeMatchesGroup(TreeModel tree, Map<String, dynamic> group) {
    final rawGroupId = group['id_t_groups'];
    final groupId = int.tryParse((rawGroupId ?? '').toString());
    if (groupId != null && groupId > 0 && tree.groupId == groupId) {
      return true;
    }

    final tempGroupId = (group['temp_group_id'] ?? rawGroupId ?? '').toString();
    if (tempGroupId.isNotEmpty && tree.tempGroupId == tempGroupId) {
      return true;
    }

    final isLocal = group['sync_status'] == 'local' || groupId == null;
    final groupName = (group['group_name'] ?? '').toString().trim();
    return isLocal &&
        groupName.isNotEmpty &&
        tree.groupName.trim().toLowerCase() == groupName.toLowerCase();
  }

  Future<void> loadTrees() async {
    isLoading.value = true;
    try {
      final results = await Future.wait<Object>([
        repository.loadTrees(),
        repository.loadTreeGroups(),
      ]);
      final treeResult = results[0] as TreesLoadResult;
      trees.assignAll(treeResult.trees);
      groups.assignAll(results[1] as List<Map<String, dynamic>>);
      isOnline.value = treeResult.isOnline;
    } finally {
      isLoading.value = false;
    }
  }

  void setGroupSearchQuery(String query) {
    groupSearchQuery.value = query;
  }

  void setStatusFilter(String status) {
    selectedStatus.value = status;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  Future<void> openPlantTreeForm({Map<String, dynamic>? presetGroup}) async {
    final result = await Get.toNamed(
      AppRoutes.plantTree,
      arguments: {'presetGroup': presetGroup},
    );
    if (result == true) {
      await _refreshAll();
    }
  }

  Future<void> openTreeLogForm(TreeModel tree) async {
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
      await _refreshAll();
    }
  }

  Future<void> openTreeDetail(TreeModel tree) async {
    await Get.toNamed(AppRoutes.treeDetail, arguments: {'tree': tree});
    await _refreshAll();
  }

  Future<void> openGroupTrees(Map<String, dynamic> group) async {
    selectedGroup.value = group;
    searchQuery.value = '';
    selectedStatus.value = 'semua';
    await Get.toNamed(AppRoutes.groupTrees);
    await _refreshAll();
  }

  Future<void> openGroupManagement() async {
    await Get.toNamed(AppRoutes.treeGroups);
    await _refreshAll();
  }

  Future<void> openRecordsManagement() async {
    await Get.toNamed(AppRoutes.records);
  }

  Future<void> deleteTree(TreeModel tree) async {
    final id = int.tryParse(tree.id);
    if (id == null || tree.syncStatus == 'local') {
      Get.snackbar(
        'Tidak Dapat Menghapus',
        'Pohon lokal harus disinkronkan sebelum dapat dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await repository.deleteTree(id);
      await _refreshAll();
      Get.snackbar(
        'Berhasil',
        'Data pohon berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Tidak Dapat Menghapus Pohon',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> updateTree(Map<String, dynamic> payload) async {
    try {
      await repository.updateTree(payload);
      await _refreshAll();
      Get.snackbar(
        'Berhasil',
        'Data pohon berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Gagal Memperbarui Pohon',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> verifyTree(TreeModel tree, String status) async {
    final id = int.tryParse(tree.id);
    if (id == null) return;
    try {
      await repository.verifyTree({
        'id_tree': id,
        'verification_status': status,
      });
      await _refreshAll();
      Get.snackbar(
        'Berhasil',
        'Status verifikasi pohon diperbarui.',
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

  Future<void> _refreshAll() async {
    await loadTrees();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadHomeData();
    }
  }
}
