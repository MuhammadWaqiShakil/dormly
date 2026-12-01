import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/app_route.dart';
import 'package:dormly/view/owner/add_hostel_screen.dart';
import 'package:dormly/view/widgets/owner/hostel_card.dart';
import 'package:dormly/view/widgets/owner/request_card.dart';
import 'package:dormly/view/widgets/owner/stat_card_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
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
                      onTap: () {
                       Get.toNamed(AppRoute.addHostel);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 20,
                              color: Color(0xFF0C1327),
                            ),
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

                  StatCardDashboard(
                    context,
                    title: "Requests",
                    value: "17",
                    icon: Icons.description_outlined,
                  ),

                  const SizedBox(width: 10),

                  StatCardDashboard(
                    context,
                    title: "Beds left",
                    value: "4",
                    icon: Icons.bed_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                "Pending requests",
                style: GoogleFonts.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 14),

              BuildRequestCard(
                context,
                name: "Hamza Khan",
                details: "Double · 1 Dec",
              ),

              const SizedBox(height: 12),

              BuildRequestCard(
                context,
                name: "Bilal Sheikh",
                details: "Single · 5 Dec",
              ),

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
                    onTap: () {
                     Get.toNamed(AppRoute.addHostel);
                    },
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

              HostelCard(
                context,
                title: "Sunrise Hostel",
                statusText: "Live · 3 beds left",
                isVerified: true,
                onEdit: () {
                  print("Edit Sunrise Hostel");
                },
              ),

              const SizedBox(height: 16),

              HostelCard(
                context,
                title: "Cedar House",
                statusText: "Pending approval",
                isVerified: true,
                onEdit: () {
                  print("Edit Cedar House");
                },
              ),

              const SizedBox(height: 16),

              HostelCard(
                context,
                title: "Green Villa",
                statusText: "Draft",
                isVerified: true,
                onEdit: () {
                  print("Edit Green Villa");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }



}