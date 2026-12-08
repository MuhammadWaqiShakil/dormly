import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/app/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerRequestDetailScreen extends StatelessWidget {
  final String requestId;

  const OwnerRequestDetailScreen({
    super.key,
    required this.requestId,
  });

  // The button that moves the request to its next step
  static const Map<String, List<String>> nextStep = {
    "Pending": ["Accept", "Accepted"],
    "Visit requested": ["Confirm visit", "Visit scheduled"],
    "Visit scheduled": ["Mark visited", "Visited"],
    "Visited": ["Mark booked", "Booked"],
  };

  static const Map<String, String> hints = {
    "Pending": "Accept this request, or reject it.",
    "Accepted": "Waiting for the seeker to pick a visit time.",
    "Visit requested": "The seeker asked for this visit time. Confirm it.",
    "Visit scheduled": "Mark visited after the seeker has seen the hostel.",
    "Visited": "Mark booked once the seeker takes the room.",
    "Booked": "This bed is booked.",
    "Rejected": "You rejected this request.",
    "Expired": "This request expired.",
  };

  // Turns a request from the API into the values this screen shows
  static Map<String, String> fromApi(dynamic req) => {
        "id": req['id'] ?? '',
        "name": req['seekerName'] ?? '',
        "subtitle": req['seekerSubtitle'] ?? '',
        "room": req['roomType'] ?? '',
        "moveIn": req['moveInDate'] ?? '',
        "budget": req['budget'] ?? '',
        "message": req['message'] ?? '',
        "status": req['status'] ?? '',
        "visitSlot": req['visitSlot'] ?? '',
      };

  Future<void> _setStatus(String status) => Get.find<OwnerDashboardController>()
      .updateRequestStatus(requestId, status);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerDashboardController>();

    return Obx(() {
      final data =
          controller.requests.firstWhereOrNull((r) => r['id'] == requestId);
      if (data == null) {
        return Scaffold(
          appBar: AppBar(title: const Text("Request")),
          body: const Center(child: Text("This request no longer exists.")),
        );
      }
      return _content(context, fromApi(data));
    });
  }

  Widget _content(BuildContext context, Map<String, String> request) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final detailItems = [
      {"label": "Status", "value": request["status"] ?? ""},
      {"label": "Room", "value": request["room"] ?? "Double"},
      {"label": "Move-in", "value": request["moveIn"] ?? "1 Dec"},
      {"label": "Budget", "value": request["budget"] ?? "Rs 10–14k"},
      if ((request["visitSlot"] ?? "").isNotEmpty)
        {"label": "Visit", "value": request["visitSlot"]!},
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E283F)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: theme.colorScheme.onSurface,
                        ),
                        onPressed: () => Get.back(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "Request",
                      style: GoogleFonts.sora(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF1E283F)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request["name"] ?? "Hamza Khan",
                              style: GoogleFonts.sora(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              request["subtitle"] ?? "FAST University · Verified phone",
                              style: GoogleFonts.dmSans(
                                fontSize: 13.5,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF1E283F)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    children: detailItems.map((item) {
                      final isLast = detailItems.indexOf(item) == detailItems.length - 1;
                      return Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item["label"]!,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Text(
                              textAlign: TextAlign.end,
                              item["value"]!,
                              style: GoogleFonts.sora(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF1E283F)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Message",
                        style: GoogleFonts.dmSans(
                          fontSize: 13.5,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request["message"] ?? "I would like to visit this week.",
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  hints[request["status"]] ?? "",
                  style: GoogleFonts.dmSans(
                    fontSize: 13.5,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 14),
                // Booked, rejected and expired requests are final
                if (!["Booked", "Rejected", "Expired"].contains(request["status"]))
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => _setStatus("Rejected"),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: isDark
                                ? const Color(0xFF281922)
                                : const Color(0xFFFEE2E2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                          child: Text(
                            "Reject",
                            style: GoogleFonts.dmSans(
                              color: isDark
                                  ? const Color(0xFFF87171)
                                  : const Color(0xFFDC2626),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (nextStep.containsKey(request["status"])) ...[
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: ElevatedButton(
                          onPressed: () =>
                              _setStatus(nextStep[request["status"]]![1]),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            nextStep[request["status"]]![0],
                            style: GoogleFonts.dmSans(
                              color: const Color(0xFF0C1327),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}