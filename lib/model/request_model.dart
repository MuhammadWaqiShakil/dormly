class RequestModel {
  final String id;
  final String hostelName;
  final String roomType;
  final String moveInDate;
  final String status;
  final bool isActive;
  final String visitSlot;

  RequestModel({
    this.id = '',
    required this.hostelName,
    required this.roomType,
    required this.moveInDate,
    required this.status,
    required this.isActive,
    this.visitSlot = '',
  });
}
