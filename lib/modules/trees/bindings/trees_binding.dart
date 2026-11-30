import 'package:get/get.dart';

import '../../../../data/providers/home_local_provider.dart';
import '../../../../data/providers/trees_provider.dart';
import '../../../../data/repositories/trees_repository.dart';
import '../controllers/trees_controller.dart';

class TreesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
    Get.lazyPut<TreesProvider>(() => TreesProvider());
    Get.lazyPut<TreesRepository>(
      () => TreesRepository(
        remoteProvider: Get.find<TreesProvider>(),
        localProvider: Get.find<HomeLocalProvider>(),
      ),
    );
    Get.lazyPut<TreesController>(
      () => TreesController(repository: Get.find<TreesRepository>()),
    );
  }
}
