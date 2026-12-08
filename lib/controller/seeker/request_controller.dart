import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/model/request_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class RequestController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchRequests(silent: true);

  var selectedTab = 'All'.obs;
  var isLoading = false.obs;
  var allRequests = <RequestModel>[].obs;

  final List<String> tabs = ['All', 'Active', 'Past'];

  @override
  void onInit() {
    super.onInit();
    fetchRequests();
  }

  Future<void> fetchRequests({bool silent = false}) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    if (!silent) isLoading.value = true;
    try {
      final uri = Uri.parse(ApiConstants.requests).replace(queryParameters: {'seekerId': userId});
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        allRequests.value = data.map((r) => RequestModel(
          id: r['id'] ?? '',
          visitSlot: r['visitSlot'] ?? '',
          hostelName: r['hostelName'] ?? '',
          roomType: r['roomType'] ?? 'Double',
          moveInDate: r['moveInDate'] ?? '',
          status: r['status'] ?? 'Pending',
          isActive: r['isActive'] ?? true,
        )).toList();
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setVisitSlot(RequestModel request, String slot) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConstants.requests}/${request.id}/status'),
        headers: {'Content-Type': 'application/json'},
        // The owner has to confirm the time before it is scheduled
        body: jsonEncode({'status': 'Visit requested', 'visitSlot': slot}),
      );
      if (response.statusCode != 200) {
        Get.snackbar('Not sent', jsonDecode(response.body)['message'] ?? '');
      }
      await fetchRequests(silent: true);
    } catch (_) {
      Get.snackbar('Error', 'Could not send the visit time.');
    }
  }

  List<RequestModel> get filteredRequests {
    if (selectedTab.value == 'Active') {
      return allRequests.where((r) => r.isActive).toList();
    } else if (selectedTab.value == 'Past') {
      return allRequests.where((r) => !r.isActive).toList();
    }
    return allRequests.toList();
  }

  void changeTab(String tab) {
    selectedTab.value = tab;
  }
}
