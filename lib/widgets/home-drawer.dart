import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/screens/about/about.dart';
import 'package:redconnect/screens/feedback/feedback.dart';
import 'package:redconnect/screens/health-tips/health-tips.dart';
import 'package:redconnect/screens/settings/settings.dart';
import 'package:redconnect/screens/user-account/create-account/create-account.dart';
import 'package:redconnect/widgets/profile-avatar.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer();

  Future<void> _updateProfilePicture(BuildContext context) async {
    final picker = ImagePicker();
    final theme = Get.find<ThemeController>();
    final primary = theme.getPrimaryColor;
    final text = theme.getTextColor;
    final userController = Get.find<UserController>();
    final user = userController.currentUser.value;

    if (user == null) {
      Get.snackbar(
        "Error",
        "No user found, please log in again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withOpacity(0.15),
        colorText: Colors.redAccent,
      );
      return;
    }

    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      final file = File(pickedFile.path);

      Get.dialog(
        Center(child: CircularProgressIndicator(color: primary)),
        barrierDismissible: false,
      );

      final storageRef = FirebaseStorage.instance.ref().child(
        '${user.uid}/profile_picture.jpg',
      );
      await storageRef.putFile(file);

      final downloadUrl = await storageRef.getDownloadURL();

      await userController.updateUserData(
        user.copyWith(
          profile: user.profile.copyWith(profileImageUrl: downloadUrl),
        ),
      );

      userController.currentUser.refresh();
      Get.back();
    } catch (e) {
      Get.back();
      Get.snackbar(
        "Error",
        "Failed to update profile picture.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withOpacity(0.1),
        colorText: Colors.redAccent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();

    return Obx(() {
      final theme = Get.find<ThemeController>();
      final primary = theme.getPrimaryColor;
      final text = theme.getTextColor;
      final sub = theme.getSubTextColor;
      final bg = theme.getBackgroundColor;

      return Drawer(
        backgroundColor: bg,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Profile section
              Obx(() {
                final user = userController.currentUser.value;
                final imageUrl = user?.profile.profileImageUrl ?? "";

                return ProfileAvatarWidget(
                  imageUrl: imageUrl,
                  radius: 42,
                  onEditTap: () => _updateProfilePicture(context),
                  onImageTap: () {
                
                    Get.dialog(
                      Dialog(
                        backgroundColor: Colors.transparent,
                        child: GestureDetector(
                          onTap: () => Get.back(),
                          child: CachedNetworkImage(
                            imageUrl: user?.profile.profileImageUrl ?? "",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    );
                  },
                  showEditButton: true,
                );
              }),

              const SizedBox(height: 10),

              // User name and details
              Obx(() {
                final user = userController.currentUser.value;
                final name = user?.profile.name?.isNotEmpty == true
                    ? user!.profile.name!
                    : "Anonymous";
                final bloodGroup = user?.profile.bloodGroup ?? "";

                return Column(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (bloodGroup.isNotEmpty)
                      Text(
                        "Blood Group: $bloodGroup",
                        style: TextStyle(color: sub, fontSize: 13),
                      ),
                  ],
                );
              }),

              const SizedBox(height: 12),
              Divider(color: primary.withOpacity(0.15)),

              _DrawerItem(
                icon: Icons.account_circle_outlined,
                label: 'Profile',
                onTap: () => Get.to(const CreateAccountScreen()),
              ),
              _DrawerItem(
                icon: Icons.medical_information_outlined,
                label: 'Health Tips',
                onTap: () => Get.to(const HealthTipsScreen()),
              ),
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: 'Settings',
                onTap: () => Get.to(const SettingsScreen()),
              ),
              _DrawerItem(
                icon: Icons.info_outline,
                label: 'About',
                onTap: () => Get.to(const AboutScreen()),
              ),
              _DrawerItem(
                icon: Icons.feedback_outlined,
                label: 'Feedback',
                onTap: () => Get.to(const FeedbackScreen()),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Sign out?'),
                        content: const Text('You can sign back in anytime.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () async {
                              Navigator.pop(context, true);
                              await userController.signOut();
                            },
                            child: const Text('Sign out'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await userController.signOut();
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),
              Text('v1.0.0', style: TextStyle(color: sub, fontSize: 12)),
              const SizedBox(height: 10),
            ],
          ),
        ),
      );
    });
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final text = theme.getTextColor;

    return ListTile(
      leading: Icon(icon, color: text.withOpacity(0.8)),
      title: Text(
        label,
        style: TextStyle(color: text, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}
