import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/view/owner/owner_request_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerRequestScreen extends StatelessWidget {
  const OwnerRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerDashboardController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return _RequestScreenBody(controller: controller, theme: theme, isDark: isDark);
  }
}

class _RequestScreenBody extends StatefulWidget {
  final OwnerDashboardController controller;
  final ThemeData theme;
  final bool isDark;

  const _RequestScreenBody({
    required this.controller,
    required this.theme,
    required this.isDark,
  });

  @override
  State<_RequestScreenBody> createState() => _RequestScreenBodyState();
}

class _RequestScreenBodyState extends State<_RequestScreenBody> {
  String selectedTab = "New";
  final List<String> tabs = ["New", "Visits", "Booked", "Past"];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: widget.isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
      ),
      child: SafeArea(
        child: Obx(() {
          final allReqs = widget.controller.requests;
          final filteredRequests = _filter(allReqs.toList());

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Requests",
                  style: GoogleFonts.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: widget.theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 18),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: tabs.map((tab) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _filterPill(tab),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                if (filteredRequests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text(
                        "No $selectedTab requests yet",
                        style: GoogleFonts.dmSans(fontSize: 15,
                            color: widget.theme.textTheme.bodyLarge?.color),
                      ),
                    ),
                  )
                else
                  ...filteredRequests.map((req) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => OwnerRequestDetailScreen(
                            requestId: req['id']));
                      },
                      child: _buildRequestCard(
                        name: req['seekerName'] ?? '',
                        details: (req['visitSlot'] ?? '').toString().isEmpty
                            ? '${req['roomType']} · ${req['moveInDate']}'
                            : '${req['roomType']} · Visit ${req['visitSlot']}',
                        status: req['status'] ?? '',
                      ),
                    ),
                  )),
              ],
            ),
          );
        }),
      ),
    );
  }

  List _filter(List all, [String? tab]) {
    final Map<String, List<String>> statuses = {
      'New': ['Pending', 'Accepted'],
      'Visits': ['Visit requested', 'Visit scheduled', 'Visited'],
      'Booked': ['Booked'],
      'Past': ['Rejected', 'Expired'],
    };
    return all
        .where((r) => statuses[tab ?? selectedTab]!.contains(r['status']))
        .toList();
  }

  Widget _filterPill(String label) {
    final isSelected = selectedTab == label;
    // Show how many requests are in New and Visits
    final count = ['New', 'Visits'].contains(label)
        ? _filter(widget.controller.requests.toList(), label).length
        : 0;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? (widget.isDark ? const Color(0xFF162544) : const Color(0xFFE0F2FE))
              : widget.theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF38BDF8)
                : (widget.isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          count > 0 ? '$label ($count)' : label,
          style: GoogleFonts.dmSans(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? const Color(0xFF38BDF8) : widget.theme.textTheme.bodyLarge?.color,
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard({required String name, required String details, required String status}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.primaryGradient),
            child: const Icon(Icons.person_outline_rounded, color: Color(0xFF0C1327), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.sora(
                        fontSize: 15, fontWeight: FontWeight.w600,
                        color: widget.theme.colorScheme.onSurface)),
                const SizedBox(height: 4),
                Text(details,
                    style: GoogleFonts.dmSans(
                        fontSize: 13, color: widget.theme.textTheme.bodyLarge?.color)),
              ],
            ),
          ),
          _statusBadge(status),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    if (['Expired', 'Rejected'].contains(status)) {
      return Text(status,
          style: GoogleFonts.dmSans(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: widget.theme.colorScheme.onSurface));
    }
    final badgeColor = ["Pending", "Visit requested"].contains(status) ? const Color(0xFFF59E0B) : const Color(0xFF60A5FA);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: widget.isDark ? 0.14 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600, color: badgeColor)),
    );
  }
}
