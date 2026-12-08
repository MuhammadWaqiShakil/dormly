import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';


Widget buildStep2Location(
    BuildContext context,
    AddHostelController controller,
    ) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8).withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF38BDF8),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Please make sure you are physically present at your hostel before selecting the location. Drag the marker to adjust the exact hostel location.",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    height: 1.5,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 400,
            width: double.infinity,
            child: FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: controller.currentLocation.value ??
                    const LatLng(24.8607, 67.0011),
                initialZoom: 13,
                maxZoom: 19,
                onMapReady: controller.onMapReady,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.dormly.app',
                ),

                // Draggable Location Marker
                Obx(() {
                  final loc = controller.currentLocation.value;

                  if (loc == null) {
                    return const SizedBox.shrink();
                  }

                  return MarkerLayer(
                    markers: [
                      Marker(
                        point: loc,
                        width: 60,
                        height: 60,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,

                          onPanStart: (details) {
                            controller.isDragging.value = true;
                          },

                          onPanUpdate: (details) {
                            final oldPoint = controller.mapController.camera
                                .latLngToScreenOffset(
                              controller.currentLocation.value!,
                            );

                            final newPoint = oldPoint + details.delta;

                            final newLocation = controller.mapController
                                .camera
                                .screenOffsetToLatLng(newPoint);

                            controller.currentLocation.value = newLocation;
                          },

                          onPanEnd: (details) {
                            controller.isDragging.value = false;

                            debugPrint(
                              'Updated Latitude: ${controller.currentLocation.value!.latitude}',
                            );

                            debugPrint(
                              'Updated Longitude: ${controller.currentLocation.value!.longitude}',
                            );
                          },

                          onPanCancel: () {
                            controller.isDragging.value = false;
                          },

                          child: Icon(
                            Icons.location_pin,
                            color: controller.isDragging.value
                                ? Colors.orange
                                : Colors.red,
                            size: 45,
                          ),
                        ),
                      ),
                    ],
                  );
                }),

                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      '© OpenStreetMap contributors',
                    ),
                  ],
                ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: Column(
                    children: [
                      _mapControlButton(
                        context,
                        icon: Icons.add,
                        onPressed: controller.zoomIn,
                      ),
                      const SizedBox(height: 8),
                      _mapControlButton(
                        context,
                        icon: Icons.remove,
                        onPressed: controller.zoomOut,
                      ),
                      const SizedBox(height: 8),
                      _mapControlButton(
                        context,
                        icon: Icons.my_location,
                        onPressed: controller.getCurrentLocation,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Loading Indicator
        Obx(() {
          if (!controller.isLoadingLocation.value) {
            return const SizedBox.shrink();
          }

          return const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text("Getting your location..."),
            ],
          );
        }),

        // Location Error
        Obx(() {
          final error = controller.locationError.value;

          if (error == null) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 13,
                  ),
                ),
                TextButton(
                  onPressed: controller.getCurrentLocation,
                  child: const Text("Try again"),
                ),
              ],
            ),
          );
        }),

        // Selected Location Details
        Obx(() {
          final loc = controller.currentLocation.value;

          if (loc == null) {
            return const SizedBox.shrink();
          }

          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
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
                  "Selected Hostel Location",
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  "Latitude: ${loc.latitude.toStringAsFixed(6)}",
                  style: GoogleFonts.dmSans(fontSize: 12),
                ),

                Text(
                  "Longitude: ${loc.longitude.toStringAsFixed(6)}",
                  style: GoogleFonts.dmSans(fontSize: 12),
                ),

                const SizedBox(height: 18),

                FieldLabel(context, "Address"),

                const SizedBox(height: 10),

                TextField(
                  controller: controller.addressController,
                  style: GoogleFonts.dmSans(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15,
                  ),
                  cursorColor: theme.colorScheme.primary,
                  decoration: CustomTextFieldDecoration.build(
                    context,
                    "Street 5, DHA, Karachi",
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

Widget _mapControlButton(
    BuildContext context, {
      required IconData icon,
      required VoidCallback onPressed,
    }) {
  final theme = Theme.of(context);

  return Material(
    color: theme.colorScheme.surface,
    elevation: 3,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onPressed,
      child: SizedBox(
        height: 42,
        width: 42,
        child: Icon(
          icon,
          size: 21,
          color: theme.colorScheme.onSurface,
        ),
      ),
    ),
  );
}
