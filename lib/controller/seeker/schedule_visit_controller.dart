import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ScheduleVisitController extends GetxController {
  var selectedDateIndex = 0.obs;
  var selectedSlotIndex = 2.obs; // Defaults to 4:00 PM
  var customDateLabel = ''.obs;

  final TextEditingController noteController = TextEditingController();

  // The next four days
  final List<String> quickDates = List.generate(
    4,
    (i) => _format(DateTime.now().add(Duration(days: i + 1))),
  );

  static String _format(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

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
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      customDateLabel.value = _format(picked);
    }
  }

  void confirmVisit(String hostelName) {
    final note = noteController.text.trim();
    final slot = '$activeDateText at $activeTimeText';
    Get.back(result: note.isEmpty ? slot : '$slot · $note');
    Get.snackbar(
      'Visit time sent',
      '$hostelName has to confirm $activeDateText at $activeTimeText.',
    );
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}