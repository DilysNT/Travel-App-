import 'package:equatable/equatable.dart';

class DatTour extends Equatable {
  final int datTourId;
  final int nguoiDungId;
  final int tourId;
  final DateTime ngayDat;
  final DateTime ngayKhoiHanh;
  final int soLuongNguoiLon;
  final int soLuongTreEm;
  final double tongTien;
  final String trangThaiDon;
  final String trangThaiThanhToan;
  final DateTime thoiGianTao;
  final DateTime? thoiGianCapNhat;
  final String? nguoiCapNhat;

  const DatTour({
    required this.datTourId,
    required this.nguoiDungId,
    required this.tourId,
    required this.ngayDat,
    required this.ngayKhoiHanh,
    required this.soLuongNguoiLon,
    required this.soLuongTreEm,
    required this.tongTien,
    required this.trangThaiDon,
    required this.trangThaiThanhToan,
    required this.thoiGianTao,
    this.thoiGianCapNhat,
    this.nguoiCapNhat,
  });

  factory DatTour.fromJson(Map<String, dynamic> json) {
    return DatTour(
      datTourId: json['dat_tour_id'] as int,
      nguoiDungId: json['nguoi_dung_id'] as int,
      tourId: json['tour_id'] as int,
      ngayDat: DateTime.parse(json['ngay_dat'] as String),
      ngayKhoiHanh: DateTime.parse(json['ngay_khoi_hanh'] as String),
      soLuongNguoiLon: json['so_luong_nguoi_lon'] as int,
      soLuongTreEm: json['so_luong_tre_em'] as int,
      tongTien: double.parse(json['tong_tien'].toString()),
      trangThaiDon: json['trang_thai_don'] as String,
      trangThaiThanhToan: json['trang_thai_thanh_toan'] as String,
      thoiGianTao: DateTime.parse(json['thoi_gian_tao'] as String),
      thoiGianCapNhat: json['thoi_gian_cap_nhat'] != null
          ? DateTime.parse(json['thoi_gian_cap_nhat'] as String)
          : null,
      nguoiCapNhat: json['nguoi_cap_nhat']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dat_tour_id': datTourId,
      'nguoi_dung_id': nguoiDungId,
      'tour_id': tourId,
      'ngay_dat': ngayDat.toIso8601String(),
      'ngay_khoi_hanh': ngayKhoiHanh.toIso8601String(),
      'so_luong_nguoi_lon': soLuongNguoiLon,
      'so_luong_tre_em': soLuongTreEm,
      'tong_tien': tongTien,
      'trang_thai_don': trangThaiDon,
      'trang_thai_thanh_toan': trangThaiThanhToan,
      'thoi_gian_tao': thoiGianTao.toIso8601String(),
      'thoi_gian_cap_nhat': thoiGianCapNhat?.toIso8601String(),
      'nguoi_cap_nhat': nguoiCapNhat,
    };
  }

  static DatTour empty() => DatTour(
    datTourId: 0,
    nguoiDungId: 0,
    tourId: 0,
    ngayDat: DateTime.now(),
    ngayKhoiHanh: DateTime.now(),
    soLuongNguoiLon: 0,
    soLuongTreEm: 0,
    tongTien: 0.0,
    trangThaiDon: '',
    trangThaiThanhToan: '',
    thoiGianTao: DateTime.now(),
    thoiGianCapNhat: null,
    nguoiCapNhat: null,
  );

  @override
  List<Object?> get props => [
    datTourId,
    nguoiDungId,
    tourId,
    ngayDat,
    ngayKhoiHanh,
    soLuongNguoiLon,
    soLuongTreEm,
    tongTien,
    trangThaiDon,
    trangThaiThanhToan,
    thoiGianTao,
    thoiGianCapNhat,
    nguoiCapNhat,
  ];
}