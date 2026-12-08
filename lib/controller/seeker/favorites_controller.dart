import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class FavoritesController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchFavorites(silent: true);

  var favoriteHostels = <HostelModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  Future<void> fetchFavorites({bool silent = false}) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    if (!silent) isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.favorites}/$userId'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        favoriteHostels.value = data.map((h) => HostelModel.fromJson(h)).toList();
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(String hostelId) async {
    final userId = AuthController.currentUser.value?['id'];
    if (userId == null) return;
    try {
      await http.post(
        Uri.parse('${ApiConstants.favorites}/toggle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId, 'hostelId': hostelId}),
      );
      await fetchFavorites();
    } catch (_) {}
  }

  bool isFav(String hostelId) => favoriteHostels.any((h) => h.id == hostelId);

  Future<void> removeFavorite(int index) async {
    final hostel = favoriteHostels[index];
    await toggleFavorite(hostel.id);
    Get.snackbar('Removed', '${hostel.name} removed from saved hostels.');
  }
}
