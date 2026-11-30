import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/theme/app_colors.dart';
import '../../../app/core/utils/avatar_helper.dart';
import '../controllers/profile_controller.dart';
import 'edit_profile_view.dart';
import 'change_password_view.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  // Foto profil dummy, belum terhubung dengan backend.
  static const String _dummyProfileImage =
      'https://i.pravatar.cc/300?img=12';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.user.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.accent,
              ),
            );
          }

          final user = controller.user.value;

          return RefreshIndicator(
            color: AppColors.accent,
            onRefresh: controller.loadProfile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(),

                  const SizedBox(height: 12),

                  Text(
                    user?.name ?? '-',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    user?.email ?? '-',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),

                  const SizedBox(height: 5),

                  if ((user?.organization ?? '').isNotEmpty)
                    Text(
                      user!.organization!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.accent,
                      ),
                    ),

                  const SizedBox(height: 5),

                  Text(
                    _formatRole(user?.role ?? ''),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _buildMenuCard([
                    _menuItem(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Edit informasi profil',
                      onTap: () {
                        Get.to(
                          () => const EditProfileView(),
                        );
                      },
                    ),
                    _menuItem(
                      icon: Icons.notifications_none,
                      title: 'Notifikasi',
                      trailing: 'ON',
                      onTap: () {},
                    ),
                    _menuItem(
                      icon: Icons.translate,
                      title: 'Bahasa',
                      trailing: 'Indonesia',
                      onTap: () {},
                    ),
                  ]),

                  const SizedBox(height: 14),

                  _buildMenuCard([
                    _menuItem(
                      icon: Icons.security_outlined,
                      title: 'Keamanan akun',
                      onTap: () {
                        Get.to(
                          () => const ChangePasswordView(),
                        );
                      },
                    ),
                    _menuItem(
                      icon: Icons.palette_outlined,
                      title: 'Tema',
                      trailing: 'Light mode',
                      onTap: () {},
                    ),
                  ]),

                  const SizedBox(height: 14),

                  _buildMenuCard([
                    _menuItem(
                      icon: Icons.support_agent,
                      title: 'Bantuan & Dukungan',
                      onTap: () {},
                    ),
                    _menuItem(
                      icon: Icons.contact_support_outlined,
                      title: 'Hubungi kami',
                      onTap: () {},
                    ),
                    _menuItem(
                      icon: Icons.lock_outline,
                      title: 'Kebijakan privasi',
                      onTap: () {},
                    ),
                  ]),

                  const SizedBox(height: 14),

                  _buildMenuCard([
                    _menuItem(
                      icon: Icons.logout,
                      title: 'Keluar akun',
                      titleColor: AppColors.accentHover,
                      onTap: _confirmLogout,
                    ),
                  ]),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // Header profil dengan foto dummy.
  Widget _buildHeader() {
    return SizedBox(
      height: 185,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipPath(
            clipper: ProfileHeaderClipper(),
            child: Container(
              height: 165,
              width: double.infinity,
              color: AppColors.primary.withValues(alpha: 0.45),
            ),
          ),

          Positioned(
            top: 22,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_none,
                    color: AppColors.dark,
                  ),
                ),

                Row(
                  children: [
                    IconButton(
                      onPressed: controller.loadProfile,
                      icon: const Icon(
                        Icons.history,
                        color: AppColors.dark,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert,
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 104,
                height: 104,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardSurface,
                  border: Border.all(
                    color: AppColors.bgMain,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Obx(() {
                  final user = controller.user.value;

                  if (user == null) {
                    return const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.person,
                        color: AppColors.dark,
                      ),
                    );
                  }

                  return ClipOval(
                    child: Image.network(
                      AvatarHelper.getAvatarUrl(user.id),
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 96,
                          height: 96,
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.person,
                            size: 58,
                            color: AppColors.dark,
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu menu profil.
  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // Item menu.
  Widget _menuItem({
    required IconData icon,
    required String title,
    String? trailing,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: AppColors.dark,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: titleColor ?? AppColors.dark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatRole(String role) {
    switch (role.toLowerCase()) {
      case 'relawan':
      case 'sukarelawan':
      case 'volunteer':
        return 'Relawan';
      case 'admin':
        return 'Administrator';
      default:
        return role;
    }
  }

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: const Text(
          'Keluar akun?',
          style: TextStyle(color: AppColors.dark),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun NyalaPulih?',
          style: TextStyle(color: AppColors.mutedText),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.mutedText),
            ),
          ),

          TextButton(
            onPressed: () async {
              Get.back();

              try {
                await controller.repository.logout();
                Get.offAllNamed('/login');
              } catch (e) {
                Get.snackbar(
                  'Gagal',
                  e.toString(),
                  backgroundColor: AppColors.cardSurface,
                  colorText: AppColors.dark,
                );
              }
            },
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: AppColors.accentHover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 30);

    path.quadraticBezierTo(
      size.width / 2,
      size.height + 25,
      size.width,
      size.height - 30,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}
