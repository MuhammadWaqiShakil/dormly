import 'package:dormly/controller/location_controller.dart';
import 'package:dormly/controller/seeker/filter_controller.dart';
import 'package:flutter/material.dart';
import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ExploreController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchHostels(silent: true);

  var selectedFilter = 'All'.obs;
  var searchQuery = ''.obs;
  var currentNavIndex = 0.obs;
  var isLoading = false.obs;

  final List<String> filters = ['All', 'Boys', 'Girls', 'Under 15k', 'Meals'];

  var allHostels = <HostelModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchHostels();
  }

  Future<void> fetchHostels({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    try {
      final uri = Uri.parse(ApiConstants.hostels).replace(queryParameters: _buildQueryParams());
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        allHostels.value = data.map((h) => HostelModel.fromJson(h)).toList();
      }
    } catch (e) {
      // Keep list empty if offline
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, String> _buildQueryParams() {
    final params = <String, String>{};
    if (searchQuery.value.isNotEmpty) params['search'] = searchQuery.value;
    switch (selectedFilter.value) {
      case 'Boys':
        params['gender'] = 'Boys';
        break;
      case 'Girls':
        params['gender'] = 'Girls';
        break;
      case 'Under 15k':
        params['maxPrice'] = '15000';
        break;
      case 'Meals':
        params['hasMeals'] = 'true';
        break;
    }
    return params;
  }

  // Set by the Filters screen; empty means no extra filtering
  var extraFilters = <String, dynamic>{}.obs;

  List<HostelModel> get filteredHostels {
    if (extraFilters.isEmpty) return allHostels.toList();
    return allHostels.where(_matchesFilters).toList();
  }

  bool _matchesFilters(HostelModel hostel) {
    final RangeValues price = extraFilters['price'];
    final String gender = extraFilters['gender'];
    final String roomType = extraFilters['roomType'];
    final List<String> facilities = extraFilters['facilities'];
    final double minRating = extraFilters['rating'];
    final double maxKm = extraFilters['distance'];

    if (hostel.price < price.start || hostel.price > price.end) return false;
    if (gender != 'All' && hostel.genderType != gender) return false;
    if (roomType != 'Any' && !hostel.rooms.any((r) => r['type'] == roomType)) {
      return false;
    }
    for (final facility in facilities) {
      final hasIt = hostel.facilities.contains(facility) ||
          (facility == 'AC' && hostel.facilities.contains('Air Conditioning'));
      if (!hasIt) return false;
    }
    if (hostel.rating < minRating) return false;

    // Distance uses latitude/longitude, so it needs the device location
    final meters = LocationController.to.metersTo(hostel);
    if (maxKm < FilterController.anyDistance &&
        meters != null &&
        meters > maxKm * 1000) {
      return false;
    }
    return true;
  }

  void changeFilter(String filter) {
    selectedFilter.value = filter;
    fetchHostels();
  }

  void updateSearch(String query) {
    searchQuery.value = query;
    fetchHostels();
  }

  void changeNavIndex(int index) {
    currentNavIndex.value = index;
  }
}
