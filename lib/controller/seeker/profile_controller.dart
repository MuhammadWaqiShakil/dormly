import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/view/login_screen.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  var name = ''.obs;
  var university = ''.obs;
  var gender = ''.obs;
  var city = ''.obs;
  var phone = ''.obs;
  var budget = ''.obs;
  var preferences = ''.obs;
  var language = 'English'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromCurrentUser();
    ever(AuthController.currentUser, (_) => _loadFromCurrentUser());
  }

  void _loadFromCurrentUser() {
    final user = AuthController.currentUser.value;
    if (user == null) return;
    name.value = user['name'] ?? '';
    university.value = user['workplace'] ?? '';
    gender.value = user['gender'] ?? '';
    city.value = user['city'] ?? '';
    phone.value = user['phone'] ?? '';
    budget.value = _orNotSet(user['budget']);
    preferences.value = _orNotSet(user['preferences']);
  }

  String _orNotSet(dynamic value) =>
      (value ?? '').toString().isEmpty ? 'Not set' : value.toString();

  void logout() {
    AuthController.currentUser.value = null;
    Get.offAll(() => const LoginScreen());
  }
}
