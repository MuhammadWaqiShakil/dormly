import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class OwnerDashboardController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => Future.wait(
      [fetchHostels(), fetchRequests(), fetchChats(), AuthController.refreshUser()]);

  var hostels = <HostelModel>[].obs;
  var requests = <dynamic>[].obs;
  var chats = <dynamic>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    isLoading.value = true;
    await Future.wait([fetchHostels(), fetchRequests(), fetchChats()]);
    isLoading.value = false;
  }

  Future<void> fetchHostels() async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final uri = Uri.parse(ApiConstants.hostels).replace(queryParameters: {'ownerId': userId});
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        hostels.value = data.map((h) => HostelModel.fromJson(h)).toList();
      }
    } catch (_) {}
  }

  Future<void> fetchRequests() async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final uri = Uri.parse(ApiConstants.requests).replace(queryParameters: {'ownerId': userId});
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        requests.value = jsonDecode(response.body);
      }
    } catch (_) {}
  }

  Future<void> fetchChats() async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.chats}/$userId'));
      if (response.statusCode == 200) {
        chats.value = jsonDecode(response.body);
      }
    } catch (_) {}
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConstants.requests}/$requestId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode != 200) {
        Get.snackbar('Not updated', jsonDecode(response.body)['message'] ?? '');
      }
      await fetchRequests();
    } catch (_) {
      Get.snackbar('Error', 'No connection. Check backend is running.');
    }
  }

  // Requests waiting for the owner to do something
  List<dynamic> get actionRequests => requests
      .where((r) => ['Pending', 'Visit requested'].contains(r['status']))
      .toList();
  List<dynamic> get upcomingVisits =>
      requests.where((r) => r['status'] == 'Visit scheduled').toList();

  int get pendingRequestCount => actionRequests.length;
  int get totalBedsLeft => hostels.fold(0, (sum, h) => sum + h.bedsLeft);
}
