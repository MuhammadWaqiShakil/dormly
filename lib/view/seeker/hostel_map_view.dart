import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/location_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/hostel_cards.dart';
import 'hostel_detail_view.dart';

class HostelMapView extends StatefulWidget {
  final List<HostelModel> hostels;

  const HostelMapView({super.key, required this.hostels});

  @override
  State<HostelMapView> createState() => _HostelMapViewState();
}

class _HostelMapViewState extends State<HostelMapView> {
  final _map = MapController();
  final _location = LocationController.to;
  HostelModel? _selected;

  LatLng _point(HostelModel h) => LatLng(h.latitude, h.longitude);

  Future<void> _goToMe() async {
    final found = await _location.locate();
    if (!mounted) return;
    if (found) {
      _map.move(_location.position.value!, 13);
    } else {
      Get.snackbar('Location unavailable',
          'Turn on location access to see where you are.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.hostels.map(_point).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Hostels on map')),
      floatingActionButton: _selected == null
          ? FloatingActionButton(
              onPressed: _goToMe,
              child: const Icon(Icons.my_location_rounded),
            )
          : null,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter:
                  points.isEmpty ? const LatLng(31.5204, 74.3587) : points.first,
              initialZoom: 12,
              maxZoom: 19,
              initialCameraFit: points.length > 1
                  ? CameraFit.coordinates(
                      coordinates: points,
                      padding: const EdgeInsets.all(60),
                      maxZoom: 14,
                    )
                  : null,
              onTap: (_, _) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.dormly.app',
              ),
              Obx(() {
                final me = _location.position.value;
                return MarkerLayer(
                  markers: [
                    if (me != null)
                      Marker(
                        point: me,
                        width: 22,
                        height: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ...widget.hostels.map(
                      (h) => Marker(
                        point: _point(h),
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = h),
                          child: Icon(
                            Icons.location_on,
                            size: 44,
                            color: _selected?.id == h.id
                                ? AppColors.primary
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
            ],
          ),
          if (_selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 24,
              child: HostelCard(
                hostel: _selected!,
                onTap: () =>
                    Get.to(() => HostelDetailView(hostel: _selected!)),
              ),
            ),
        ],
      ),
    );
  }
}
