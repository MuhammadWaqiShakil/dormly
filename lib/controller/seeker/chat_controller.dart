import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ChatController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchChats(silent: true);

  var conversations = <dynamic>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchChats();
  }

  Future<void> fetchChats({bool silent = false}) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    if (!silent) isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.chats}/$userId'));
      if (response.statusCode == 200) {
        conversations.value = jsonDecode(response.body);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }
}
