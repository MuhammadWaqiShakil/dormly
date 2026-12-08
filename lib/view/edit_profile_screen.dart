import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/edit_profile_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Used by both seekers and owners
class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key});

  final EditProfileController controller = Get.put(EditProfileController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                buildTopBar(context, "Edit profile"),
                const SizedBox(height: 24),
                _field(context, "Full name", controller.nameController),
                _field(context, "Phone", controller.phoneController),
                _field(context, "City", controller.cityController),
                if (controller.isOwner)
                  _field(context, "Hostel name", controller.hostelNameController)
                else ...[
                  _field(context, "University or workplace",
                      controller.workplaceController),
                  _field(context, "Monthly budget", controller.budgetController),
                  _field(context, "Preferences (e.g. WiFi, Meals)",
                      controller.preferencesController),
                ],
                const SizedBox(height: 8),
                buildGradientButton("Save changes", controller.saveProfile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
      BuildContext context, String label, TextEditingController textController) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(context, label),
          const SizedBox(height: 8),
          TextField(
            controller: textController,
            decoration: CustomTextFieldDecoration.build(context, label),
          ),
        ],
      ),
    );
  }
}
