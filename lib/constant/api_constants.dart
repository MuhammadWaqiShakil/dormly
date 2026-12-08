class ApiConstants {
  // Use http://localhost:5000/api for Web / Windows / iOS Simulator
  // Use http://10.0.2.2:5000/api for Android Emulator
  static const String baseUrl = 'https://ridden-calibrate-synthesis.ngrok-free.dev';

  static const String login = '$baseUrl/auth/login';
  static const String signup = '$baseUrl/auth/signup';
  static const String hostels = '$baseUrl/hostels';
  static const String requests = '$baseUrl/requests';
  static const String favorites = '$baseUrl/favorites';
  static const String reviews = '$baseUrl/reviews';
  static const String roommates = '$baseUrl/roommates';
  static const String chats = '$baseUrl/chats';
}
