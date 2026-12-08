import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/controller/auto_refresh.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class NotificationController extends GetxController with AutoRefresh {
  var notifications = [].obs;

  String? get _userId => AuthController.currentUser.value?['id'];

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  @override
  Future<void> refreshData() => fetchNotifications();

  Future<void> fetchNotifications() async {
    if (_userId == null) return;
    try {
      final response = await http
          .get(Uri.parse('${ApiConstants.baseUrl}/notifications/$_userId'));
      if (response.statusCode == 200) {
        notifications.value = jsonDecode(response.body);
      }
    } catch (_) {}
  }

  void markAsRead(int index) => _markRead([notifications[index]['id']]);

  void markAllAsRead() =>
      _markRead(notifications.map((item) => item['id']).toList());

  Future<void> _markRead(List ids) async {
    if (_userId == null) return;
    try {
      await http.post(
        Uri.parse('${ApiConstants.baseUrl}/notifications/$_userId/read'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ids': ids}),
      );
      await fetchNotifications();
    } catch (_) {}
  }
}
