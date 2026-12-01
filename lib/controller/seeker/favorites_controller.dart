import 'package:get/get.dart';

class FavoritesController extends GetxController {
  var favoriteHostels = [].obs;

  @override
  void onInit() {
    super.onInit();
    loadDummyFavorites();
  }

  void loadDummyFavorites() {
    favoriteHostels.value = [
      {
        'name': 'Sunrise Hostel',
        'area': 'Shah Latif Town',
        'distance': '0.8 km from FAST',
        'price': 12000,
        'rating': 4.6,
        'gender': 'Boys',
        'isVerified': true,
      },
      {
        'name': 'Cedar House',
        'area': 'Main National Highway',
        'distance': '1.2 km from FAST',
        'price': 15500,
        'rating': 4.8,
        'gender': 'Boys',
        'isVerified': true,
      },
      {
        'name': 'Al-Noor Residency',
        'area': 'Gulshan-e-Hadeed',
        'distance': '2.1 km from FAST',
        'price': 11000,
        'rating': 4.3,
        'gender': 'Boys',
        'isVerified': false,
      },
    ];
  }

  void removeFavorite(int index) {
    final removedName = favoriteHostels[index]['name'];
    favoriteHostels.removeAt(index);
    Get.snackbar('Removed', '$removedName removed from saved hostels.');
  }
}