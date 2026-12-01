import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep5Facilities(BuildContext context, AddHostelController controller) {
  final theme = Theme.of(context);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Obx(() {
        return Wrap(
          spacing: 8,
          runSpacing: 10,
          children: controller.facilitiesList.map((facility) {
            final isSelected = controller.selectedFacilities.contains(facility);
            return _selectablePill(
              context,
              label: facility,
              isSelected: isSelected,
              onTap: () => controller.toggleFacility(facility),
            );
          }).toList(),
        );
      }),
      const SizedBox(height: 24),
      Text(
        "Safety",
        style: GoogleFonts.sora(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ),
      const SizedBox(height: 14),
      Obx(() {
        return Wrap(
          spacing: 8,
          runSpacing: 10,
          children: controller.safetyList.map((item) {
            final isSelected = controller.selectedSafety.contains(item);
            return _selectablePill(
              context,
              label: item,
              isSelected: isSelected,
              onTap: () => controller.toggleSafety(item),
            );
          }).toList(),
        );
      }),
      const SizedBox(height: 24),
      FieldLabel(context, "Gate timing"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.gateTimingController,
        style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
        cursorColor: theme.colorScheme.primary,
        decoration: CustomTextFieldDecoration.build(context, "11:00 PM"),
      ),
      const SizedBox(height: 20),
      FieldLabel(context, "Extra costs"),
      const SizedBox(height: 8),
      TextField(
        controller: controller.extraCostsController,
        style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
        cursorColor: theme.colorScheme.primary,
        decoration: CustomTextFieldDecoration.build(context, "Electricity billed separately"),
      ),
    ],
  );
}

Widget _selectablePill(
    BuildContext context, {
      required String label,
      required bool isSelected,
      required VoidCallback onTap,
    }) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
        label,
        style: GoogleFonts.dmSans(
          fontSize: 13.5,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected
              ? const Color(0xFF38BDF8)
              : theme.textTheme.bodyLarge?.color,
        ),
      ),
    ),
  );
}