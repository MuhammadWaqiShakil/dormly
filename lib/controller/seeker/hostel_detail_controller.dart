import 'package:get/get.dart';

class HostelDetailController extends GetxController {
  // Reactive favorite heart toggle
  var isFavorite = false.obs;

  // Dummy data for Safety, Rooms, and Facilities
  final String safetyScore = '8/10';
  final int reviewsCount = 38;

  final List<String> safetyTags = [
    'CCTV',
    'Guard',
    'Fire safety',
    'Gate 11 PM',
  ];

  final List<dynamic> roomTypes = [
    {
      'type': 'Double',
      'price': 'Rs 12,000',
      'bedsLeft': '3 beds left',
    },
    {
      'type': 'Single',
      'price': 'Rs 18,000',
      'bedsLeft': '1 bed left',
    },
  ];

  final List<String> facilities = [
    'WiFi',
    'Meals',
    'UPS',
    'Laundry',
    'Hot water',
  ];

  void toggleFavorite() {
    isFavorite.value = !isFavorite.value;
  }
}