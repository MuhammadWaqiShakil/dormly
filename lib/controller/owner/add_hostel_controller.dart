import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class AddHostelController extends GetxController {
  var currentStep = 1.obs;
  var isSubmitting = false.obs;

  final List<String> stepTitles = [
    "Basics",
    "Location",
    "Photos",
    "Rooms",
    "Facilities, rules, safety",
    "Review and submit",
  ];

  var selectedType = "Boys".obs;

  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final areaController = TextEditingController();
  final descriptionController = TextEditingController();
  final addressController = TextEditingController();
  final gateTimingController = TextEditingController(text: "11:00 PM");
  final extraCostsController = TextEditingController(text: "Electricity billed separately");

  final MapController mapController = MapController();
  var currentLocation = Rxn<LatLng>();
  final RxBool isDragging = false.obs;
  var isLoadingLocation = false.obs;
  var locationError = RxnString();
  bool mapReady = false;

  var rooms = <Map<String, dynamic>>[].obs;

  void addRoom(String type, int rent, int beds) {
    rooms.add({
      'type': type,
      'rent': rent,
      'deposit': rent,
      'totalBeds': beds,
    });
  }

  void removeRoom(int index) {
    rooms.removeAt(index);
  }

  var selectedFacilities = <String>{"WiFi", "Meals", "UPS"}.obs;
  var selectedSafety = <String>{"CCTV", "Guard"}.obs;

  final List<String> facilitiesList = [
    "WiFi", "Meals", "UPS", "Laundry", "AC", "Hot water", "Parking",
  ];

  final List<String> safetyList = [
    "CCTV", "Guard", "Fire safety", "Female warden",
  ];

  @override
  void onInit() {
    super.onInit();
    getCurrentLocation();
  }

  void setType(String type) {
    selectedType.value = type;
  }

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }

  void toggleSafety(String item) {
    if (selectedSafety.contains(item)) {
      selectedSafety.remove(item);
    } else {
      selectedSafety.add(item);
    }
  }

  Future<void> getCurrentLocation() async {
    isLoadingLocation.value = true;
    locationError.value = null;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception("Please enable device location.");

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception("Location permission not granted.");
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 20),
        ),
      );

      final location = LatLng(position.latitude, position.longitude);
      currentLocation.value = location;
      isLoadingLocation.value = false;
      locationError.value = null;

      if (mapReady) mapController.move(location, 17);
    } catch (e) {
      isLoadingLocation.value = false;
      locationError.value = e.toString().replaceFirst('Exception: ', '');
    }
  }

  void onMapReady() {
    mapReady = true;
    if (currentLocation.value != null) {
      mapController.move(currentLocation.value!, 16);
    }
  }

  void zoomIn() {
    mapController.move(mapController.camera.center, mapController.camera.zoom + 1);
  }

  void zoomOut() {
    mapController.move(mapController.camera.center, mapController.camera.zoom - 1);
  }

  void nextStep() {
    if (currentStep.value == 1 &&
        (nameController.text.trim().isEmpty ||
            cityController.text.trim().isEmpty ||
            areaController.text.trim().isEmpty)) {
      Get.snackbar('Required', 'Enter hostel name, city and area',
          colorText: Colors.red);
    } else if (currentStep.value == 4 && rooms.isEmpty) {
      Get.snackbar('Required', 'Add at least one room type',
          colorText: Colors.red);
    } else if (currentStep.value < 6) {
      currentStep.value++;
    } else {
      submitHostel();
    }
  }

  void prevStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    } else {
      Get.back();
    }
  }

  Future<void> submitHostel() async {
    final user = AuthController.currentUser.value;
    isSubmitting.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.hostels),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'ownerId': user?['id'] ?? '',
          'name': nameController.text.trim(),
          'city': cityController.text.trim(),
          'area': areaController.text.trim(),
          'address': addressController.text.trim(),
          'description': descriptionController.text.trim(),
          'genderType': selectedType.value,
          'facilities': selectedFacilities.toList(),
          'safety': selectedSafety.toList(),
          'gateTiming': gateTimingController.text.trim(),
          'extraCosts': extraCostsController.text.trim(),
          'latitude': currentLocation.value?.latitude ?? 24.8607,
          'longitude': currentLocation.value?.longitude ?? 67.0011,
          'rooms': rooms.toList(),
          // Listing shows the cheapest rent and the total number of beds
          'price': rooms.map((r) => r['rent'] as int).reduce((a, b) => a < b ? a : b),
          'bedsLeft': rooms.fold<int>(0, (sum, r) => sum + (r['totalBeds'] as int)),
        }),
      );
      if (response.statusCode == 201) {
        if (Get.isRegistered<OwnerDashboardController>()) {
          Get.find<OwnerDashboardController>().fetchHostels();
        }
        Get.back();
        Get.snackbar('Submitted', 'Hostel submitted for approval!');
      } else {
        Get.snackbar('Error', 'Could not submit. Check required fields.');
      }
    } catch (_) {
      Get.snackbar('Error', 'No connection. Check backend is running.');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    cityController.dispose();
    areaController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    gateTimingController.dispose();
    extraCostsController.dispose();
    super.onClose();
  }
}
