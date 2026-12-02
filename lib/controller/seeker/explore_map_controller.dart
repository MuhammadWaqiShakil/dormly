import 'package:flutter/material.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class ExploreMapController extends GetxController
    with GetTickerProviderStateMixin {
  late final AnimatedMapController animatedMapController;

  // Reactive map states
  var currentLocation = Rxn<LatLng>(const LatLng(24.8569, 67.2647));
  var isDragging = false.obs;
  var useDarkMap = true.obs;
  var selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    animatedMapController = AnimatedMapController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      cancelPreviousAnimations: true,
    );
    getUserLocation();
  }

  // Smoothly glide camera to any point
  void moveToPoint(LatLng point, {double zoom = 15.0}) {
    animatedMapController.animateTo(dest: point, zoom: zoom);
  }

  // Highlight tapped hostel pin and animate map to it
  void selectHostel(int index, double lat, double lng) {
    selectedIndex.value = index;
    moveToPoint(LatLng(lat, lng), zoom: 15.2);
  }

  // Switch between Dark Map and standard OpenStreetMap
  void toggleMapTheme() {
    useDarkMap.value = !useDarkMap.value;
  }

  // Drag logic for your currentLocation pin
  void startDragging() => isDragging.value = true;

  void updatePinPosition(Offset delta) {
    if (currentLocation.value == null) return;
    final camera = animatedMapController.mapController.camera;
    final oldPoint = camera.latLngToScreenOffset(currentLocation.value!);
    final newPoint = oldPoint + delta;
    currentLocation.value = camera.screenOffsetToLatLng(newPoint);
  }

  void stopDragging() {
    isDragging.value = false;
    if (currentLocation.value != null) {
      debugPrint("UPDATED LAT ${currentLocation.value!.latitude}");
      debugPrint("UPDATED LONG ${currentLocation.value!.longitude}");
    }
  }

  // Fetch live GPS location with Geolocator
  Future<void> getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final livePoint = LatLng(pos.latitude, pos.longitude);
      currentLocation.value = livePoint;
      moveToPoint(livePoint, zoom: 15.0);
    } catch (_) {
      // Keeps default Karachi location if GPS fails or is denied
    }
  }

  @override
  void onClose() {
    animatedMapController.dispose();
    super.onClose();
  }
}