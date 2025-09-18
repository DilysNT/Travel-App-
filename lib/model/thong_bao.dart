class ThongBao {
  final int thongBaoId;
  final int nguoiDungId;
  final String tieuDe;
  final String noiDung;
  final String loaiThongBao;
  final String trangThai;
  final DateTime thoiGianTao;
  final int? datTourId;
  final int? diemDanhId;

  ThongBao({
    required this.thongBaoId,
    required this.nguoiDungId,
    required this.tieuDe,
    required this.noiDung,
    required this.loaiThongBao,
    required this.trangThai,
    required this.thoiGianTao,
    this.datTourId,
    this.diemDanhId,
  });

  factory ThongBao.fromJson(Map<String, dynamic> json) {
    return ThongBao(
      thongBaoId: int.parse(json['thong_bao_id'].toString()),
      nguoiDungId: int.parse(json['nguoi_dung_id'].toString()),
      tieuDe: json['tieu_de'] ?? '',
      noiDung: json['noi_dung'] ?? '',
      loaiThongBao: json['loai_thong_bao'] ?? '',
      trangThai: json['trang_thai'] ?? 'ChuaDoc',
      thoiGianTao: DateTime.parse(json['thoi_gian_tao']),
      datTourId: json['dat_tour_id'] != null ? int.parse(json['dat_tour_id'].toString()) : null,
      diemDanhId: json['diem_danh_id'] != null ? int.parse(json['diem_danh_id'].toString()) : null,
    );
  }

  ThongBao copyWith({String? trangThai}) {
    return ThongBao(
      thongBaoId: thongBaoId,
      nguoiDungId: nguoiDungId,
      tieuDe: tieuDe,
      noiDung: noiDung,
      loaiThongBao: loaiThongBao,
      trangThai: trangThai ?? this.trangThai,
      thoiGianTao: thoiGianTao,
      datTourId: datTourId,
      diemDanhId: diemDanhId,
    );
  }
}