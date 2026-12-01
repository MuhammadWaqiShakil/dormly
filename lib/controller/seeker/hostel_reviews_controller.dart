import 'package:get/get.dart';

class HostelReviewsController extends GetxController {
  var selectedFilter = 'All'.obs;
  var reviews = [].obs;

  final double overallRating = 4.6;
  final int totalReviews = 38;

  final List<String> filterOptions = [
    'All',
    'Verified stay',
    'With owner reply',
  ];

  final List categoryScores = [
    {'label': 'Cleanliness', 'score': 4.7},
    {'label': 'Food', 'score': 4.4},
    {'label': 'Safety', 'score': 4.8},
    {'label': 'Value', 'score': 4.5},
  ];

  @override
  void onInit() {
    super.onInit();
    loadDummyReviews();
  }

  void loadDummyReviews() {
    reviews.value = [
      {
        'name': 'Zainab Malik',
        'tag': 'FAST CS · Stayed 8 months',
        'rating': 5.0,
        'date': '2 weeks ago',
        'isVerified': true,
        'comment':
            'Very clean rooms and strict gate timings. UPS backup works immediately during power cuts and WiFi speed is great for online classes.',
        'ownerReply':
            'Thank you Zainab! Glad you had a comfortable semester with us.',
      },
      {
        'name': 'Ahmed Raza',
        'tag': 'FAST EE · Stayed 1 year',
        'rating': 4.5,
        'date': '1 month ago',
        'isVerified': true,
        'comment':
            'Walking distance to the main road. Mess food is decent on weekdays and laundry service is always on time.',
        'ownerReply': '',
      },
      {
        'name': 'Daniyal Sheikh',
        'tag': 'NED · Stayed 4 months',
        'rating': 4.0,
        'date': '2 months ago',
        'isVerified': false,
        'comment':
            'Good value for money in a double room. Management responds quickly if anything in the washroom needs fixing.',
        'ownerReply':
            'Appreciate the feedback Daniyal. We recently upgraded the geysers too.',
      },
    ];
  }

  List get filteredReviews {
    if (selectedFilter.value == 'Verified stay') {
      return reviews.where((r) => r['isVerified'] == true).toList();
    }
    if (selectedFilter.value == 'With owner reply') {
      return reviews
          .where((r) => (r['ownerReply'] ?? '').toString().isNotEmpty)
          .toList();
    }
    return reviews;
  }

  void addNewReview(double rating, String comment) {
    reviews.insert(0, {
      'name': 'Ali Raza (You)',
      'tag': 'FAST University · Verified resident',
      'rating': rating,
      'date': 'Just now',
      'isVerified': true,
      'comment': comment,
      'ownerReply': '',
    });
  }
}