import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:dormly/view/seeker/chat_detail_view.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class HostelDetailController extends GetxController {
  var isFavorite = false.obs;
  var isLoading = false.obs;
  var hostel = Rxn<HostelModel>();

  Future<void> loadHostel(String hostelId) async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.hostels}/$hostelId'));
      if (response.statusCode == 200) {
        hostel.value = HostelModel.fromJson(jsonDecode(response.body));
        await _checkFavorite(hostelId);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _checkFavorite(String hostelId) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.favorites}/$userId'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        isFavorite.value = data.any((h) => h['id'] == hostelId);
      }
    } catch (_) {}
  }

  Future<void> openChat(HostelModel hostel) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.chats),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'seekerId': userId, 'hostelId': hostel.id}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final chat = jsonDecode(response.body);
        Get.to(() => ChatDetailView(
              chatId: chat['id'],
              ownerName: chat['ownerName'] ?? 'Owner',
              hostelName: hostel.name,
            ));
        return;
      }
    } catch (_) {}
    Get.snackbar('Chat unavailable', 'Could not start a chat. Is the backend running?');
  }

  Future<void> toggleFavorite() async {
    final userId = AuthController.currentUser.value?['id'];
    final hostelId = hostel.value?.id;
    if (userId == null || hostelId == null) return;
    try {
      await http.post(
        Uri.parse('${ApiConstants.favorites}/toggle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId, 'hostelId': hostelId}),
      );
      isFavorite.value = !isFavorite.value;
    } catch (_) {}
  }
}
