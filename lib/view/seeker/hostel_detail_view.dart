import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/hostel_detail_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'chat_detail_view.dart';
import 'hostel_reviews_view.dart';
import 'report_listing_view.dart';
import 'send_request_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HostelDetailView extends StatelessWidget {
  final HostelModel hostel;

  HostelDetailView({super.key, required this.hostel});

  final HostelDetailController controller = Get.put(HostelDetailController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(hostel.name),
        actions: [
          Obx(
            () => IconButton(
              onPressed: controller.toggleFavorite,
              icon: Icon(
                controller.isFavorite.value
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: controller.isFavorite.value ? AppColors.error : null,
              ),
            ),
          ),
          IconButton(
                tooltip: 'Report listing',
                onPressed: () => Get.to(() => ReportListingView(hostelName: hostel.name)),
                icon: const Icon(Icons.flag_outlined),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Banner Image Placeholder
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.apartment_rounded,
                color: Colors.white,
                size: 64,
              ),
            ),
            const SizedBox(height: 16),

            // 2. Verified Badge & Gender Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (hostel.isVerified)
                  Row(
                    children: const [
                      Icon(Icons.verified, color: AppColors.primary, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Verified owner',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hostel.genderType,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 3. Hostel Name & Rating / Location
           GestureDetector(
  onTap: () => Get.to(() => HostelReviewsView(hostelName: hostel.name)),
  child: Row(
    children: [
      Expanded(
        child: Text(
          '★ ${hostel.rating} (${controller.reviewsCount} reviews) · ${hostel.area} · ${hostel.distanceText} from FAST',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      const Icon(Icons.chevron_right_rounded, size: 18),
    ],
  ),
),
            const SizedBox(height: 18),

            // 4. Safety Score Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Safety score',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        controller.safetyScore,
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: controller.safetyTags.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tag,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. Room Types Section
            Text(
              'Rooms',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.roomTypes.length,
              itemBuilder: (context, index) {
                final room = controller.roomTypes[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room['type']!,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            room['bedsLeft']!,
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        room['price']!,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // 6. Facilities Section
            Text(
              'Facilities',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.facilities.map((facility) {
                return Chip(label: Text(facility));
              }).toList(),
            ),
            const SizedBox(height: 18),

            // 7. Safety Warning Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.warning, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Never pay an advance before visiting the hostel.',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // 8. Bottom Action Bar (Price + Chat + Request)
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
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('From', style: Theme.of(context).textTheme.labelMedium),
                  Text(
                    'Rs ${hostel.price}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Get.to(() => ChatDetailView(
                        ownerName: 'Mr. Rehman',
                        hostelName: hostel.name,
                        ));
                    },
                  child: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  // Request button:
                    onPressed: () {
                          Get.to(() => SendRequestView(hostel: hostel));
                        },
                  child: const Text('Request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}