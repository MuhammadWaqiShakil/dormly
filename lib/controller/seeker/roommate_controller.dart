import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RoommateController extends GetxController {
  var selectedTag = 'All'.obs;
  var roommates = [].obs;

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
    loadDummyRoommates();
  }

  void loadDummyRoommates() {
    roommates.value = [
      {
        'name': 'Hamza Tariq',
        'university': 'FAST CS · 5th Sem',
        'budget': 'Rs 10k - 14k',
        'area': 'Near FAST / Shah Latif',
        'moveIn': '1 Dec',
        'bio': 'Looking for a clean double room. Usually on campus till 5 PM.',
        'tags': ['Early riser', 'Non-smoker'],
      },
      {
        'name': 'Bilal Ahmed',
        'university': 'FAST SE · 7th Sem',
        'budget': 'Rs 12k - 16k',
        'area': 'Main National Highway',
        'moveIn': '5 Dec',
        'bio': 'Working on FYP so I code late at night with headphones on.',
        'tags': ['Night owl', 'Non-smoker', 'Quiet study'],
      },
      {
        'name': 'Usman Khalid',
        'university': 'NED · 3rd Sem',
        'budget': 'Rs 9k - 12k',
        'area': 'Gulshan-e-Hadeed',
        'moveIn': 'Immediate',
        'bio': 'Easygoing, neat, prefers a hostel with reliable UPS and WiFi.',
        'tags': ['Early riser', 'Quiet study'],
      },
    ];
  }

  List get filteredRoommates {
    if (selectedTag.value == 'All') return roommates;
    return roommates.where((person) {
      final List tags = person['tags'] ?? [];
      return tags.contains(selectedTag.value);
    }).toList();
  }

  void togglePostTag(String tag) {
    if (selectedPostTags.contains(tag)) {
      selectedPostTags.remove(tag);
    } else {
      selectedPostTags.add(tag);
    }
  }

  void addMyProfile() {
    final area = areaController.text.trim().isEmpty
        ? 'Near FAST'
        : areaController.text.trim();
    final budget = budgetController.text.trim().isEmpty
        ? 'Rs 10k - 15k'
        : budgetController.text.trim();
    final bio = bioController.text.trim().isEmpty
        ? 'Looking for a chill, clean roommate for a double room.'
        : bioController.text.trim();

    roommates.insert(0, {
      'name': 'Ali Raza (You)',
      'university': 'FAST University',
      'budget': budget,
      'area': area,
      'moveIn': '1 Dec',
      'bio': bio,
      'tags': List<String>.from(selectedPostTags),
    });

    areaController.clear();
    budgetController.clear();
    bioController.clear();
    Get.back();
    Get.snackbar('Posted', 'Your roommate profile is now live on the board!');
  }

  @override
  void onClose() {
    areaController.dispose();
    budgetController.dispose();
    bioController.dispose();
    super.onClose();
  }
}