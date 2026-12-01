import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterController extends GetxController {
  var priceRange = const RangeValues(8000, 22000).obs;
  var selectedGender = 'Boys'.obs;
  var selectedRoomType = 'Any'.obs;
  var selectedFacilities = <String>['WiFi', 'Meals'].obs;
  var minRating = 4.0.obs;
  var maxDistance = 5.0.obs;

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
    priceRange.value = const RangeValues(8000, 22000);
    selectedGender.value = 'Boys';
    selectedRoomType.value = 'Any';
    selectedFacilities.value = ['WiFi', 'Meals'];
    minRating.value = 4.0;
    maxDistance.value = 5.0;
  }

  void applyFilters() {
    Get.back();
    Get.snackbar(
      'Filters applied',
      'Showing ${selectedGender.value} hostels under Rs ${priceRange.value.end.round()}',
    );
  }
}