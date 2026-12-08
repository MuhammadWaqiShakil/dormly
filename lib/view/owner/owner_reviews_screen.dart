import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/seeker/hostel_reviews_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerReviewsScreen extends StatelessWidget {
  final HostelModel hostel;

  OwnerReviewsScreen({super.key, required this.hostel});

  final HostelReviewsController controller = Get.put(HostelReviewsController());

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.init(hostel.id);
    });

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
                buildTopBar(context, "Reviews"),
                const SizedBox(height: 24),
                Obx(() {
                  if (controller.reviews.isEmpty) {
                    return Text(
                      "No reviews yet",
                      style: GoogleFonts.dmSans(
                          color: theme.textTheme.bodyLarge?.color),
                    );
                  }
                  return Column(
                    children: controller.reviews
                        .map((review) => _reviewCard(context, review))
                        .toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reviewCard(BuildContext context, dynamic review) {
    final theme = Theme.of(context);
    final String reply = review['ownerReply'] ?? '';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: buildCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${review['name'] ?? 'User'}  ·  ★ ${review['rating']}",
            style: GoogleFonts.sora(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            review['comment'] ?? '',
            style: GoogleFonts.dmSans(color: theme.textTheme.bodyLarge?.color),
          ),
          if (reply.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              "Your reply: $reply",
              style: GoogleFonts.dmSans(
                color: const Color(0xFF38BDF8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          TextButton(
            onPressed: () => _showReplySheet(context, review['id'], reply),
            child: Text(reply.isEmpty ? "Reply" : "Edit reply"),
          ),
        ],
      ),
    );
  }

  void _showReplySheet(BuildContext context, String reviewId, String current) {
    final replyController = TextEditingController(text: current);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: replyController,
              maxLines: 3,
              decoration:
                  CustomTextFieldDecoration.build(context, "Write a reply"),
            ),
            const SizedBox(height: 14),
            buildGradientButton("Post reply", () {
              controller.replyToReview(reviewId, replyController.text.trim());
              Get.back();
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
