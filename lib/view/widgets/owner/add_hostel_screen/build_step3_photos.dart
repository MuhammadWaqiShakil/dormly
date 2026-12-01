import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStep3Photos(BuildContext context) {
  final theme = Theme.of(context);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          _photoUploadCard(context, "Exterior", "Required"),
          const SizedBox(width: 12),
          _photoUploadCard(context, "Room", "Required"),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          _photoUploadCard(context, "Washroom", "Required"),
          const SizedBox(width: 12),
          _photoUploadCard(context, "Kitchen / mess", "Required"),
        ],
      ),
      const SizedBox(height: 20),
      Text(
        "Photos are compressed and reviewed by an admin.",
        style: GoogleFonts.dmSans(
          fontSize: 13.5,
          color: theme.textTheme.bodyLarge?.color,
        ),
      ),
    ],
  );
}

Widget _photoUploadCard(
    BuildContext context,
    String title,
    String subtitle, {
      VoidCallback? onTap,
    }) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.sora(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}