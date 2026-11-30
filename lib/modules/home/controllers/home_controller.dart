// lib/app/modules/home/controllers/home_controller.dart
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../data/models/home_summary_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/repositories/home_repository.dart';
import '../../trees/controllers/trees_controller.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final HomeRepository repository;
  final Connectivity connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  HomeController({required this.repository, Connectivity? connectivity})
    : connectivity = connectivity ?? Connectivity();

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
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
      onError: (Object error) {
        isOnline.value = false;
        Get.snackbar(
          'Status Koneksi Tidak Tersedia',
          error.toString(),
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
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
    var shouldSync = false;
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
      shouldSync = dashboard.isOnline && dashboard.pendingSyncCount > 0;
    } finally {
      isLoading.value = false;
    }
    if (shouldSync) {
      unawaited(syncNow(showFeedback: false));
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasConnection = results.any(
      (result) => result != ConnectivityResult.none,
    );
    isOnline.value = hasConnection;
    if (!hasConnection) return;

    if (pendingSyncCount.value > 0) {
      unawaited(syncNow(showFeedback: false));
    } else {
      unawaited(loadHomeData());
    }
  }

  Future<void> _checkConnectionOnResume() async {
    try {
      _onConnectivityChanged(await connectivity.checkConnectivity());
    } catch (error) {
      isOnline.value = false;
      Get.snackbar(
        'Status Koneksi Tidak Tersedia',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkConnectionOnResume());
    }
  }

  Future<void> syncNow({bool showFeedback = true}) async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    var retryPendingSync = false;
    try {
      final result = await repository.syncNow();
      summary.value = result.summary;
      isOnline.value = result.isOnline;
      pendingSyncCount.value = result.pendingSyncCount;
      retryPendingSync = result.isOnline && result.pendingSyncCount > 0;

      if (Get.isRegistered<TreesController>()) {
        await Get.find<TreesController>().loadTrees();
      }

      if (showFeedback) {
        Get.snackbar(
          'Sinkronisasi Selesai',
          result.pendingSyncCount == 0
              ? 'Semua data lokal berhasil dikirim ke server.'
              : 'Data baru masih menunggu giliran sinkronisasi.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      isOnline.value = false;
      if (showFeedback) {
        Get.snackbar(
          'Sinkronisasi Tertunda',
          e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isSyncing.value = false;
      if (retryPendingSync) {
        unawaited(
          Future<void>.delayed(
            const Duration(milliseconds: 250),
            () => syncNow(showFeedback: false),
          ),
        );
      }
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_connectivitySubscription?.cancel());
    super.onClose();
  }
}
