import 'package:dormly/view/login_screen.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  // Dummy user profile data
  var name = 'Ali Raza'.obs;
  var university = 'FAST University'.obs;
  var gender = 'Male'.obs;
  var budget = 'Rs 10-18k'.obs;
  var preferences = 'WiFi, Meals'.obs;
  var savedSearches = 3.obs;
  var language = 'English'.obs;

  void logout() {
    Get.offAll(() => const LoginScreen());
  }
}