import 'package:dormly/view/edit_profile_screen.dart';
import 'package:dormly/view/help_support_screen.dart';
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/profile_controller.dart';
import 'package:dormly/controller/theme_controller.dart';
import 'notifications_view.dart';
import 'favorites_view.dart';
import 'roommate_board_view.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileView extends StatelessWidget {
  ProfileView({super.key});

  final ProfileController controller = Get.put(ProfileController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. User Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Obx(
                      () => Text(
                        controller.name.value.isEmpty ? '?' : controller.name.value[0],
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.name.value,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${controller.university.value} · ${controller.gender.value}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 2. Preferences & Settings Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Obx(
                () => Column(
                  children: [
                    _buildInfoRow(context, 'Budget', controller.budget.value),
                    const Divider(height: 1),
                    _buildInfoRow(
                        context, 'Preferences', controller.preferences.value),
                    const Divider(height: 1),
                    _buildInfoRow(
                        context, 'Language', controller.language.value),
                    const Divider(height: 1),

                    // Dark Mode Toggle Row
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Dark mode',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Switch(
                            value: themeController.isDarkMode.value,
                            activeThumbColor: AppColors.primary,
                            onChanged: (_) => themeController.toggleTheme(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 3. Action Links Card (Roommate Board, Notifications, Log out)
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                children: [
                  _buildActionTile(
                    context: context,
                    icon: Icons.edit_outlined,
                    title: 'Edit profile',
                    subtitle: 'Name, budget, preferences',
                    onTap: () => Get.to(() => EditProfileScreen()),
                  ),
                  const Divider(height: 1),
                  _buildActionTile(
                      context: context,
                      icon: Icons.favorite_outline_rounded,
                      title: 'Saved hostels',
                      subtitle: 'Your wishlisted hostels',
                      onTap: () => Get.to(() => FavoritesView()),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      context: context,
                      icon: Icons.people_outline_rounded,
                      title: 'Roommate board',
                      subtitle: 'Find a compatible roommate',
                      onTap: () => Get.to(() => RoommateBoardView()),
                    ),
                 
                  const Divider(height: 1),
                  _buildActionTile(
                    context: context,
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    subtitle: 'Requests, visits, rent',
                    onTap: () => Get.to(() => NotificationsView()),
                  ),
                  const Divider(height: 1),
                  _buildActionTile(
                    context: context,
                    icon: Icons.help_outline_rounded,
                    title: 'Help & support',
                    subtitle: 'Common questions',
                    onTap: () => Get.to(() => const HelpSupportScreen()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    onTap: controller.logout,
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'Log out',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for key-value rows (Budget, Preferences, etc.)
  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  // Helper widget for clickable menu rows
  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}