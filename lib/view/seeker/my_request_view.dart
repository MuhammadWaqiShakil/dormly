
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/request_controller.dart';
import 'package:dormly/view/widgets/request_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'request_timeline_view.dart';

class MyRequestsView extends StatelessWidget {
  MyRequestsView({super.key});

  final RequestController controller = Get.put(RequestController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final surface =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My requests'),
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Track your hostel applications',
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 20),

            // Request filters
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Obx(
                () => Row(
                  children: controller.tabs.map((tab) {
                    final selected =
                        controller.selectedTab.value == tab;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => controller.changeTab(tab),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tab,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // List heading and count
            Obx(() {
              final requests = controller.filteredRequests;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${controller.selectedTab.value} requests',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${requests.length} ${requests.length == 1 ? 'request' : 'requests'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              );
            }),

            const SizedBox(height: 14),

            // Request cards
            Expanded(
              child: Obx(() {
                final requests = controller.filteredRequests;

                if (requests.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(
                              alpha: 0.10,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.inbox_outlined,
                            size: 36,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No requests found',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your requests will appear here.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];

                    return RequestCard(
                      request: request,
                      onTap: () {
                        Get.to(
                          () => RequestTimelineView(
                            hostelName: request.hostelName,
                            roomType: request.roomType,
                          ),
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
