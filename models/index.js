const express = require('express');
const { sequelize } = require('../config/db');

// Import models
const Tour = require('./Tour');
const Diadiem = require('./Diadiem');
const Itinerary = require('./Itinerary');
const HotelList = require('./HotelList');
const Inclusion = require('./Inclusion');
const User = require('./User');
const Booking = require('./Booking');
const ThanhToan = require('./ThanhToan');
const Exclusions = require('./Exclusions');
const TourDiadiem = require('./TourDiadiem');
const Media = require('./Media');
const ItineraryDiadiem = require('./ItineraryDiadiem');
const TourHotel = require('./TourHotel');
const DiemDanh = require('./DiemDanh');
const PhanCongTour = require('./PhanCongTour');
const DatTour = require('./DatTour');
const ThongBao = require('./ThongBao');
const NgayKhoiHanh = require('./NgayKhoiHanh');
const DanhGiaHuongDanVien = require('./danh_gia_huong_dan_vien');

// Initialize models
const models = {
  Tour,
  Diadiem,
  Itinerary,
  HotelList,
  Inclusion,
  User,
  Booking,
  ThanhToan,
  Exclusions,
  TourDiadiem,
  Media,
  ItineraryDiadiem,
  TourHotel,
  DiemDanh,
  PhanCongTour,
  DatTour,
  ThongBao,
  NgayKhoiHanh,
  DanhGiaHuongDanVien
};

// Define associations
Object.keys(models).forEach(modelName => {
  if (models[modelName].associate) {
    models[modelName].associate(models);
  }
});

// Define associations
Tour.hasMany(Itinerary, { foreignKey: 'tour_id', as: 'itineraries' });
Itinerary.belongsTo(Tour, { foreignKey: 'tour_id', as: 'tour' });

Tour.hasMany(Media, { foreignKey: 'tour_id', as: 'media' });
Media.belongsTo(Tour, { foreignKey: 'tour_id' });

Tour.hasMany(Exclusions, { foreignKey: 'tour_id', as: 'exclusions' });
Exclusions.belongsTo(Tour, { foreignKey: 'tour_id', as: 'tour' });

Tour.belongsTo(User, { foreignKey: 'nguoi_cap_nhat', as: 'nguoi_cap_nhat_user' });

Tour.belongsToMany(Diadiem, { 
  through: TourDiadiem, 
  foreignKey: 'tour_id', 
  otherKey: 'dia_diem_id', 
  as: 'diadiems' 
});
Diadiem.belongsToMany(Tour, { 
  through: TourDiadiem, 
  foreignKey: 'dia_diem_id', 
  otherKey: 'tour_id', 
  as: 'tours' 
});

Itinerary.belongsToMany(Diadiem, {
  through: ItineraryDiadiem,
  foreignKey: 'itinerary_id',
  otherKey: 'dia_diem_id',
  as: 'itinerary_diadiems'
});
Diadiem.belongsToMany(Itinerary, {
  through: ItineraryDiadiem,
  foreignKey: 'dia_diem_id',
  otherKey: 'itinerary_id',
  as: 'itineraries'
});

Tour.belongsToMany(HotelList, {
  through: 'tour_hotel',
  foreignKey: 'tour_id',
  otherKey: 'hotel_id',
  as: 'hotels'
});
HotelList.belongsToMany(Tour, {
  through: 'tour_hotel',
  foreignKey: 'hotel_id',
  otherKey: 'tour_id',
  as: 'tours'
});

// Add association between Itinerary and HotelList
Itinerary.belongsToMany(HotelList, {
  through: TourHotel,
  foreignKey: 'tour_id',
  otherKey: 'hotel_id',
  as: 'hotels'
});
HotelList.belongsToMany(Itinerary, {
  through: TourHotel,
  foreignKey: 'hotel_id',
  otherKey: 'tour_id',
  as: 'itineraries'
});

Tour.belongsToMany(Inclusion, {
  through: 'tour_inclusion',
  foreignKey: 'tour_id',
  otherKey: 'inclusion_id',
  as: 'inclusions'
});
Inclusion.belongsToMany(Tour, {
  through: 'tour_inclusion',
  foreignKey: 'inclusion_id',
  otherKey: 'tour_id',
  as: 'tours'
});

// DiemDanh associations
DiemDanh.belongsTo(DatTour, {
    foreignKey: 'dat_tour_id',
    as: 'DatTour'
});

DiemDanh.belongsTo(User, {
    foreignKey: 'nguoi_dung_id',
    as: 'NguoiDung'
});

DiemDanh.belongsTo(User, {
    foreignKey: 'huong_dan_vien_id',
    as: 'HuongDanVien'
});

DiemDanh.belongsTo(ThongBao, {
    foreignKey: 'thong_bao_id',
    as: 'ThongBao'
});

// DatTour associations
DatTour.belongsTo(User, {
    foreignKey: 'nguoi_dung_id',
    as: 'NguoiDung'
});

DatTour.belongsTo(Tour, {
    foreignKey: 'tour_id',
    as: 'Tour'
});

// Sync database
sequelize.sync({ force: false }).then(() => console.log('Database synced'));

const app = express();
app.use(express.json());

module.exports = {
  sequelize,
  ...models
};