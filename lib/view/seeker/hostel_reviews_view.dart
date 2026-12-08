import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/hostel_reviews_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'rate_stay_view.dart';

class HostelReviewsView extends StatelessWidget {
  final String hostelName;
  final String hostelId;

  HostelReviewsView({
    super.key,
    this.hostelName = 'Sunrise Hostel',
    this.hostelId = '',
  });

  final HostelReviewsController controller = Get.put(HostelReviewsController());

  @override
  Widget build(BuildContext context) {
    // Initialize with hostelId to fetch real reviews
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hostelId.isNotEmpty) controller.init(hostelId);
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews'),
        actions: [
          TextButton.icon(
            onPressed: () => Get.to(() => RateStayView(hostelName: hostelName)),
            icon: const Icon(Icons.rate_review_outlined, color: AppColors.primary, size: 18),
            label: const Text('Rate stay',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating Overview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(
                        controller.overallRating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(5, (i) => const Icon(
                            Icons.star_rounded, color: AppColors.warning, size: 16)),
                      ),
                      const SizedBox(height: 4),
                      Text('${controller.totalReviews} reviews',
                          style: Theme.of(context).textTheme.labelMedium),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Filter Chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.filterOptions.length,
                itemBuilder: (context, index) {
                  final filter = controller.filterOptions[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Obx(() {
                      final isSelected = controller.selectedFilter.value == filter;
                      return ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        onSelected: (_) => controller.selectedFilter.value = filter,
                      );
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            if (controller.isLoading.value)
              const Center(child: CircularProgressIndicator())
            else if (controller.reviews.isEmpty)
              const Center(child: Text('No reviews yet.'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.filteredReviews.length,
                itemBuilder: (context, index) {
                  final review = controller.filteredReviews[index];
                  final String reply = review['ownerReply'] ?? '';
                  final String name = (review['reviewerName'] ?? review['name'] ?? 'User');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                              child: Text(name.isNotEmpty ? name[0] : 'U',
                                  style: const TextStyle(
                                      color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(child: Text(name,
                                          style: Theme.of(context).textTheme.titleMedium)),
                                      if (review['isVerified'] == true) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified, color: AppColors.success, size: 15),
                                      ],
                                    ],
                                  ),
                                  Text(review['reviewerTag'] ?? review['tag'] ?? '',
                                      style: Theme.of(context).textTheme.labelMedium),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('★ ${review['rating']}',
                                  style: const TextStyle(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w700, fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(review['comment'] ?? '', style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        Text(review['date'] ?? '', style: Theme.of(context).textTheme.labelMedium),

                        if (reply.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: const Border(
                                  left: BorderSide(color: AppColors.primary, width: 3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Owner reply',
                                    style: TextStyle(
                                        color: AppColors.primary, fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(reply, style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
          ],
        )),
      ),
    );
  }
}
