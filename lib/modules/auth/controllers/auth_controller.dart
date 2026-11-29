import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository repository;

  AuthController(this.repository);

  // ── Text Controllers ──────────────────────────────────
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final organizationController = TextEditingController();

  // ── Form Keys ─────────────────────────────────────────
  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  // ── Observables ───────────────────────────────────────
  final isLoginPasswordHidden = true.obs;
  final isRegisterPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  final isLoading = false.obs;

  /// Pesan error yang ditampilkan di dalam card form.
  final errorMessage = ''.obs;

  /// Flash message sukses (untuk register → login).
  final successMessage = ''.obs;

  // ── Toggles ───────────────────────────────────────────
  void toggleLoginPassword() => isLoginPasswordHidden.toggle();
  void toggleRegisterPassword() => isRegisterPasswordHidden.toggle();
  void toggleConfirmPassword() => isConfirmPasswordHidden.toggle();

  // ── Validators ────────────────────────────────────────
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    if (value != passwordController.text) {
      return 'Password tidak cocok';
    }
    return null;
  }

  String? validateOrganization(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Organisasi tidak boleh kosong';
    }
    return null;
  }

  // ═════════════════════════════════════════════════════
  //  REGISTER → POST ke server
  // ═════════════════════════════════════════════════════
  Future<void> register() async {
    errorMessage.value = '';
    if (!registerFormKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final error = await repository.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        organization: organizationController.text.trim(),
      );

      if (error != null) {
        errorMessage.value = error;
        return;
      }

      // Bersihkan form
      nameController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      organizationController.clear();
      errorMessage.value = '';

      // Simpan flash message dan arahkan ke login
      successMessage.value = 'Akun berhasil dibuat. Silakan login.';
      Get.offNamed(AppRoutes.login);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ═════════════════════════════════════════════════════
  //  LOGIN → POST ke server, simpan token
  // ═════════════════════════════════════════════════════
  Future<void> login() async {
    errorMessage.value = '';
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final result = await repository.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (result.error != null) {
        errorMessage.value = result.error!;
        return;
      }

      // Berhasil — bersihkan dan arahkan ke home
      emailController.clear();
      passwordController.clear();
      errorMessage.value = '';
      successMessage.value = '';

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    organizationController.dispose();
    super.onClose();
  }
}
