import 'package:dormly/view/edit_profile_screen.dart';
import 'package:dormly/view/help_support_screen.dart';
import 'package:dormly/view/owner/verification_screen.dart';
import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/controller/theme_controller.dart';
import 'package:dormly/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerProfileScreen extends StatelessWidget {
  const OwnerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final ThemeController themeController = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : Get.put(ThemeController());

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Obx(() {
            final user = AuthController.currentUser.value;
            final name = user?['name'] ?? 'Owner';
            final email = user?['email'] ?? '';
            final isVerified = user?['isVerified'] ?? false;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Profile",
                  style: GoogleFonts.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),

                // User card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: const Icon(Icons.person_outline_rounded,
                            color: Color(0xFF0C1327), size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.sora(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: GoogleFonts.dmSans(
                                fontSize: 13.5,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                            if (isVerified) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF34D399)
                                      .withValues(alpha: isDark ? 0.14 : 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFF34D399).withValues(alpha: 0.35)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_outlined,
                                        size: 13, color: Color(0xFF34D399)),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Verified owner",
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF34D399),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Dark mode toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.dark_mode_outlined,
                              size: 21, color: theme.colorScheme.onSurface),
                          const SizedBox(width: 14),
                          Text("Dark mode",
                              style: GoogleFonts.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurface,
                              )),
                        ],
                      ),
                      Obx(() => Switch(
                        value: themeController.isDarkMode.value,
                        activeThumbColor: const Color(0xFF38BDF8),
                        onChanged: (_) => themeController.toggleTheme(),
                      )),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                _profileOptionTile(context, icon: Icons.person_outline_rounded,
                    title: "Edit profile",
                    onTap: () => Get.to(() => EditProfileScreen())),
                const SizedBox(height: 12),
                _profileOptionTile(context, icon: Icons.verified_user_outlined,
                    title: "Verification & documents",
                    onTap: () => Get.to(() => VerificationScreen())),
                const SizedBox(height: 12),
                _profileOptionTile(context, icon: Icons.help_outline_rounded,
                    title: "Help & support",
                    onTap: () => Get.to(() => const HelpSupportScreen())),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      AuthController.currentUser.value = null;
                      Get.offAll(() => const LoginScreen());
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: isDark ? const Color(0xFF281922) : const Color(0xFFFEE2E2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.25)),
                      ),
                    ),
                    child: Text(
                      "Log out",
                      style: GoogleFonts.dmSans(
                        color: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _profileOptionTile(BuildContext context,
      {required IconData icon, required String title, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.onSurface),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface)),
            ),
            Icon(Icons.chevron_right_rounded, size: 20,
                color: theme.textTheme.bodyLarge?.color),
          ],
        ),
      ),
    );
  }
}
