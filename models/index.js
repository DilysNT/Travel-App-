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
  TourHotel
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

Booking.belongsTo(User, { foreignKey: 'nguoi_dung_id', as: 'user' });
Booking.belongsTo(User, { foreignKey: 'nguoi_cap_nhat', as: 'nguoi_cap_nhat_user' });
Booking.belongsTo(Tour, { foreignKey: 'tour_id', as: 'tour' });
Booking.hasMany(ThanhToan, { foreignKey: 'dat_tour_id', as: 'thanh_toan' });
ThanhToan.belongsTo(Booking, { foreignKey: 'dat_tour_id' });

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

// Sync database
sequelize.sync({ force: false }).then(() => console.log('Database synced'));

module.exports = {
  sequelize,
  ...models
};