class CreateDatTourRequest {
  final int tourId;
  final int userId;
  final int soLuongNguoi;

  CreateDatTourRequest({
    required this.tourId,
    required this.userId,
    required this.soLuongNguoi,
  });

  Map<String, dynamic> toJson() {
    return {
      'tourId': tourId,
      'userId': userId,
      'soLuongNguoi': soLuongNguoi,
    };
  }
}