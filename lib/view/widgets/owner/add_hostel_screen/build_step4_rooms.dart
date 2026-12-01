import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep4Rooms(BuildContext context, AddHostelController controller) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _roomCard(
        context,
        items: [
          {"label": "Type", "value": "Double"},
          {"label": "Rent", "value": "Rs 12,000"},
          {"label": "Deposit", "value": "Rs 12,000"},
          {"label": "Total beds", "value": "10"},
          {"label": "Attached bath", "value": "No"},
        ],
      ),
      const SizedBox(height: 14),
      _roomCard(
        context,
        items: [
          {"label": "Type", "value": "Single"},
          {"label": "Rent", "value": "Rs 18,000"},
          {"label": "Total beds", "value": "4"},
        ],
      ),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: () {},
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