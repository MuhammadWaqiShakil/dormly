import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/rate_stay_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RateStayView extends StatelessWidget {
  final String hostelName;

  RateStayView({
    super.key,
    this.hostelName = 'Sunrise Hostel',
  });

  final RateStayController controller = Get.put(RateStayController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate your stay'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hostel Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hostelName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Verified resident stay',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '★ ${controller.averageRating}',
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. 5-Category Interactive Star Rating Card
            Text(
              'Rate each category',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Obx(
                () => Column(
                  children: [
                    _buildStarRow(
                      context,
                      'Cleanliness',
                      controller.cleanlinessRating.value,
                      (val) => controller.cleanlinessRating.value = val,
                    ),
                    const Divider(height: 1),
                    _buildStarRow(
                      context,
                      'Food',
                      controller.foodRating.value,
                      (val) => controller.foodRating.value = val,
                    ),
                    const Divider(height: 1),
                    _buildStarRow(
                      context,
                      'Safety',
                      controller.safetyRating.value,
                      (val) => controller.safetyRating.value = val,
                    ),
                    const Divider(height: 1),
                    _buildStarRow(
                      context,
                      'Value',
                      controller.valueRating.value,
                      (val) => controller.valueRating.value = val,
                    ),
                    const Divider(height: 1),
                    _buildStarRow(
                      context,
                      'Owner behavior',
                      controller.ownerRating.value,
                      (val) => controller.ownerRating.value = val,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Written Review Field
            Text(
              'Write your review',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.reviewController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Share details about room cleanliness, mess quality, WiFi, and management...',
              ),
            ),
            const SizedBox(height: 20),

            // 4. Photo Upload Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Photos (optional)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                OutlinedButton.icon(
                  onPressed: controller.addDummyPhoto,
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text('Add photo'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Obx(() {
              if (controller.attachedPhotos.isEmpty) {
                return Text(
                  'Attach photos of your room or facilities to help other students.',
                  style: Theme.of(context).textTheme.bodyMedium,
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(controller.attachedPhotos.length, (i) {
                  return Chip(
                    avatar: const Icon(Icons.image_outlined,
                        size: 16, color: AppColors.primary),
                    label: Text(controller.attachedPhotos[i]),
                    onDeleted: () => controller.removePhoto(i),
                  );
                }),
              );
            }),
          ],
        ),
      ),

      // 5. Submit Button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () => controller.submitReview(hostelName),
            child: const Text('Submit review'),
          ),
        ),
      ),
    );
  }

  Widget _buildStarRow(
    BuildContext context,
    String label,
    int currentRating,
    Function(int) onSelect,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              return GestureDetector(
                onTap: () => onSelect(starValue),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    starValue <= currentRating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.warning,
                    size: 26,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}