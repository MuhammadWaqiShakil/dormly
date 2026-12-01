import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ScheduleVisitController extends GetxController {
  var selectedDateIndex = 0.obs;
  var selectedSlotIndex = 2.obs; // Defaults to 4:00 PM
  var customDateLabel = ''.obs;

  final TextEditingController noteController = TextEditingController();

  final List<String> quickDates = [
    'Tomorrow, 2 Dec',
    'Wed, 3 Dec',
    'Thu, 4 Dec',
    'Sat, 6 Dec',
  ];

  final List<String> timeSlots = [
    '11:00 AM',
    '2:00 PM',
    '4:00 PM',
    '6:00 PM',
  ];

  String get activeDateText => customDateLabel.value.isNotEmpty
      ? customDateLabel.value
      : quickDates[selectedDateIndex.value];

  String get activeTimeText => timeSlots[selectedSlotIndex.value];

  void selectDate(int index) {
    customDateLabel.value = '';
    selectedDateIndex.value = index;
  }

  void selectSlot(int index) {
    selectedSlotIndex.value = index;
  }

  Future<void> pickCustomDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 12, 2),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027, 12, 31),
    );
    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      customDateLabel.value =
          '${picked.day} ${months[picked.month - 1]} ${picked.year}';
    }
  }

  void confirmVisit(String hostelName) {
    Get.back(result: '$activeDateText at $activeTimeText');
    Get.snackbar(
      'Visit scheduled',
      'Visit at $hostelName set for $activeDateText at $activeTimeText.',
    );
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}