import 'package:dormly/view/owner/edit_hostel_screen.dart';
import 'package:dormly/view/owner/owner_request_detail_screen.dart';
import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/app_route.dart';
import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/view/widgets/owner/hostel_card.dart';
import 'package:dormly/view/widgets/owner/request_card.dart';
import 'package:dormly/view/widgets/owner/stat_card_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  Widget _requestList(
      BuildContext context, List<dynamic> requests, String emptyText) {
    if (requests.isEmpty) {
      return Text(
        emptyText,
        style: GoogleFonts.dmSans(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyLarge?.color),
      );
    }
    return Column(
      children: requests.map((r) {
        final visit = (r['visitSlot'] ?? '').toString();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () =>
                Get.to(() => OwnerRequestDetailScreen(requestId: r['id'])),
            child: BuildRequestCard(
              context,
              name: r['seekerName'] ?? '',
              details: visit.isEmpty
                  ? '${r['roomType']} · ${r['moveInDate']}'
                  : 'Visit $visit',
              badge: r['status'] == 'Pending' ? 'New' : 'Visit',
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerDashboardController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
      ),
      child: SafeArea(
        child: Obx(() => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dashboard",
                      style: GoogleFonts.sora(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.toNamed(AppRoute.addHostel),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: AppTheme.primaryGradient,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.add_circle_outline_rounded,
                                      size: 20, color: Color(0xFF0C1327)),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Add\nHostel",
                                    style: GoogleFonts.sora(
                                      fontSize: 14,
                                      height: 1.2,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0C1327),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Obx(() => StatCardDashboard(
                          context,
                          title: "Requests",
                          value: "${controller.pendingRequestCount}",
                          icon: Icons.description_outlined,
                        )),

                        const SizedBox(width: 10),

                        Obx(() => StatCardDashboard(
                          context,
                          title: "Beds left",
                          value: "${controller.totalBedsLeft}",
                          icon: Icons.bed_outlined,
                        )),
                      ],
                    ),

                    const SizedBox(height: 28),

                    Text(
                      "Needs your action",
                      style: GoogleFonts.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Obx(() => _requestList(context,
                        controller.actionRequests, "Nothing waiting for you")),

                    const SizedBox(height: 20),

                    Text(
                      "Upcoming visits",
                      style: GoogleFonts.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Obx(() => _requestList(context, controller.upcomingVisits,
                        "No confirmed visits yet")),

                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "My hostels",
                          style: GoogleFonts.sora(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoute.addHostel),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF16233B) : const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark ? const Color(0xFF1E2F52) : const Color(0xFFBAE6FD),
                              ),
                            ),
                            child: Text(
                              "+ Add",
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF38BDF8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Obx(() {
                      if (controller.hostels.isEmpty) {
                        return Text(
                          "No hostels yet. Add your first hostel!",
                          style: GoogleFonts.dmSans(
                              fontSize: 14, color: theme.textTheme.bodyLarge?.color),
                        );
                      }
                      return Column(
                        children: controller.hostels.map((h) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: HostelCard(
                            context,
                            title: h.name,
                            statusText: h.status.isEmpty
                                ? 'Live · ${h.bedsLeft} beds left'
                                : '${h.status} · ${h.bedsLeft} beds left',
                            isVerified: h.isVerified,
                            onEdit: () => Get.to(() => EditHostelScreen(hostel: h)),
                          ),
                        )).toList(),
                      );
                    }),
                  ],
                ),
              )),
      ),
    );
  }
}
