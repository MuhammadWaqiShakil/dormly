import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/schedule_visit_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ScheduleVisitView extends StatelessWidget {
  final String hostelName;

  ScheduleVisitView({
    super.key,
    this.hostelName = 'Sunrise Hostel',
  });

  final ScheduleVisitController controller = Get.put(ScheduleVisitController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule a visit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hostel Banner Card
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hostelName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Inspect the room before paying any deposit',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Date Selection Header + Calendar Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select date',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () => controller.pickCustomDate(context),
                  icon: const Icon(Icons.calendar_month_rounded, size: 18),
                  label: const Text('Pick date'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Quick Date Chips
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(controller.quickDates.length, (index) {
                  final isSelected = controller.customDateLabel.value.isEmpty &&
                      controller.selectedDateIndex.value == index;
                  return ChoiceChip(
                    label: Text(controller.quickDates[index]),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) => controller.selectDate(index),
                  );
                }),
              ),
            ),
            Obx(() {
              if (controller.customDateLabel.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Chip(
                  label: Text('Selected: ${controller.customDateLabel.value}'),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                ),
              );
            }),
            const SizedBox(height: 22),

            // 3. Time Slots Grid
            Text(
              'Available time slots',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Obx(() {
              // Read here so Obx rebuilds the grid when the slot changes
              final selectedSlot = controller.selectedSlotIndex.value;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.timeSlots.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.8,
                ),
                itemBuilder: (context, index) {
                  final slot = controller.timeSlots[index];
                  final isSelected = selectedSlot == index;

                  return GestureDetector(
                    onTap: () => controller.selectSlot(index),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : (isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurface),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 22),

            // 4. Optional Note for Owner
            Text(
              'Note for owner (optional)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'E.g., Coming with my father, please share gate directions...',
              ),
            ),
          ],
        ),
      ),

      // 5. Bottom Confirm Button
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
            onPressed: () => controller.confirmVisit(hostelName),
            child: const Text('Confirm visit'),
          ),
        ),
      ),
    );
  }
}