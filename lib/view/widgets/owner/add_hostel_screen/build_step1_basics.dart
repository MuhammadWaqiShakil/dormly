import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep1Basics(BuildContext context, AddHostelController controller) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FieldLabel(context, "Hostel name"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.nameController,
        decoration: CustomTextFieldDecoration.build(context, "Sunrise Hostel"),
      ),
      const SizedBox(height: 20),
      Obx(() {
        return Row(
          children: [
            _typePill(context, controller, "Boys"),
            const SizedBox(width: 10),
            _typePill(context, controller, "Girls"),
            const SizedBox(width: 10),
            _typePill(context, controller, "Co-ed"),
          ],
        );
      }),
      const SizedBox(height: 20),
      FieldLabel(context, "City"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.cityController,
        decoration: CustomTextFieldDecoration.build(context, "Lahore"),
      ),
      const SizedBox(height: 20),
      FieldLabel(context, "Area"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.areaController,
        decoration: CustomTextFieldDecoration.build(context, "Gulberg"),
      ),
      const SizedBox(height: 20),
      FieldLabel(context, "Description"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.descriptionController,
        maxLines: 4,
        decoration: CustomTextFieldDecoration.build(context, "Quiet hostel near FAST."),
      ),
    ],
  );
}

Widget _typePill(BuildContext context, AddHostelController controller, String type) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final isSelected = controller.selectedType.value == type;

  return GestureDetector(
    onTap: () => controller.setType(type),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? (isDark ? const Color(0xFF162544) : const Color(0xFFE0F2FE))
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF38BDF8)
              : (isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Text(
        type,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected
              ? const Color(0xFF38BDF8)
              : theme.textTheme.bodyLarge?.color,
        ),
      ),
    ),
  );
}