import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class EditHostelController extends GetxController {
  final HostelModel hostel;

  EditHostelController(this.hostel);

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final bedsController = TextEditingController();
  final descriptionController = TextEditingController();
  final gateTimingController = TextEditingController();
  final extraCostsController = TextEditingController();
  var selectedFacilities = <String>[].obs;

  final List<String> facilitiesList = [
    "WiFi", "Meals", "UPS", "Laundry", "AC", "Hot water", "Parking",
  ];

  @override
  void onInit() {
    super.onInit();
    nameController.text = hostel.name;
    priceController.text = '${hostel.price}';
    bedsController.text = '${hostel.bedsLeft}';
    descriptionController.text = hostel.description;
    gateTimingController.text = hostel.gateTiming;
    extraCostsController.text = hostel.extraCosts;
    selectedFacilities.value = List<String>.from(hostel.facilities);
  }

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }

  Future<void> saveHostel() async {
    final price = int.tryParse(priceController.text.trim());
    final beds = int.tryParse(bedsController.text.trim());
    if (nameController.text.trim().isEmpty || price == null || beds == null) {
      Get.snackbar('Required', 'Enter a name, and numbers for rent and beds',
          colorText: Colors.red);
      return;
    }
    await _send(
      () => http.put(
        Uri.parse('${ApiConstants.hostels}/${hostel.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': nameController.text.trim(),
          'price': price,
          'bedsLeft': beds,
          'description': descriptionController.text.trim(),
          'gateTiming': gateTimingController.text.trim(),
          'extraCosts': extraCostsController.text.trim(),
          'facilities': selectedFacilities.toList(),
          'hasMeals': selectedFacilities.contains('Meals'),
        }),
      ),
      'Hostel updated',
    );
  }

  void confirmDelete() {
    Get.defaultDialog(
      title: 'Delete hostel?',
      middleText: '${hostel.name} will be removed. This cannot be undone.',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      onConfirm: () {
        Get.back();
        _send(
          () => http.delete(Uri.parse('${ApiConstants.hostels}/${hostel.id}')),
          'Hostel deleted',
        );
      },
    );
  }

  Future<void> _send(
      Future<http.Response> Function() request, String message) async {
    try {
      final response = await request();
      if (response.statusCode == 200) {
        Get.find<OwnerDashboardController>().fetchHostels();
        Get.back();
        Get.snackbar('Done', message);
      } else {
        Get.snackbar('Error', 'Could not save. Try again.');
      }
    } catch (_) {
      Get.snackbar('Error', 'No connection. Check backend is running.');
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    bedsController.dispose();
    descriptionController.dispose();
    gateTimingController.dispose();
    extraCostsController.dispose();
    super.onClose();
  }
}
