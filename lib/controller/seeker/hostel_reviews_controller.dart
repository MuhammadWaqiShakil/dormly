import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class HostelReviewsController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchReviews(silent: true);

  var selectedFilter = 'All'.obs;
  var reviews = [].obs;
  var isLoading = false.obs;

  double overallRating = 0.0;
  int totalReviews = 0;

  final List<String> filterOptions = ['All', 'Verified stay', 'With owner reply'];

  String? _hostelId;

  void init(String hostelId) {
    _hostelId = hostelId;
    fetchReviews();
  }

  Future<void> fetchReviews({bool silent = false}) async {
    if (_hostelId == null) return;
    if (!silent) isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.reviews}/$_hostelId'));
      if (response.statusCode == 200) {
        reviews.value = jsonDecode(response.body);
        totalReviews = reviews.length;
        if (reviews.isNotEmpty) {
          overallRating = reviews.map((r) => (r['rating'] ?? 0).toDouble()).reduce((a, b) => a + b) / reviews.length;
        }
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  List get filteredReviews {
    if (selectedFilter.value == 'Verified stay') {
      return reviews.where((r) => r['isVerified'] == true).toList();
    }
    if (selectedFilter.value == 'With owner reply') {
      return reviews.where((r) => (r['ownerReply'] ?? '').toString().isNotEmpty).toList();
    }
    return reviews.toList();
  }

  Future<void> replyToReview(String reviewId, String reply) async {
    try {
      await http.patch(
        Uri.parse('${ApiConstants.reviews}/$reviewId/reply'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ownerReply': reply}),
      );
      await fetchReviews(silent: true);
    } catch (_) {
      Get.snackbar('Error', 'Could not post reply.');
    }
  }

  Future<void> addNewReview(double rating, String comment) async {
    if (_hostelId == null) return;
    final user = AuthController.currentUser.value;
    try {
      await http.post(
        Uri.parse(ApiConstants.reviews),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hostelId': _hostelId,
          'name': user?['name'] ?? 'Anonymous',
          'tag': user?['workplace'] ?? '',
          'rating': rating,
          'comment': comment,
          'isVerified': true,
        }),
      );
      await fetchReviews();
    } catch (_) {
      reviews.insert(0, {
        'name': user?['name'] ?? 'You',
        'tag': '',
        'rating': rating,
        'date': 'Just now',
        'isVerified': true,
        'comment': comment,
        'ownerReply': '',
      });
    }
  }
}
