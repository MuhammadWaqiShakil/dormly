import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class AddHostelController extends GetxController {
  var currentStep = 1.obs;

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
  var isLoadingLocation = false.obs;
  var locationError = RxnString();
  bool mapReady = false;

  var selectedFacilities = <String>{"WiFi", "Meals", "UPS"}.obs;
  var selectedSafety = <String>{"CCTV", "Guard"}.obs;

  final List<String> facilitiesList = [
    "WiFi",
    "Meals",
    "UPS",
    "Laundry",
    "AC",
    "Hot water",
    "Parking",
  ];

  final List<String> safetyList = [
    "CCTV",
    "Guard",
    "Fire safety",
    "Female warden",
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
      if (!serviceEnabled) {
        throw Exception("Please enable device location.");
      }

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

      if (mapReady) {
        mapController.move(location, 17);
      }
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
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom + 1,
    );
  }

  void zoomOut() {
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom - 1,
    );
  }

  void nextStep() {
    if (currentStep.value < 6) {
      currentStep.value++;
    } else {
      Get.back();
    }
  }

  void prevStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    } else {
      Get.back();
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