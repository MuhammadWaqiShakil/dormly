import 'package:dormly/view/seeker/chat_detail_view.dart';
import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class RoommateController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchRoommates(silent: true);

  var selectedTag = 'All'.obs;
  var roommates = [].obs;
  var isLoading = false.obs;

  final TextEditingController areaController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  var selectedPostTags = <String>['Non-smoker'].obs;

  final List<String> filterTags = [
    'All',
    'Early riser',
    'Night owl',
    'Non-smoker',
    'Quiet study',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchRoommates();
    ever(selectedTag, (_) => fetchRoommates());
  }

  Future<void> fetchRoommates({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    try {
      final tag = selectedTag.value == 'All' ? null : selectedTag.value;
      final uri = Uri.parse(ApiConstants.roommates).replace(
        queryParameters: tag != null ? {'tag': tag} : null,
      );
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        roommates.value = jsonDecode(response.body);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  List get filteredRoommates => roommates.toList();

  void togglePostTag(String tag) {
    if (selectedPostTags.contains(tag)) {
      selectedPostTags.remove(tag);
    } else {
      selectedPostTags.add(tag);
    }
  }

  Future<void> openChat(dynamic person) async {
    final userId = AuthController.currentUser.value?['id'];
    if (person['userId'] == userId) {
      Get.snackbar('Your post', 'This is your own roommate profile.');
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.chats}/direct'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId, 'otherUserId': person['userId']}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final chat = jsonDecode(response.body);
        Get.to(() => ChatDetailView(
              chatId: chat['id'],
              ownerName: person['name'],
              hostelName: 'Roommate match',
            ));
        return;
      }
    } catch (_) {}
    Get.snackbar('Chat unavailable', 'Could not start this chat.');
  }

  Future<void> addMyProfile() async {
    final user = AuthController.currentUser.value;
    final area = areaController.text.trim().isEmpty ? 'Near FAST' : areaController.text.trim();
    final budget = budgetController.text.trim().isEmpty ? 'Rs 10k - 15k' : budgetController.text.trim();
    final bio = bioController.text.trim().isEmpty
        ? 'Looking for a chill, clean roommate.'
        : bioController.text.trim();

    try {
      await http.post(
        Uri.parse(ApiConstants.roommates),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': user?['name'] ?? 'You',
          'university': user?['workplace'] ?? '',
          'budget': budget,
          'area': area,
          'moveIn': '1 Jan',
          'bio': bio,
          'tags': List<String>.from(selectedPostTags),
          'userId': user?['id'] ?? '',
        }),
      );
      areaController.clear();
      budgetController.clear();
      bioController.clear();
      Get.back();
      Get.snackbar('Posted', 'Your roommate profile is now live!');
      fetchRoommates();
    } catch (_) {
      Get.snackbar('Error', 'Could not post profile. Try again.');
    }
  }

  @override
  void onClose() {
    areaController.dispose();
    budgetController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
