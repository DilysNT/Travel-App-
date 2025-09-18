class DepartureDate {
  final int? ngayKhoiHanhId;
  final int? tourId;
  final DateTime ngayKhoiHanh;
  final DateTime? thoiGianTao;
  final String? ghiChu;
  final int? soLuongConTrong;

  DepartureDate({
    this.ngayKhoiHanhId,
    this.tourId,
    required this.ngayKhoiHanh,
    this.thoiGianTao,
    this.ghiChu,
    this.soLuongConTrong,
  });

  factory DepartureDate.fromJson(Map<String, dynamic> json) {
    return DepartureDate(
      ngayKhoiHanhId: json['ngay_khoi_hanh_id'] as int?,
      tourId: json['tour_id'] as int?,
      ngayKhoiHanh: json['ngay_khoi_hanh'] != null
          ? DateTime.parse(json['ngay_khoi_hanh'] as String)
          : DateTime.now(),
      thoiGianTao: json['thoi_gian_tao'] != null
          ? DateTime.parse(json['thoi_gian_tao'] as String)
          : null,
      ghiChu: json['ghi_chu'] as String?,
      soLuongConTrong: json['so_luong_con_trong'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ngay_khoi_hanh_id': ngayKhoiHanhId,
      'tour_id': tourId,
      'ngay_khoi_hanh': ngayKhoiHanh.toIso8601String(),
      'thoi_gian_tao': thoiGianTao?.toIso8601String(),
      'ghi_chu': ghiChu,
      'so_luong_con_trong': soLuongConTrong,
    };
  }
}

class Tour {
  final int tourId;
  final String maTour;
  final String tenTour;
  final String diemKhoiHanh;
  final String diemDen;
  final double gia;
  final List<DepartureDate>? ngayKhoiHanh;
  final DateTime? ngayKetThuc;
  final int? soLuongToiThieu;
  final int? soLuongToiDa;
  final String moTa;
  final String nhomTour;
  final String trangThai;
  final DateTime thoiGianTao;
  final DateTime thoiGianCapNhat;
  final String? nguoiCapNhat;
  final String? nguoiCapNhatTen;
  final int? soLuongConTrong;
  final String? image;
  final List<String>? viTri;

  Tour({
    required this.tourId,
    required this.maTour,
    required this.tenTour,
    required this.diemKhoiHanh,
    required this.diemDen,
    required this.gia,
    this.ngayKhoiHanh,
    this.ngayKetThuc,
    this.soLuongToiThieu,
    this.soLuongToiDa,
    required this.moTa,
    required this.nhomTour,
    required this.trangThai,
    required this.thoiGianTao,
    required this.thoiGianCapNhat,
    this.nguoiCapNhat,
    this.nguoiCapNhatTen,
    this.soLuongConTrong,
    this.image,
    this.viTri,
  });

  factory Tour.fromJson(Map<String, dynamic> json) {
    try {
      List<DepartureDate>? ngayKhoiHanh;
      if (json['ngay_khoi_hanh'] != null) {
        // Xử lý khi ngay_khoi_hanh là một Map
        if (json['ngay_khoi_hanh'] is Map) {
          ngayKhoiHanh = [DepartureDate.fromJson(json['ngay_khoi_hanh'] as Map<String, dynamic>)];
        } else if (json['ngay_khoi_hanh'] is List && (json['ngay_khoi_hanh'] as List).isNotEmpty) {
          ngayKhoiHanh = (json['ngay_khoi_hanh'] as List)
              .map((e) => DepartureDate.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      DateTime? ngayKetThuc;
      if (json['ngay_ket_thuc'] != null) {
        try {
          ngayKetThuc = DateTime.parse(json['ngay_ket_thuc'] as String);
        } catch (e) {
          print('Error parsing ngay_ket_thuc: $e');
        }
      }

      List<String>? viTri;
      if (json['vi_tri'] is String && json['vi_tri'].isNotEmpty) {
        viTri = (json['vi_tri'] as String).split(',').map((e) => e.trim()).toList();
      }

      return Tour(
        tourId: json['tour_id'] as int? ?? 0,
        maTour: json['ma_tour'] as String? ?? '',
        tenTour: json['ten_tour'] as String? ?? '',
        diemKhoiHanh: json['diem_khoi_hanh'] as String? ?? '',
        diemDen: json['diem_den'] as String? ?? '',
        gia: double.tryParse(json['gia']?.toString() ?? '0') ?? 0.0,
        ngayKhoiHanh: ngayKhoiHanh,
        ngayKetThuc: ngayKetThuc,
        soLuongToiThieu: json['so_luong_toi_thieu'] as int?,
        soLuongToiDa: json['so_luong_toi_da'] as int?,
        moTa: json['mo_ta'] as String? ?? '',
        nhomTour: json['nhom_tour'] as String? ?? '',
        trangThai: json['trang_thai'] as String? ?? 'ChoDuyet',
        thoiGianTao: DateTime.parse(json['thoi_gian_tao'] as String? ?? DateTime.now().toIso8601String()),
        thoiGianCapNhat: DateTime.parse(json['thoi_gian_cap_nhat'] as String? ?? DateTime.now().toIso8601String()),
        nguoiCapNhat: json['nguoi_cap_nhat']?.toString(),
        nguoiCapNhatTen: json['nguoi_cap_nhat_ten'] as String?,
        soLuongConTrong: json['so_luong_con_trong'] as int?,
        image: json['image'] as String?,
        viTri: viTri,
      );
    } catch (e, stackTrace) {
      print('Error parsing tour JSON: $json');
      print('Exception: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'tour_id': tourId,
      'ma_tour': maTour,
      'ten_tour': tenTour,
      'diem_khoi_hanh': diemKhoiHanh,
      'diem_den': diemDen,
      'image': image,
      'gia': gia,
      'ngay_khoi_hanh': ngayKhoiHanh?.map((e) => e.toJson()).toList(),
      'ngay_ket_thuc': ngayKetThuc?.toIso8601String(),
      'so_luong_toi_thieu': soLuongToiThieu,
      'so_luong_toi_da': soLuongToiDa,
      'so_luong_con_trong': soLuongConTrong,
      'mo_ta': moTa,
      'nhom_tour': nhomTour,
      'trang_thai': trangThai,
      'thoi_gian_tao': thoiGianTao.toIso8601String(),
      'thoi_gian_cap_nhat': thoiGianCapNhat.toIso8601String(),
      'nguoi_cap_nhat': nguoiCapNhat,
      'nguoi_cap_nhat_ten': nguoiCapNhatTen,
      'vi_tri': viTri?.join(',') ?? null,
    };
  }

  Tour copyWith({
    String? image,
    List<DepartureDate>? ngayKhoiHanh,
    DateTime? ngayKetThuc,
    List<String>? viTri,
  }) {
    return Tour(
      tourId: this.tourId,
      maTour: this.maTour,
      tenTour: this.tenTour,
      diemKhoiHanh: this.diemKhoiHanh,
      diemDen: this.diemDen,
      gia: this.gia,
      ngayKhoiHanh: ngayKhoiHanh ?? this.ngayKhoiHanh,
      ngayKetThuc: ngayKetThuc ?? this.ngayKetThuc,
      soLuongToiThieu: this.soLuongToiThieu,
      soLuongToiDa: this.soLuongToiDa,
      moTa: this.moTa,
      nhomTour: this.nhomTour,
      trangThai: this.trangThai,
      thoiGianTao: this.thoiGianTao,
      thoiGianCapNhat: this.thoiGianCapNhat,
      nguoiCapNhat: this.nguoiCapNhat,
      nguoiCapNhatTen: this.nguoiCapNhatTen,
      soLuongConTrong: this.soLuongConTrong,
      image: image ?? this.image,
      viTri: viTri ?? this.viTri,
    );
  }
}