
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/hostel_detail_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:dormly/view/widgets/info_chip.dart';
import 'package:dormly/view/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'chat_detail_view.dart';
import 'hostel_reviews_view.dart';
import 'report_listing_view.dart';
import 'send_request_view.dart';

class HostelDetailView extends StatelessWidget {
  final HostelModel hostel;

  HostelDetailView({super.key, required this.hostel});

  final HostelDetailController controller =
      Get.put(HostelDetailController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostel details'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Favorite',
              onPressed: controller.toggleFavorite,
              icon: Icon(
                controller.isFavorite.value
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: controller.isFavorite.value
                    ? AppColors.error
                    : null,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Report listing',
            onPressed: () => Get.to(
              () => ReportListingView(hostelName: hostel.name),
            ),
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hostel banner
            Container(
              height: 205,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.apartment_rounded,
                    color: Colors.white,
                    size: 66,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Hostel photos',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Verification and gender
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hostel.isVerified)
                  const InfoChip(
                    label: 'Verified owner',
                    icon: Icons.verified_rounded,
                    color: AppColors.primary,
                  ),
                InfoChip(
                  label: hostel.genderType,
                  icon: Icons.people_alt_outlined,
                  color: AppColors.accentCyan,
                ),
                if (hostel.hasMeals)
                  const InfoChip(
                    label: 'Meals available',
                    icon: Icons.restaurant_rounded,
                    color: AppColors.success,
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Hostel name
            Text(
              hostel.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            // Location and rating
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${hostel.area} · ${hostel.distanceText} from FAST',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            GestureDetector(
              onTap: () => Get.to(
                () => HostelReviewsView(hostelName: hostel.name),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.warning,
                    size: 19,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    hostel.rating.toString(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '(${controller.reviewsCount} reviews)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Safety score
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Safety score',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        controller.safetyScore,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: controller.safetyTags.map((tag) {
                      return InfoChip(
                        label: tag,
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Rooms
            const SectionHeader(title: 'Available rooms'),
            const SizedBox(height: 12),

            ...controller.roomTypes.map((room) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bed_outlined,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room['type']!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            room['bedsLeft']!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      room['price']!,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            // Facilities
            const SectionHeader(title: 'Facilities'),
            const SizedBox(height: 12),

            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: controller.facilities.map((facility) {
                return InfoChip(
                  label: facility,
                  icon: Icons.check_rounded,
                  color: AppColors.primary,
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            // Safety reminder
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.warning,
                    size: 21,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Stay safe: Never pay an advance before visiting the hostel and verifying the listing.',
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

      // Fixed bottom action bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: surfaceColor,
          border: Border(
            top: BorderSide(color: borderColor),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Starting from',
                    style: theme.textTheme.labelMedium,
                  ),
                  Text(
                    'Rs ${hostel.price}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Get.to(
                      () => ChatDetailView(
                        ownerName: 'Mr. Rehman',
                        hostelName: hostel.name,
                      ),
                    );
                  },
                  child: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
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
