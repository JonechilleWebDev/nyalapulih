// lib/app/modules/home/bindings/home_binding.dart
import 'package:get/get.dart';
import 'package:nyalapulih/modules/profile/controllers/profile_controller.dart';

import '../../../../data/providers/auth_provider.dart';
import '../../../../data/providers/home_local_provider.dart';
import '../../../../data/providers/home_provider.dart';
import '../../../../data/providers/trees_provider.dart';
import '../../../../data/repositories/home_repository.dart';
import '../../../../data/repositories/trees_repository.dart';
import '../../trees/controllers/trees_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthProvider>(() => AuthProvider());
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<HomeProvider>(() => HomeProvider());
    Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
    Get.lazyPut<HomeRepository>(
      () => HomeRepository(
        remoteProvider: Get.find<HomeProvider>(),
        localProvider: Get.find<HomeLocalProvider>(),
        authProvider: Get.find<AuthProvider>(),
      ),
    );
    Get.lazyPut<HomeController>(
      () => HomeController(repository: Get.find<HomeRepository>()),
    );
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