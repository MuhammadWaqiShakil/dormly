import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class EditProfileController extends GetxController {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final workplaceController = TextEditingController();
  final hostelNameController = TextEditingController();
  final budgetController = TextEditingController();
  final preferencesController = TextEditingController();
  final documentController = TextEditingController();

  bool get isOwner => AuthController.currentUser.value?['role'] == 'owner';

  @override
  void onInit() {
    super.onInit();
    final user = AuthController.currentUser.value ?? {};
    nameController.text = user['name'] ?? '';
    phoneController.text = user['phone'] ?? '';
    cityController.text = user['city'] ?? '';
    workplaceController.text = user['workplace'] ?? '';
    hostelNameController.text = user['hostelName'] ?? '';
    budgetController.text = user['budget'] ?? '';
    preferencesController.text = user['preferences'] ?? '';
    documentController.text = user['verificationDoc'] ?? '';
  }

  void saveProfile() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Name cannot be empty', colorText: Colors.red);
      return;
    }
    _update({
      'name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'city': cityController.text.trim(),
      'workplace': workplaceController.text.trim(),
      'hostelName': hostelNameController.text.trim(),
      'budget': budgetController.text.trim(),
      'preferences': preferencesController.text.trim(),
    }, 'Profile updated!');
  }

  void submitDocument() {
    if (documentController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Enter your document number', colorText: Colors.red);
      return;
    }
    _update({'verificationDoc': documentController.text.trim()},
        'Sent to admin for review');
  }

  Future<void> _update(Map<String, dynamic> changes, String message) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/auth/profile/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(changes),
      );
      if (response.statusCode == 200) {
        AuthController.currentUser.value =
            Map<String, dynamic>.from(jsonDecode(response.body)['user']);
        Get.back();
        Get.snackbar('Saved', message);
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
    phoneController.dispose();
    cityController.dispose();
    workplaceController.dispose();
    hostelNameController.dispose();
    budgetController.dispose();
    preferencesController.dispose();
    documentController.dispose();
    super.onClose();
  }
}
