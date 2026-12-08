import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportListingController extends GetxController {
  var selectedReason = 'Asked for advance payment before visit'.obs;
  var evidenceFiles = <String>[].obs;

  final TextEditingController detailsController = TextEditingController();

  final List<String> reportReasons = [
    'Asked for advance payment before visit',
    'Fake or misleading photos',
    'Wrong rent or security deposit',
    'Hostel is closed or unavailable',
    'Safety or hygiene concern',
    'Other',
  ];

  void selectReason(String reason) {
    selectedReason.value = reason;
  }

  void addDummyEvidence() {
    final nextNum = evidenceFiles.length + 1;
    evidenceFiles.add('screenshot_$nextNum.png');
  }

  void removeEvidence(int index) {
    evidenceFiles.removeAt(index);
  }

  Future<void> submitReport(String hostelName) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/reports'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hostelName': hostelName,
          'userId': AuthController.currentUser.value?['id'],
          'reason': selectedReason.value,
          'details': detailsController.text.trim(),
        }),
      );
      if (response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          'Report submitted',
          'Thanks for helping keep Dormly safe. We will review $hostelName.',
        );
        return;
      }
    } catch (_) {}
    Get.snackbar('Error', 'Could not send the report.');
  }

  @override
  void onClose() {
    detailsController.dispose();
    super.onClose();
  }
}