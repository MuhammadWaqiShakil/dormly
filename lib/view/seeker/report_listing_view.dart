import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/report_listing_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportListingView extends StatelessWidget {
  final String hostelName;

  ReportListingView({
    super.key,
    this.hostelName = 'Sunrise Hostel',
  });

  final ReportListingController controller = Get.put(ReportListingController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report listing'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Target Hostel Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: AppColors.error,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reporting $hostelName',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your report is confidential and reviewed by our team.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Selectable Issue Reasons
            Text(
              'What is wrong with this listing?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.reportReasons.length,
              itemBuilder: (context, index) {
                final reason = controller.reportReasons[index];

                return Obx(() {
                  final isSelected = controller.selectedReason.value == reason;

                  return GestureDetector(
                    onTap: () => controller.selectReason(reason),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.error
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColors.error
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              reason,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
            const SizedBox(height: 16),

            // 3. Additional Details Input
            Text(
              'Additional details (optional)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.detailsController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Explain what happened or share the actual rent quoted by the owner...',
              ),
            ),
            const SizedBox(height: 20),

            // 4. Evidence Upload Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Evidence (optional)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                OutlinedButton.icon(
                  onPressed: controller.addDummyEvidence,
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text('Add screenshot'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (controller.evidenceFiles.isEmpty) {
                return Text(
                  'Attach chat screenshots or photos to speed up verification.',
                  style: Theme.of(context).textTheme.bodyMedium,
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(controller.evidenceFiles.length, (i) {
                  return Chip(
                    avatar: const Icon(Icons.image_outlined,
                        size: 16, color: AppColors.primary),
                    label: Text(controller.evidenceFiles[i]),
                    onDeleted: () => controller.removeEvidence(i),
                  );
                }),
              );
            }),
          ],
        ),
      ),

      // 5. Bottom Submit Report Button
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
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => controller.submitReport(hostelName),
            child: const Text('Submit report'),
          ),
        ),
      ),
    );
  }
}