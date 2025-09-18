class Booking {
  final int nguoiDungId;
  final int tourId;
  final String ngayKhoiHanh;
  final int soLuongNguoiLon;
  final int soLuongTreEm;
  final String phuongThuc;
  final double tongTien;
  final String trangThaiThanhToan;

  Booking({
    required this.nguoiDungId,
    required this.tourId,
    required this.ngayKhoiHanh,
    required this.soLuongNguoiLon,
    required this.soLuongTreEm,
    required this.phuongThuc,
    required this.tongTien,
    required this.trangThaiThanhToan,
  });

  Map<String, dynamic> toJson() {
    return {
      'nguoi_dung_id': nguoiDungId,
      'tour_id': tourId,
      'ngay_khoi_hanh': ngayKhoiHanh,
      'so_luong_nguoi_lon': soLuongNguoiLon,
      'so_luong_tre_em': soLuongTreEm,
      'phuong_thuc': phuongThuc,
      'tong_tien': tongTien,
      'trang_thai_thanh_toan': trangThaiThanhToan,
    };
  }
}