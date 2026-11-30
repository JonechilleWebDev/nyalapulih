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

  final trees = <TreeModel>[].obs;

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

  Future<void> loadTrees() async {
    isLoading.value = true;
    try {
      final result = await repository.loadTrees();
      trees.assignAll(result.trees);
      isOnline.value = result.isOnline;
    } finally {
      isLoading.value = false;
    }
  }

  void setStatusFilter(String status) {
    selectedStatus.value = status;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  Future<void> openPlantTreeForm() async {
    final result = await Get.toNamed(AppRoutes.plantTree);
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
  }

  Future<void> _refreshAll() async {
    await loadTrees();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadHomeData();
    }
  }
}
