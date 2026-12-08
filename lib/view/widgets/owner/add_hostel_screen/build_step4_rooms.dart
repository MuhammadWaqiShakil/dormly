import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:get/get.dart';
import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep4Rooms(BuildContext context, AddHostelController controller) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Obx(() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (controller.rooms.isEmpty)
        Text(
          "No rooms added yet.",
          style: GoogleFonts.dmSans(color: theme.textTheme.bodyLarge?.color),
        ),
      ...List.generate(controller.rooms.length, (index) {
        final room = controller.rooms[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _roomCard(
                context,
                items: [
                  {"label": "Type", "value": "${room['type']}"},
                  {"label": "Rent", "value": "Rs ${room['rent']}"},
                  {"label": "Total beds", "value": "${room['totalBeds']}"},
                ],
              ),
              TextButton(
                onPressed: () => controller.removeRoom(index),
                child: const Text("Remove"),
              ),
            ],
          ),
        );
      }),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: () => _showRoomSheet(context, controller),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF16233B) : const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF1E2F52) : const Color(0xFFBAE6FD),
            ),
          ),
          child: Text(
            "+ Add room type",
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF38BDF8),
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
    ],
  ));
}

void _showRoomSheet(BuildContext context, AddHostelController controller) {
  final rentController = TextEditingController();
  final bedsController = TextEditingController();
  final type = "Double".obs;

  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.all(20),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Wrap(
                spacing: 8,
                children: ["Single", "Double", "Triple"].map((option) {
                  return ChoiceChip(
                    label: Text(option),
                    selected: type.value == option,
                    onSelected: (_) => type.value = option,
                  );
                }).toList(),
              )),
          const SizedBox(height: 14),
          TextField(
            controller: rentController,
            keyboardType: TextInputType.number,
            decoration:
                CustomTextFieldDecoration.build(context, "Monthly rent (Rs)"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: bedsController,
            keyboardType: TextInputType.number,
            decoration: CustomTextFieldDecoration.build(context, "Total beds"),
          ),
          const SizedBox(height: 14),
          buildGradientButton("Add room", () {
            final rent = int.tryParse(rentController.text.trim()) ?? 0;
            final beds = int.tryParse(bedsController.text.trim()) ?? 0;
            if (rent <= 0 || beds <= 0) {
              Get.snackbar("Required", "Enter rent and beds as numbers");
              return;
            }
            Get.back();
            controller.addRoom(type.value, rent, beds);
          }),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}

Widget _roomCard(
    BuildContext context, {
      required List<Map<String, String>> items,
    }) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
      ),
    ),
    child: Column(
      children: items.map((item) {
        final isLast = items.indexOf(item) == items.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item["label"]!,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
              Text(
                item["value"]!,
                style: GoogleFonts.sora(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}