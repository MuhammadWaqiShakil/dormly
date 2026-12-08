import 'package:dormly/controller/seeker/hostel_reviews_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RateStayController extends GetxController {
  var cleanlinessRating = 5.obs;
  var foodRating = 4.obs;
  var safetyRating = 5.obs;
  var valueRating = 4.obs;
  var ownerRating = 5.obs;

  var attachedPhotos = <String>[].obs;
  final TextEditingController reviewController = TextEditingController();

  double get averageRating {
    final sum = cleanlinessRating.value +
        foodRating.value +
        safetyRating.value +
        valueRating.value +
        ownerRating.value;
    return double.parse((sum / 5.0).toStringAsFixed(1));
  }

  void addDummyPhoto() {
    final nextNum = attachedPhotos.length + 1;
    attachedPhotos.add('hostel_photo_$nextNum.jpg');
  }

  void removePhoto(int index) {
    attachedPhotos.removeAt(index);
  }

  void submitReview(String hostelName) {
    final text = reviewController.text.trim();
    if (text.isEmpty) {
      Get.snackbar(
        'Missing review',
        'Please write a short note about your stay before submitting.',
      );
      return;
    }

    if (Get.isRegistered<HostelReviewsController>()) {
      Get.find<HostelReviewsController>().addNewReview(averageRating, text);
    }

    Get.back();
    Get.snackbar(
      'Review published',
      'Thanks for rating $hostelName ($averageRating ★)!',
    );
  }

  @override
  void onClose() {
    reviewController.dispose();
    super.onClose();
  }
}
