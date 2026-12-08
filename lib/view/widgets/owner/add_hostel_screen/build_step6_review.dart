import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep6Review(BuildContext context, AddHostelController controller) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Obx(() {
    final name = controller.nameController.text.trim().isNotEmpty
        ? controller.nameController.text.trim()
        : "Sunrise Hostel";
    final type = controller.selectedType.value;
    final safety = controller.selectedSafety.isNotEmpty
        ? controller.selectedSafety.join(", ")
        : "None";

    final summaryItems = [
      {"label": "Name", "value": name},
      {"label": "Type", "value": type},
      {"label": "Rooms", "value": "${controller.rooms.length} types"},
      {"label": "Photos", "value": "Not uploaded"},
      {"label": "Safety", "value": safety},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            children: summaryItems.map((item) {
              final isLast = summaryItems.indexOf(item) == summaryItems.length - 1;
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
                    const SizedBox(width: 16),
                    Flexible(
                      child: Text(
                        item["value"]!,
                        textAlign: TextAlign.end,
                        style: GoogleFonts.sora(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusPill(
                context,
                label: "Admin review",
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.12 : 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFF59E0B),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Your listing goes live after admin approval.",
                  style: GoogleFonts.dmSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  });
}

Widget _statusPill(
    BuildContext context, {
      required String label,
      required Color color,
    }) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: isDark ? 0.14 : 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: color.withValues(alpha: 0.35),
      ),
    ),
    child: Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}