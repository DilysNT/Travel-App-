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

// Define Tour associations
Tour.hasMany(NgayKhoiHanh, {
  foreignKey: 'tour_id',
  as: 'ngay_khoi_hanh'
});

NgayKhoiHanh.belongsTo(Tour, {
  foreignKey: 'tour_id'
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
  TourInclusion
}; 