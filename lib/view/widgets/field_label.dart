
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget FieldLabel(BuildContext context, String text) {
  final theme = Theme.of(context);
  return Text(
    text,
    style: theme.textTheme.labelLarge ??
        GoogleFonts.dmSans(
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: theme.textTheme.bodyLarge?.color,
        ),
  );
}
