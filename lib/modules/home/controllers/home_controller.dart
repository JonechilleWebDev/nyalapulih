// lib/app/modules/home/controllers/home_controller.dart
import 'package:get/get.dart';

import '../../../../data/models/home_summary_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/repositories/home_repository.dart';
import '../../trees/controllers/trees_controller.dart';

class HomeController extends GetxController {
  final HomeRepository repository;

  HomeController({required this.repository});

  final selectedIndex = 0.obs;
  final isLoading = true.obs;
  final isSyncing = false.obs;
  final isOnline = true.obs;
  final pendingSyncCount = 0.obs;

  final currentUser = Rxn<UserModel>();
  final summary = HomeSummaryModel.empty().obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  void goToTreesTab() {
    selectedIndex.value = 1;
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    try {
      final userFuture = repository.getCurrentUser();
      final dashboardFuture = repository.loadDashboard();

      final user = await userFuture;
      final dashboard = await dashboardFuture;

      if (user != null) {
        currentUser.value = user;
      }
      summary.value = dashboard.summary;
      isOnline.value = dashboard.isOnline;
      pendingSyncCount.value = dashboard.pendingSyncCount;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncNow() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final result = await repository.syncNow();
      summary.value = result.summary;
      isOnline.value = result.isOnline;
      pendingSyncCount.value = result.pendingSyncCount;

      if (Get.isRegistered<TreesController>()) {
        await Get.find<TreesController>().loadTrees();
      }

      Get.snackbar(
        'Sinkronisasi Selesai',
        'Semua data lokal berhasil dikirim ke server.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      isOnline.value = false;
      Get.snackbar(
        'Sinkronisasi Tertunda',
        'Perangkat masih offline atau server belum terjangkau.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSyncing.value = false;
    }
  }
}