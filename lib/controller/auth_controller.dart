import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/view/admin/admin_dashboard.dart';
import 'package:dormly/view/owner/owner_bottom_nav.dart';
import 'package:dormly/view/seeker/seeker_nav_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class AuthController extends GetxController {
  static RxBool isLoading = false.obs;
  static RxBool obscurePassword = true.obs;
  static Rxn<Map<String, dynamic>> currentUser = Rxn<Map<String, dynamic>>();

  static void changeObscure() {
    obscurePassword.value = !obscurePassword.value;
  }

  static Future<void> resetPassword({
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        }),
      );
      final message = jsonDecode(response.body)['message'] ?? '';
      if (response.statusCode == 200) {
        Get.back();
        Get.snackbar('Done', message);
      } else {
        Get.snackbar('Could not reset', message, colorText: Colors.red);
      }
    } catch (_) {
      Get.snackbar(
        'Connection Error',
        'Could not reach server. Make sure backend is running.',
        colorText: Colors.red,
      );
    }
  }

  static Future<void> refreshUser() async {
    final id = currentUser.value?['id'];
    if (id == null) return;
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/auth/profile/$id'),
      );
      if (response.statusCode == 200 &&
          currentUser.value?['id'] == id &&
          response.body != jsonEncode(currentUser.value)) {
        currentUser.value = Map<String, dynamic>.from(
          jsonDecode(response.body),
        );
      }
    } catch (_) {}
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        currentUser.value = Map<String, dynamic>.from(data['user']);
        final role = currentUser.value?['role'] ?? 'seeker';
        if (role == 'admin') {
          Get.offAll(() => const AdminDashboard());
        } else if (role == 'owner') {
          Get.offAll(() => OwnerBottomNav());
        } else {
          Get.offAll(() => SeekerNavView());
        }
      } else {
        Get.snackbar(
          'Login Failed',
          data['message'] ?? 'Invalid credentials',
          colorText: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Connection Error',
        'Could not reach server. Make sure backend is running.',
        colorText: Colors.red,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  static Future<void> signup({
    required String role,
    required String name,
    required String email,
    required String password,
    String hostelName = '',
    String phone = '',
    String gender = '',
    String workplace = '',
    String city = '',
  }) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.signup),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'role': role,
          'name': name.trim(),
          'hostelName': hostelName.trim(),
          'email': email.trim(),
          'password': password,
          'phone': phone.trim(),
          'gender': gender,
          'workplace': workplace.trim(),
          'city': city.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        currentUser.value = Map<String, dynamic>.from(data['user']);
        if (role == 'owner') {
          Get.offAll(() => OwnerBottomNav());
        } else if (role == 'admin') {
          Get.offAll(() => const AdminDashboard());
        } else {
          Get.offAll(() => SeekerNavView());
        }
      } else {
        Get.snackbar(
          'Signup Failed',
          data['message'] ?? 'Could not create account',
          colorText: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Connection Error',
        'Could not reach server. Make sure backend is running.',
        colorText: Colors.red,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
