import 'package:dormly/controller/seeker/request_controller.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class SendRequestController extends GetxController {
  var selectedRoomIndex = 0.obs;
  var moveInDate = ''.obs;

  DateTime get _tomorrow => DateTime.now().add(const Duration(days: 1));

  @override
  void onInit() {
    super.onInit();
    moveInDate.value = _format(_tomorrow);
  }

  String _format(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
  var isLoading = false.obs;

  final TextEditingController messageController = TextEditingController(
    text: 'Hello, I would like to visit this week.',
  );

  final List<String> quickMessages = [
    'Is it available?',
    'Can I visit?',
  ];

  List<dynamic> roomOptions = [];

  void initRooms(HostelModel hostel) {
    final rooms = hostel.rooms.isNotEmpty
        ? hostel.rooms
        : [
            {'type': 'Double', 'rent': hostel.price, 'deposit': hostel.price}
          ];

    roomOptions = rooms.map((room) {
      return {
        'type': room['type'],
        'title': '${room['type']} room',
        'deposit': 'Deposit Rs ${room['deposit'] ?? room['rent']}',
        'bedsLeft': '${hostel.bedsLeft} beds left',
        'price': room['rent'],
      };
    }).toList();
  }

  Map<String, dynamic> get selectedRoom =>
      roomOptions.isNotEmpty ? roomOptions[selectedRoomIndex.value] : {};

  void selectRoom(int index) {
    selectedRoomIndex.value = index;
  }

  void setQuickMessage(String text) {
    messageController.text = text;
  }

  Future<void> pickMoveInDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tomorrow,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      moveInDate.value = _format(picked);
    }
  }

  Future<void> submitRequest(HostelModel hostel) async {
    final user = AuthController.currentUser.value;
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.requests),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hostelId': hostel.id,
          'hostelName': hostel.name,
          'ownerId': hostel.ownerId,
          'seekerId': user?['id'] ?? '',
          'seekerName': user?['name'] ?? 'Seeker',
          'seekerSubtitle': '${user?['workplace'] ?? ''} · Verified phone',
          'roomType': selectedRoom['type'] ?? 'Double',
          'moveInDate': moveInDate.value,
          'budget': 'Rs ${selectedRoom['price'] ?? hostel.price}',
          'message': messageController.text.trim(),
          'status': 'Pending',
        }),
      );
      if (response.statusCode == 201) {
        if (Get.isRegistered<RequestController>()) {
          Get.find<RequestController>().fetchRequests(silent: true);
        }
        Get.back();
        Get.snackbar('Request sent', 'Your request for ${hostel.name} was sent!');
      } else {
        Get.snackbar('Error', 'Could not send request. Try again.');
      }
    } catch (_) {
      Get.snackbar('Error', 'No connection. Check backend is running.');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}
