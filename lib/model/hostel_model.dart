class HostelModel {
  final String id;
  final String name;
  final String area;
  final String city;
  final String genderType; // 'Boys', 'Girls', 'Co-ed'
  final double rating;
  final String distanceText;
  final int price;
  final bool isVerified;
  final bool hasMeals;
  final bool isFeatured;
  final int bedsLeft;
  final String status;
  final String ownerId;
  final List<String> facilities;
  final List<String> safety;
  final String gateTiming;
  final String extraCosts;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final List<Map<String, dynamic>> rooms;

  HostelModel({
    required this.id,
    required this.name,
    required this.area,
    this.city = '',
    required this.genderType,
    required this.rating,
    required this.distanceText,
    required this.price,
    required this.isVerified,
    required this.hasMeals,
    this.isFeatured = false,
    this.bedsLeft = 0,
    this.status = '',
    this.ownerId = '',
    this.facilities = const [],
    this.safety = const [],
    this.gateTiming = '11:00 PM',
    this.extraCosts = '',
    this.description = '',
    this.address = '',
    this.latitude = 24.8607,
    this.longitude = 67.0011,
    this.rooms = const [],
  });

  factory HostelModel.fromJson(Map<String, dynamic> h) {
    return HostelModel(
      id: h['id'] ?? '',
      name: h['name'] ?? '',
      area: h['area'] ?? '',
      city: h['city'] ?? '',
      genderType: h['genderType'] ?? 'Boys',
      rating: (h['rating'] ?? 0).toDouble(),
      distanceText: h['distanceText'] ?? '10 min',
      price: (h['price'] ?? 0).toInt(),
      isVerified: h['isVerified'] ?? false,
      hasMeals: h['hasMeals'] ?? false,
      isFeatured: h['isFeatured'] ?? false,
      bedsLeft: (h['bedsLeft'] ?? 0).toInt(),
      status: h['status'] ?? '',
      ownerId: h['ownerId'] ?? '',
      facilities: List<String>.from(h['facilities'] ?? []),
      safety: List<String>.from(h['safety'] ?? []),
      gateTiming: h['gateTiming'] ?? '11:00 PM',
      extraCosts: h['extraCosts'] ?? '',
      description: h['description'] ?? '',
      address: h['address'] ?? '',
      latitude: (h['latitude'] ?? 24.8607).toDouble(),
      longitude: (h['longitude'] ?? 67.0011).toDouble(),
      rooms: List<Map<String, dynamic>>.from(h['rooms'] ?? []),
    );
  }
}
