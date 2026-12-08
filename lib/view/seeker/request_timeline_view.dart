import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/request_controller.dart';
import 'package:dormly/model/request_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'schedule_visit_view.dart';

class RequestTimelineView extends StatelessWidget {
  final String requestId;

  RequestTimelineView({super.key, required this.requestId});

  // Shared with the requests list, which keeps it up to date
  final RequestController controller = Get.find<RequestController>();

  static const _steps = [
    {'status': 'Pending', 'title': 'Requested', 'subtitle': 'Request sent to the owner'},
    {'status': 'Accepted', 'title': 'Accepted', 'subtitle': 'Owner accepted. Pick a visit time'},
    {'status': 'Visit requested', 'title': 'Visit requested', 'subtitle': 'Waiting for the owner to confirm'},
    {'status': 'Visit scheduled', 'title': 'Visit scheduled', 'subtitle': 'Owner confirmed. Go and see the hostel'},
    {'status': 'Visited', 'title': 'Visited', 'subtitle': 'Waiting for the owner to confirm booking'},
    {'status': 'Booked', 'title': 'Booked', 'subtitle': 'Your bed is booked'},
  ];

  Future<void> _schedule(RequestModel request) async {
    final slot = await Get.to(
      () => ScheduleVisitView(hostelName: request.hostelName),
    );
    if (slot is String) await controller.setVisitSlot(request, slot);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final request =
          controller.allRequests.firstWhereOrNull((r) => r.id == requestId);
      if (request == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Request timeline')),
          body: const Center(child: Text('This request no longer exists.')),
        );
      }
      return _content(context, request);
    });
  }

  Widget _content(BuildContext context, RequestModel request) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Rejected and expired requests never got past the first step
    final current = _steps.indexWhere((s) => s['status'] == request.status);
    final step = current < 0 ? 0 : current;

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
                      Expanded(
                        child: Text(
                          request.hostelName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          request.status,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${request.roomType} · Move in ${request.moveInDate}',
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
                      Expanded(
                        child: Text(
                        'Visit: ${request.visitSlot.isEmpty ? "not picked yet" : request.visitSlot}',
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
            ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  final isCompleted = index < step;
                  final isCurrent = index == step;
                  final isLast = index == _steps.length - 1;

                  final Color dotColor = isCompleted
                      ? AppColors.success
                      : (isCurrent
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder));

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
                                Text(
                                  _steps[index]['title']!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: (isCompleted || isCurrent)
                                            ? null
                                            : (isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary),
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _steps[index]['subtitle']!,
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
          ],
        ),
      ),

      // 3. Only open requests can still be given a visit time
      bottomNavigationBar: !request.isActive || request.status == 'Visited'
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SafeArea(
                child: OutlinedButton(
                  onPressed: () => _schedule(request),
                  child: Text(request.visitSlot.isEmpty
                      ? 'Pick a visit time'
                      : 'Reschedule visit'),
                ),
              ),
            ),
    );
  }
}
