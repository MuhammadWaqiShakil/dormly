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

  void submitReport(String hostelName) {
    Get.back();
    Get.snackbar(
      'Report submitted',
      'Thanks for helping keep Dormly safe. We will review $hostelName.',
    );
  }

  @override
  void onClose() {
    detailsController.dispose();
    super.onClose();
  }
}