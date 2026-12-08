import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/location_controller.dart';
import 'package:dormly/controller/seeker/hostel_detail_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'hostel_reviews_view.dart';
import 'report_listing_view.dart';
import 'send_request_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class HostelDetailView extends StatelessWidget {
  final HostelModel hostel;

  HostelDetailView({super.key, required this.hostel});

  // Tagged by id so one hostel never shows another's favorite state
  late final HostelDetailController controller =
      Get.put(HostelDetailController(), tag: hostel.id);

  Future<void> _openDirections() async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${hostel.latitude},${hostel.longitude}',
    });
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Could not open maps', '${hostel.latitude}, ${hostel.longitude}');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Load hostel details and check favorite status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.hostel.value == null) {
        controller.loadHostel(hostel.id);
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Use live hostel from controller if available, else the passed-in one
    final h = controller.hostel.value ?? hostel;

    return Scaffold(
      appBar: AppBar(
        title: Text(hostel.name),
        actions: [
          Obx(() => IconButton(
            onPressed: controller.toggleFavorite,
            icon: Icon(
              controller.isFavorite.value
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: controller.isFavorite.value ? AppColors.error : null,
            ),
          )),
          IconButton(
            tooltip: 'Report listing',
            onPressed: () => Get.to(() => ReportListingView(hostelName: hostel.name)),
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.apartment_rounded, color: Colors.white, size: 64),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (hostel.isVerified)
                  Row(
                    children: const [
                      Icon(Icons.verified, color: AppColors.primary, size: 16),
                      SizedBox(width: 6),
                      Text('Verified owner',
                          style: TextStyle(
                              color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(hostel.genderType,
                      style: const TextStyle(
                          color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            GestureDetector(
              onTap: () => Get.to(() => HostelReviewsView(hostelName: hostel.name, hostelId: hostel.id)),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() => Text(
                      '★ ${hostel.rating} · ${hostel.area} · ${LocationController.to.distanceLabel(hostel)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Safety Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Safety', style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '${h.safety.length * 2}/10',
                        style: const TextStyle(
                            color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (h.safety.isNotEmpty ? h.safety : ['CCTV', 'Guard']).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(tag, style: Theme.of(context).textTheme.labelMedium),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Room info
            Text('Rooms', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(
              '${h.bedsLeft} beds left',
              style: const TextStyle(
                  color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...(h.rooms.isNotEmpty ? h.rooms : [{'type': 'Standard', 'rent': h.price}])
                .map((room) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${room['type']} room',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('Rs ${room['rent']}',
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                    )),
            const SizedBox(height: 14),

            // Facilities
            Text('Facilities', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (h.facilities.isNotEmpty ? h.facilities : ['WiFi', 'Meals', 'UPS'])
                  .map((f) => Chip(label: Text(f)))
                  .toList(),
            ),
            const SizedBox(height: 18),

            if (h.description.isNotEmpty) ...[
              Text('About', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(h.description, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
            ],

            // Location
            Text('Location', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            if (hostel.address.isNotEmpty)
              Text(hostel.address, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 200,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(hostel.latitude, hostel.longitude),
                    initialZoom: 15,
                    // Static preview, so dragging it still scrolls the page
                    interactionOptions:
                        const InteractionOptions(flags: InteractiveFlag.none),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.dormly.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(hostel.latitude, hostel.longitude),
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(Icons.location_on,
                              size: 44, color: AppColors.error),
                        ),
                      ],
                    ),
                    const SimpleAttributionWidget(
                      source: Text('OpenStreetMap contributors'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openDirections,
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Get directions'),
              ),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Never pay an advance before visiting the hostel.',
                      style: TextStyle(
                          color: AppColors.warning, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
              top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('From', style: Theme.of(context).textTheme.labelMedium),
                  Text('Rs ${hostel.price}', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => controller.openChat(hostel),
                  child: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.to(() => SendRequestView(hostel: hostel)),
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
