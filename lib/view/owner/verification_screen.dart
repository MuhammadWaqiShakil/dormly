import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/controller/edit_profile_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class VerificationScreen extends StatelessWidget {
  VerificationScreen({super.key});

  final EditProfileController controller = Get.put(EditProfileController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildTopBar(context, "Verification"),
                const SizedBox(height: 24),

                // Status updates on its own when the admin verifies
                Obx(() {
                  final user = AuthController.currentUser.value;
                  final isVerified = user?['isVerified'] == true;
                  final isSent =
                      (user?['verificationDoc'] ?? '').toString().isNotEmpty;
                  final color = isVerified
                      ? const Color(0xFF34D399)
                      : const Color(0xFFF59E0B);

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: buildCardDecoration(context),
                    child: Row(
                      children: [
                        Icon(
                          isVerified
                              ? Icons.verified_outlined
                              : Icons.hourglass_top_rounded,
                          color: color,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isVerified
                                ? "You are a verified owner"
                                : isSent
                                    ? "Waiting for admin review"
                                    : "Not verified yet",
                            style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 24),
                FieldLabel(context, "CNIC or property document number"),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.documentController,
                  decoration:
                      CustomTextFieldDecoration.build(context, "Document number"),
                ),
                const SizedBox(height: 20),
                buildGradientButton(
                    "Send for verification", controller.submitDocument),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
