import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/theme/app_colors.dart';
import '../controllers/profile_controller.dart';

class ChangePasswordView extends GetView<ProfileController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgMain,
        foregroundColor: AppColors.dark,
        elevation: 0,
        title: const Text(
          'Ubah Password',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 44,
                  color: AppColors.dark,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Perbarui Password',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Gunakan password yang kuat dan jangan bagikan kepada siapa pun.',
              style: TextStyle(
                color: AppColors.mutedText,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 28),

            Obx(
              () => _passwordField(
                label: 'Password saat ini',
                hint: 'Masukkan password saat ini',
                controller: controller.currentPasswordController,
                visible: controller.showCurrentPassword.value,
                onToggle: () {
                  controller.showCurrentPassword.toggle();
                },
              ),
            ),

            const SizedBox(height: 20),

            Obx(
              () => _passwordField(
                label: 'Password baru',
                hint: 'Masukkan password baru',
                controller: controller.newPasswordController,
                visible: controller.showNewPassword.value,
                onToggle: () {
                  controller.showNewPassword.toggle();
                },
              ),
            ),

            const SizedBox(height: 20),

            Obx(
              () => _passwordField(
                label: 'Konfirmasi password baru',
                hint: 'Ulangi password baru',
                controller: controller.confirmPasswordController,
                visible: controller.showConfirmPassword.value,
                onToggle: () {
                  controller.showConfirmPassword.toggle();
                },
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              '• Minimal 8 karakter\n'
              '• Password baru harus berbeda dari password lama\n'
              '• Konfirmasi harus sama dengan password baru',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.mutedText,
                height: 1.7,
              ),
            ),

            const SizedBox(height: 30),

            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : controller.changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.cardSurface,
                    disabledBackgroundColor:
                        AppColors.accent.withValues(alpha: 0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: AppColors.cardSurface,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Password Baru',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          obscureText: !visible,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(
            color: AppColors.dark,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.mutedText,
            ),
            prefixIcon: const Icon(
              Icons.lock_outline,
              color: AppColors.mutedText,
              size: 20,
            ),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                visible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.mutedText,
              ),
            ),
            filled: true,
            fillColor: AppColors.cardSurface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
