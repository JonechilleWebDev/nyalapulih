import 'package:get/get.dart';

import '../../modules/onboarding/views/splash_view.dart';
import '../../modules/onboarding/views/get_started_view.dart';
import '../../modules/activity/views/activity_view.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/register_view.dart';
import '../../modules/home/bindings/home_binding.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/profile/bindings/profile_binding.dart';
import '../../modules/profile/views/profile_view.dart';
import '../../modules/trees/bindings/trees_binding.dart';
import '../../modules/trees/controllers/plant_tree_controller.dart';
import '../../modules/trees/controllers/tree_log_controller.dart';
import '../../modules/trees/views/plant_tree_form_view.dart';
import '../../modules/trees/views/tree_log_form_view.dart';
import '../../modules/trees/views/trees_view.dart';
import '../../modules/trees/views/tree_detail_view.dart';
import '../../modules/trees/controllers/tree_detail_controller.dart';
import '../../modules/trees/controllers/tree_groups_controller.dart';
import '../../modules/trees/views/tree_groups_view.dart';
import '../../modules/trees/views/group_trees_view.dart';
import '../../modules/trees/controllers/records_controller.dart';
import '../../modules/trees/views/records_view.dart';
import '../../data/providers/home_local_provider.dart';
import '../../data/providers/trees_provider.dart';
import '../../data/repositories/trees_repository.dart';
import 'app_routes.dart';

//fix
class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.getStarted, page: () => const GetStartedView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.register, page: () => const RegisterView()),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.trees,
      page: () => const TreesView(),
      binding: TreesBinding(),
    ),
    GetPage(
      name: AppRoutes.plantTree,
      page: () => const PlantTreeFormView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeLocalProvider>()) {
          Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
        }
        if (!Get.isRegistered<TreesProvider>()) {
          Get.lazyPut<TreesProvider>(() => TreesProvider());
        }
        if (!Get.isRegistered<TreesRepository>()) {
          Get.lazyPut<TreesRepository>(
            () => TreesRepository(
              remoteProvider: Get.find<TreesProvider>(),
              localProvider: Get.find<HomeLocalProvider>(),
            ),
          );
        }
        Get.lazyPut<PlantTreeController>(
          () => PlantTreeController(repository: Get.find<TreesRepository>()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.treeLog,
      page: () => const TreeLogFormView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeLocalProvider>()) {
          Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
        }
        if (!Get.isRegistered<TreesProvider>()) {
          Get.lazyPut<TreesProvider>(() => TreesProvider());
        }
        if (!Get.isRegistered<TreesRepository>()) {
          Get.lazyPut<TreesRepository>(
            () => TreesRepository(
              remoteProvider: Get.find<TreesProvider>(),
              localProvider: Get.find<HomeLocalProvider>(),
            ),
          );
        }
        Get.lazyPut<TreeLogController>(
          () => TreeLogController(repository: Get.find<TreesRepository>()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.treeDetail,
      page: () => const TreeDetailView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeLocalProvider>()) {
          Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
        }
        if (!Get.isRegistered<TreesProvider>()) {
          Get.lazyPut<TreesProvider>(() => TreesProvider());
        }
        if (!Get.isRegistered<TreesRepository>()) {
          Get.lazyPut<TreesRepository>(
            () => TreesRepository(
              remoteProvider: Get.find<TreesProvider>(),
              localProvider: Get.find<HomeLocalProvider>(),
            ),
          );
        }
        Get.lazyPut<TreeDetailController>(
          () => TreeDetailController(repository: Get.find<TreesRepository>()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.treeGroups,
      page: () => const TreeGroupsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeLocalProvider>()) {
          Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
        }
        if (!Get.isRegistered<TreesProvider>()) {
          Get.lazyPut<TreesProvider>(() => TreesProvider());
        }
        if (!Get.isRegistered<TreesRepository>()) {
          Get.lazyPut<TreesRepository>(
            () => TreesRepository(
              remoteProvider: Get.find<TreesProvider>(),
              localProvider: Get.find<HomeLocalProvider>(),
            ),
          );
        }
        Get.lazyPut<TreeGroupsController>(
          () => TreeGroupsController(repository: Get.find<TreesRepository>()),
        );
      }),
    ),
    GetPage(name: AppRoutes.groupTrees, page: () => const GroupTreesView()),
    GetPage(
      name: AppRoutes.records,
      page: () => const RecordsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<HomeLocalProvider>()) {
          Get.lazyPut<HomeLocalProvider>(() => HomeLocalProvider());
        }
        if (!Get.isRegistered<TreesProvider>()) {
          Get.lazyPut<TreesProvider>(() => TreesProvider());
        }
        if (!Get.isRegistered<TreesRepository>()) {
          Get.lazyPut<TreesRepository>(
            () => TreesRepository(
              remoteProvider: Get.find<TreesProvider>(),
              localProvider: Get.find<HomeLocalProvider>(),
            ),
          );
        }
        Get.lazyPut<RecordsController>(
          () => RecordsController(repository: Get.find<TreesRepository>()),
        );
      }),
    ),
    GetPage(name: AppRoutes.activity, page: () => const ActivityView()),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
  ];
}
