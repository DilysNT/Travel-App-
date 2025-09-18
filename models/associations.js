const Tour = require('./Tour');
const NgayKhoiHanh = require('./NgayKhoiHanh');
const User = require('./User');
const Media = require('./Media');
const Booking = require('./Booking');
const Itinerary = require('./Itinerary');
const HotelList = require('./HotelList');
const Exclusions = require('./Exclusions');
const Diadiem = require('./Diadiem');
const ItineraryDiadiem = require('./ItineraryDiadiem');
const TourHotel = require('./TourHotel');
const Inclusion = require('./Inclusion');
const TourInclusion = require('./TourInclusion');
const DatTour = require('./DatTour');
const PhanCongTour = require('./PhanCongTour');
const DanhGiaHuongDanVien = require('./danh_gia_huong_dan_vien');

// Define Tour associations
Tour.hasMany(NgayKhoiHanh, {
  foreignKey: 'tour_id',
  as: 'ngay_khoi_hanh'
});

NgayKhoiHanh.belongsTo(Tour, {
  foreignKey: 'tour_id'
});

// Define DatTour associations
DatTour.belongsTo(Tour, {
  foreignKey: 'tour_id',
  as: 'tour'
});

DatTour.belongsTo(User, {
  foreignKey: 'nguoi_dung_id',
  as: 'user'
});

DatTour.belongsTo(User, {
  foreignKey: 'nguoi_cap_nhat',
  as: 'nguoi_cap_nhat_user'
});

// Định nghĩa mối quan hệ giữa PhanCongTour và Tour
PhanCongTour.belongsTo(Tour, {
  foreignKey: 'tour_id',
  as: 'tour'
});

Tour.hasMany(PhanCongTour, {
  foreignKey: 'tour_id',
  as: 'phanCongTours'
});

// Định nghĩa mối quan hệ giữa PhanCongTour và User (Hướng dẫn viên)
PhanCongTour.belongsTo(User, {
  foreignKey: 'huong_dan_vien_id',
  as: 'huongDanVien'
});

User.hasMany(PhanCongTour, {
  foreignKey: 'huong_dan_vien_id',
  as: 'phanCongTours'
});

// Định nghĩa mối quan hệ giữa PhanCongTour và NgayKhoiHanh
PhanCongTour.belongsTo(NgayKhoiHanh, {
  foreignKey: 'ngay_khoi_hanh_id',
  as: 'ngay_khoi_hanh'
});

NgayKhoiHanh.hasMany(PhanCongTour, {
  foreignKey: 'ngay_khoi_hanh_id',
  as: 'phanCongTours'
});

// DanhGiaHuongDanVien associations
DanhGiaHuongDanVien.belongsTo(DatTour, {
  foreignKey: 'dat_tour_id',
  as: 'datTour'
});
DanhGiaHuongDanVien.belongsTo(Tour, {
  foreignKey: 'tour_id',
  as: 'tour'
});
DanhGiaHuongDanVien.belongsTo(User, {
  foreignKey: 'huong_dan_vien_id',
  as: 'huongDanVien'
});
DanhGiaHuongDanVien.belongsTo(User, {
  foreignKey: 'nguoi_dung_id',
  as: 'nguoiDanhGia'
});

// Export all models
module.exports = {
  Tour,
  NgayKhoiHanh,
  User,
  Media,
  Booking,
  Itinerary,
  HotelList,
  Exclusions,
  Diadiem,
  ItineraryDiadiem,
  TourHotel,
  Inclusion,
  TourInclusion,
  DatTour,
  PhanCongTour,
  DanhGiaHuongDanVien
}; 