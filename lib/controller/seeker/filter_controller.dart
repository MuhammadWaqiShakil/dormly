import 'package:dormly/controller/seeker/explore_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterController extends GetxController {
  static const double anyDistance = 15.0;

  var priceRange = const RangeValues(5000, 40000).obs;
  var selectedGender = 'All'.obs;
  var selectedRoomType = 'Any'.obs;
  var selectedFacilities = <String>[].obs;
  var minRating = 0.0.obs;
  var maxDistance = anyDistance.obs;

  final ExploreController explore = Get.find<ExploreController>();

  @override
  void onInit() {
    super.onInit();
    // Reopening the screen shows what is currently applied
    final applied = explore.extraFilters;
    if (applied.isEmpty) return;
    priceRange.value = applied['price'];
    selectedGender.value = applied['gender'];
    selectedRoomType.value = applied['roomType'];
    selectedFacilities.value = List<String>.from(applied['facilities']);
    minRating.value = applied['rating'];
    maxDistance.value = applied['distance'];
  }

  final List<String> genderOptions = ['All', 'Boys', 'Girls'];
  final List<String> roomTypeOptions = ['Any', 'Single', 'Double', 'Triple'];
  final List<String> facilityOptions = [
    'WiFi',
    'Meals',
    'UPS',
    'AC',
    'Laundry',
    'Hot water',
  ];
  final List<double> ratingOptions = [0.0, 3.5, 4.0, 4.5];

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }

  void resetFilters() {
    priceRange.value = const RangeValues(5000, 40000);
    selectedGender.value = 'All';
    selectedRoomType.value = 'Any';
    selectedFacilities.value = [];
    minRating.value = 0.0;
    maxDistance.value = anyDistance;
    explore.extraFilters.clear();
  }

  void applyFilters() {
    explore.extraFilters.value = {
      'price': priceRange.value,
      'gender': selectedGender.value,
      'roomType': selectedRoomType.value,
      'facilities': selectedFacilities.toList(),
      'rating': minRating.value,
      'distance': maxDistance.value,
    };
    Get.back();
  }
}
