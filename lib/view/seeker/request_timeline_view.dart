import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/request_timeline_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'schedule_visit_view.dart';

class RequestTimelineView extends StatelessWidget {
  final String hostelName;
  final String roomType;
  final String rentText;

  RequestTimelineView({
    super.key,
    this.hostelName = 'Sunrise Hostel',
    this.roomType = 'Double room',
    this.rentText = 'Rs 12,000/mo',
  });

  final RequestTimelineController controller =
      Get.put(RequestTimelineController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request timeline'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Summary Header Card
            Container(
              padding: const EdgeInsets.all(16),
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
                        hostelName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            controller.timelineSteps[
                                controller.currentStepIndex.value]['title'],
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$roomType · $rentText',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => Text(
                          'Visit: ${controller.visitSlotText.value}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Vertical 6-Step Progress Tracker
            Text(
              'Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Obx(
              () => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.timelineSteps.length,
                itemBuilder: (context, index) {
                  final step = controller.timelineSteps[index];
                  final current = controller.currentStepIndex.value;
                  final isCompleted = index < current;
                  final isCurrent = index == current;
                  final isLast = index == controller.timelineSteps.length - 1;

                  final Color dotColor = isCompleted
                      ? AppColors.success
                      : (isCurrent
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder));

                  final String timeLabel = index == 2
                      ? controller.visitSlotText.value
                      : step['time'];

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Step Indicator Dot + Connector Line
                        Column(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: (isCompleted || isCurrent)
                                    ? dotColor
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(color: dotColor, width: 2),
                              ),
                              child: isCompleted
                                  ? const Icon(Icons.check,
                                      size: 14, color: Colors.white)
                                  : (isCurrent
                                      ? const Icon(Icons.circle,
                                          size: 10, color: Colors.white)
                                      : null),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: isCompleted
                                      ? AppColors.success
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),

                        // Step Text Details
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      step['title'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: (isCompleted || isCurrent)
                                                ? null
                                                : (isDark
                                                    ? AppColors.darkTextSecondary
                                                    : AppColors
                                                        .lightTextSecondary),
                                          ),
                                    ),
                                    Text(
                                      timeLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step['subtitle'],
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 3. Bottom Reschedule & Confirm Bar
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
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final newSlot = await Get.to(
                      () => ScheduleVisitView(hostelName: hostelName),
                    );
                    if (newSlot != null && newSlot is String) {
                      controller.updateVisitSlot(newSlot);
                    }
                  },
                  child: const Text('Reschedule'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.advanceStep,
                  child: const Text('Confirm step'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}