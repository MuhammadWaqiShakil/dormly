import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SendRequestController extends GetxController {
  var selectedRoomIndex = 0.obs;
  var moveInDate = '1 Dec 2026'.obs;

  final TextEditingController messageController = TextEditingController(
    text: 'Hello, I would like to visit this week.',
  );

  // Dummy room options
final List<dynamic> roomOptions = [
    {
      'type': 'Double',
      'title': 'Double room',
      'deposit': 'Deposit Rs 12,000',
      'bedsLeft': '3 beds left',
      'price': 12000,
    },
    {
      'type': 'Single',
      'title': 'Single room',
      'deposit': 'Deposit Rs 18,000',
      'bedsLeft': '1 bed left',
      'price': 18000,
    },
  ];

  // Quick message suggestions
  final List<String> quickMessages = [
    'Is it available?',
    'Can I visit?',
  ];

  Map<String, dynamic> get selectedRoom => roomOptions[selectedRoomIndex.value];

  void selectRoom(int index) {
    selectedRoomIndex.value = index;
  }

  void setQuickMessage(String text) {
    messageController.text = text;
  }

  Future<void> pickMoveInDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 12, 1),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027, 12, 31),
    );
    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      moveInDate.value = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
    }
  }

  void submitRequest(String hostelName) {
    Get.back();
    Get.snackbar(
      'Request sent',
      'Your request for $hostelName (${selectedRoom['title']}) was sent!',
    );
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}