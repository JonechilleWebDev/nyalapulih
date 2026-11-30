import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/widgets/auth_text_field.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  static const String _backgroundImage =
      'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc'
      '?auto=format&fit=crop&w=1200&q=90';

  static const double _imageHeight = 350;
  static const double _panelTop = 330;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Stack(
        children: [
          // ==========================================
          // BACKGROUND IMAGE
          // ==========================================
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _imageHeight,
            child: ClipPath(
              clipper: _LoginImageClipper(),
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

                  // Overlay
                  Container(
                    color: AppColors.dark.withValues(alpha: 0.48),
                  ),

                  // Logo dan nama aplikasi
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 28),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.spa_rounded,
                            color: AppColors.primary,
                            size: 48,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'NyalaPulih',
                            style: TextStyle(
                              color: AppColors.cardSurface,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: 125,
                            height: 2,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Bersama Pulihkan Bumi',
                            style: TextStyle(
                              color: AppColors.cardSurface,
                              fontSize: 14,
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
          // LOGIN PANEL
          // ==========================================
          Positioned.fill(
            top: _panelTop,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(34),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    48,
                    24,
                    24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: Form(
                        key: controller.loginFormKey,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            // Heading
                            const Text(
                              'Welcome Back!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.dark,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Masuk untuk melanjutkan perjalananmu',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 14,
                              ),
                            ),

                            const SizedBox(height: 30),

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
                                hint: 'Masukkan password',
                                icon: Icons.lock_outline,
                                controller:
                                    controller.passwordController,
                                obscureText: controller
                                    .isLoginPasswordHidden.value,
                                validator:
                                    controller.validatePassword,
                                suffixIcon: IconButton(
                                  onPressed:
                                      controller.toggleLoginPassword,
                                  icon: Icon(
                                    controller.isLoginPasswordHidden
                                            .value
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Forgot Password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Get.snackbar(
                                    'Informasi',
                                    'Fitur lupa password belum tersedia.',
                                  );
                                },
                                child: const Text(
                                  'Lupa Password?',
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Login Button
                            SizedBox(
                              height: 54,
                              child: Obx(
                                () => ElevatedButton(
                                  onPressed:
                                      controller.isLoading.value
                                          ? null
                                          : controller.login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.accent,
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
                                  child:
                                      controller.isLoading.value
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
                                              'LOGIN',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight:
                                                    FontWeight.bold,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Register Navigation
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Belum punya akun?',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 13,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Get.toNamed(
                                      AppRoutes.register,
                                    );
                                  },
                                  child: const Text(
                                    'Daftar Sekarang',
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

          // ==========================================
          // DECORATIVE CIRCLE
          // ==========================================
          Positioned(
            top: 304,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  color: AppColors.accent,
                  size: 27,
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
class _LoginImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 105)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 105,
        size.width,
        size.height - 105,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}
