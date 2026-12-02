import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/explore_controller.dart';
import 'package:dormly/controller/seeker/explore_map_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:dormly/view/seeker/favorites_view.dart';
import 'package:dormly/view/seeker/filters_view.dart';
import 'package:dormly/view/seeker/hostel_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class ExploreScreen extends StatelessWidget {
  ExploreScreen({super.key});

// Keep only the local filters here (remove Get.put from up here)
  final RxString searchQuery = ''.obs;
  final RxString selectedChip = 'All'.obs;
  final List<String> quickChips = ['All', 'Verified', 'Boys', 'Girls'];

  List<HostelModel> _getHostels(ExploreController exploreController) {
    final List<HostelModel> list = exploreController.filteredHostels;
    final query = searchQuery.value.toLowerCase();

    return list.where((h) {
      final matchesText = query.isEmpty ||
          h.name.toLowerCase().contains(query) ||
          h.area.toLowerCase().contains(query);
      if (!matchesText) return false;

      if (selectedChip.value == 'Verified') return h.isVerified;
      if (selectedChip.value == 'Boys') {
        return h.genderType.toLowerCase().contains('boy');
      }
      if (selectedChip.value == 'Girls') {
        return h.genderType.toLowerCase().contains('girl');
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ExploreController exploreController =
        Get.put(ExploreController(), permanent: true);
    final ExploreMapController mapController =
        Get.put(ExploreMapController(), permanent: true);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Obx(() {
        final hostels = _getHostels(exploreController);
        final currentLoc = mapController.currentLocation.value;
        // 1. Build hostel markers from HostelModel coordinates
        final List<Marker> hostelMarkers = List.generate(hostels.length, (i) {
          final h = hostels[i];
          final isSelected = mapController.selectedIndex.value == i;

          return Marker(
            point: LatLng(h.latitude, h.longitude),
            width: 175,
            height: 40,
            child: GestureDetector(
              onTap: () => mapController.selectHostel(i, h.latitude, h.longitude),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xE6141418),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.25),
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          h.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '★${h.rating}',
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });

        return Stack(
          children: [
            // MAP LAYER
            Positioned.fill(
              child: FlutterMap(
                mapController: mapController.animatedMapController.mapController,
                options: MapOptions(
                  initialCenter:
                      currentLoc ?? const LatLng(24.8569, 67.2647),
                  initialZoom: 14.5,
                  interactionOptions: InteractionOptions(
                    flags: mapController.isDragging.value
                        ? InteractiveFlag.none
                        : InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.dormly.app',
                    tileBuilder: mapController.useDarkMap.value ? darkModeTileBuilder : null,
                    ),
                  MarkerLayer(
                    markers: [
                      ...hostelMarkers,

                      // Draggable User Location Pin
                      if (currentLoc != null)
                        Marker(
                          point: currentLoc,
                          width: 50,
                          height: 50,
                          child: GestureDetector(
                            onPanStart: (_) => mapController.startDragging(),
                            onPanUpdate: (d) =>
                                mapController.updatePinPosition(d.delta),
                            onPanEnd: (_) => mapController.stopDragging(),
                            onPanCancel: () => mapController.stopDragging(),
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blueAccent,
                              size: 36,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // TOP SEARCH BAR + LOCATION PILL
            Positioned(
              top: topPad + 10,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.tune_rounded),
                          onPressed: () => Get.to(() => FiltersView()),
                        ),
                        Expanded(
                          child: TextField(
                            onChanged: (val) => searchQuery.value = val,
                            decoration: const InputDecoration(
                              hintText: 'Search hostels or areas...',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.favorite_border_rounded),
                          onPressed: () => Get.to(() => FavoritesView()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xE6141418),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.push_pin_rounded,
                            color: AppColors.error, size: 14),
                        SizedBox(width: 6),
                        Text(
                          'Near FAST, Karachi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // RIGHT MAP CONTROLS (MAP STYLE & MY LOCATION)
            Positioned(
              right: 16,
              top: topPad + 130,
              child: Column(
                children: [
                  _mapButton(
                    icon: Icons.layers_outlined,
                    onTap: mapController.toggleMapTheme,
                  ),
                  const SizedBox(height: 10),
                  _mapButton(
                    icon: Icons.my_location_rounded,
                    color: AppColors.primary,
                    onTap: mapController.getUserLocation,
                  ),
                ],
              ),
            ),

            // BOTTOM QUICK PILLS + RECOMMENDED SHEET
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Quick Filter Chips
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: quickChips.length,
                      itemBuilder: (context, i) {
                        final label = quickChips[i];
                        final active = selectedChip.value == label;
                        return GestureDetector(
                          onTap: () => selectedChip.value = label,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : const Color(0xE6141418),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Bottom Curved Card Sheet
                  Container(
                    padding: const EdgeInsets.only(top: 10, bottom: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Drag Handle
                        Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Header Row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recommended for You',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              TextButton(
                                onPressed: () => Get.to(() => FiltersView()),
                                child: Text('View All (${hostels.length}) ›'),
                              ),
                            ],
                          ),
                        ),

                        // Horizontal Hostel Cards
                        SizedBox(
                          height: 210,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: hostels.length,
                            itemBuilder: (context, i) {
                              final h = hostels[i];
                              final isSelected =
                                  mapController.selectedIndex.value == i;

                              return GestureDetector(
                                onTap: () => mapController.selectHostel(
                                    i, h.latitude, h.longitude),
                                child: Container(
                                  width: 245,
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurfaceElevated
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.lightBorder),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Card Top Banner
                                      Container(
                                        height: 85,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          gradient: AppColors.primaryGradient,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.apartment_rounded,
                                          color: Colors.white54,
                                          size: 38,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // Name & Rating
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              h.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                          ),
                                          Text(
                                            '★ ${h.rating}',
                                            style: const TextStyle(
                                              color: AppColors.warning,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '${h.distanceText} · ${h.area}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                      const Spacer(),

                                      // Price & View Button
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'PKR ${h.price}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w800),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 6),
                                              minimumSize: Size.zero,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),
                                            onPressed: () => Get.to(
                                              () => HostelDetailView(hostel: h),
                                            ),
                                            child: const Text('View ›',
                                                style: TextStyle(fontSize: 12)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(
          color: Color(0xE6141418),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}