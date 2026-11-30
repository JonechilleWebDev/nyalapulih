import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/widgets/auth_text_field.dart';
import '../controllers/auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  static const String _backgroundImage =
      'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc'
      '?auto=format&fit=crop&w=1200&q=90';

  static const double _imageHeight = 230;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Stack(
        children: [
          // ==========================================
          // BACKGROUND IMAGE - BAGIAN BAWAH
          // ==========================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _imageHeight,
            child: ClipPath(
              clipper: _RegisterImageClipper(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _backgroundImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.dark,
                      );
                    },
                  ),

                  // Dark overlay
                  Container(
                    color: AppColors.dark.withValues(alpha: 0.55),
                  ),

                  // Logo dan nama aplikasi
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 45),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.spa_rounded,
                            color: AppColors.primary,
                            size: 35,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'NyalaPulih',
                            style: TextStyle(
                              color: AppColors.cardSurface,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Bersama Pulihkan Bumi',
                            style: TextStyle(
                              color: AppColors.cardSurface,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==========================================
          // REGISTER FORM - BAGIAN ATAS
          // ==========================================
          Positioned.fill(
            bottom: _imageHeight,
            child: Container(
              color: AppColors.bgMain,
              child: SafeArea(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    22,
                    24,
                    24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: Form(
                        key: controller.registerFormKey,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),

                            // Heading
                            const Text(
                              'Hello!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.dark,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Buat akun dan mulai perjalananmu\n'
                              'bersama NyalaPulih.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 28),

                            // Nama Lengkap
                            AuthTextField(
                              label: 'Nama Lengkap',
                              hint: 'Masukkan nama lengkap',
                              icon: Icons.person_outline,
                              controller: controller.nameController,
                              validator: controller.validateName,
                            ),

                            const SizedBox(height: 18),

                            // Email
                            AuthTextField(
                              label: 'Email',
                              hint: 'Masukkan email kamu',
                              icon: Icons.email_outlined,
                              controller: controller.emailController,
                              keyboardType:
                                  TextInputType.emailAddress,
                              validator: controller.validateEmail,
                            ),

                            const SizedBox(height: 18),

                            // Password
                            Obx(
                              () => AuthTextField(
                                label: 'Password',
                                hint: 'Minimal 8 karakter',
                                icon: Icons.lock_outline,
                                controller:
                                    controller.passwordController,
                                obscureText: controller
                                    .isRegisterPasswordHidden.value,
                                validator:
                                    controller.validatePassword,
                                suffixIcon: IconButton(
                                  onPressed:
                                      controller.toggleRegisterPassword,
                                  icon: Icon(
                                    controller.isRegisterPasswordHidden
                                            .value
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Konfirmasi Password
                            Obx(
                              () => AuthTextField(
                                label: 'Konfirmasi Password',
                                hint: 'Ulangi password kamu',
                                icon: Icons.lock_reset_outlined,
                                controller: controller
                                    .confirmPasswordController,
                                obscureText: controller
                                    .isConfirmPasswordHidden.value,
                                validator:
                                    controller.validateConfirmPassword,
                                suffixIcon: IconButton(
                                  onPressed: controller
                                      .toggleConfirmPassword,
                                  icon: Icon(
                                    controller
                                            .isConfirmPasswordHidden.value
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 26),

                            // Register Button
                            SizedBox(
                              height: 54,
                              child: Obx(
                                () => ElevatedButton(
                                  onPressed: controller.isLoading.value
                                      ? null
                                      : controller.register,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                    foregroundColor:
                                        AppColors.cardSurface,
                                    disabledBackgroundColor:
                                        AppColors.primary,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: controller.isLoading.value
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: AppColors.dark,
                                          ),
                                        )
                                      : const Text(
                                          'REGISTER',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Login Navigation
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Sudah punya akun?',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 13,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Get.offNamed(AppRoutes.login);
                                  },
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CUSTOM IMAGE CLIPPER
// ==========================================
class _RegisterImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 55)
      ..quadraticBezierTo(
        size.width / 2,
        -45,
        size.width,
        55,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}
