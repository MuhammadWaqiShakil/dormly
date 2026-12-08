import 'package:dormly/app/app_theme.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<Map<String, String>> faqs = [
    {
      "question": "How do I book a hostel?",
      "answer":
          "Open a hostel, tap Request, and wait for the owner to accept. Visit the hostel before you pay anything.",
    },
    {
      "question": "Why is my hostel not visible to seekers?",
      "answer":
          "New listings stay in Pending approval until an admin approves them.",
    },
    {
      "question": "How does an owner get verified?",
      "answer":
          "Open Profile, then Verification & documents, and send your document number. An admin reviews it.",
    },
    {
      "question": "What if a listing looks fake?",
      "answer":
          "Tap the flag icon on the hostel page and send a report. The admin will check it.",
    },
  ];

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
                buildTopBar(context, "Help & support"),
                const SizedBox(height: 24),
                ...faqs.map((faq) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: buildCardDecoration(context),
                      child: ExpansionTile(
                        shape: const Border(),
                        title: Text(
                          faq["question"]!,
                          style: GoogleFonts.sora(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Text(
                            faq["answer"]!,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 12),
                Text(
                  "Still stuck? Email support@dormly.com",
                  style: GoogleFonts.dmSans(
                    fontSize: 13.5,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
