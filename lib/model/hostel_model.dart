class HostelModel {
  final String name;
  final String area;
  final String genderType; // 'Boys', 'Girls', 'Co-ed'
  final double rating;
  final String distanceText;
  final int price;
  final bool isVerified;
  final bool hasMeals;
  final bool isFeatured;
  final double latitude;
  final double longitude;

  HostelModel({
    required this.name,
    required this.area,
    required this.genderType,
    required this.rating,
    required this.distanceText,
    required this.price,
    required this.isVerified,
    required this.hasMeals,
    this.isFeatured = false,
    this.latitude = 24.8569,
    this.longitude = 67.2647,
  });
}