import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/owner/edit_hostel_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:dormly/view/owner/owner_reviews_screen.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EditHostelScreen extends StatelessWidget {
  final HostelModel hostel;

  const EditHostelScreen({super.key, required this.hostel});

  @override
  Widget build(BuildContext context) {
    final controller =
        Get.put(EditHostelController(hostel), tag: hostel.id);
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
                buildTopBar(context, "Edit hostel"),
                const SizedBox(height: 24),
                _field(context, "Hostel name", controller.nameController),
                _field(context, "Monthly rent (Rs)", controller.priceController,
                    isNumber: true),
                _field(context, "Beds left", controller.bedsController,
                    isNumber: true),
                _field(context, "Description", controller.descriptionController,
                    maxLines: 3),
                _field(context, "Gate timing", controller.gateTimingController),
                _field(context, "Extra costs", controller.extraCostsController),
                FieldLabel(context, "Facilities"),
                const SizedBox(height: 8),
                Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: controller.facilitiesList.map((facility) {
                        return FilterChip(
                          label: Text(facility),
                          selected:
                              controller.selectedFacilities.contains(facility),
                          onSelected: (_) =>
                              controller.toggleFacility(facility),
                        );
                      }).toList(),
                    )),
                const SizedBox(height: 24),
                buildGradientButton("Save changes", controller.saveHostel),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Get.to(() => OwnerReviewsScreen(hostel: hostel)),
                    icon: const Icon(Icons.reviews_outlined),
                    label: const Text("Reviews & replies"),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: controller.confirmDelete,
                    child: Text(
                      "Delete hostel",
                      style: GoogleFonts.dmSans(
                        color: const Color(0xFFEF4444),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    TextEditingController textController, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(context, label),
          const SizedBox(height: 8),
          TextField(
            controller: textController,
            maxLines: maxLines,
            keyboardType: isNumber ? TextInputType.number : null,
            decoration: CustomTextFieldDecoration.build(context, label),
          ),
        ],
      ),
    );
  }
}
