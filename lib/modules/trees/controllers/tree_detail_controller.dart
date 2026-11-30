import 'package:get/get.dart';

import '../../../../data/models/tree_log_model.dart';
import '../../../../data/models/tree_model.dart';
import '../../../../data/repositories/trees_repository.dart';
import '../../../../app/routes/app_routes.dart';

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
}
