const { sequelize } = require('../config/db');
const Booking = require('./Booking');
const ThanhToan = require('./ThanhToan');
const User = require('./User');
const Tour = require('./Tour');
const LichSuDatTour = require('./LichSuDatTour');
const Media = require('./Media');

// Associations
Booking.belongsTo(User, { foreignKey: 'nguoi_dung_id', as: 'user' });
Booking.belongsTo(User, { foreignKey: 'nguoi_cap_nhat', as: 'nguoi_cap_nhat_user' });
Booking.belongsTo(Tour, { foreignKey: 'tour_id', as: 'tour' });
Booking.hasMany(ThanhToan, { foreignKey: 'dat_tour_id', as: 'thanh_toan' });
ThanhToan.belongsTo(Booking, { foreignKey: 'dat_tour_id' });
Booking.hasMany(LichSuDatTour, { foreignKey: 'dat_tour_id', as: 'lich_su' });
LichSuDatTour.belongsTo(Booking, { foreignKey: 'dat_tour_id' });

// Add Tour-User association for nguoi_cap_nhat
Tour.belongsTo(User, { foreignKey: 'nguoi_cap_nhat', as: 'nguoi_cap_nhat_user' });

// Add Tour-Media association
Tour.hasMany(Media, { foreignKey: 'tour_id', as: 'media' });
Media.belongsTo(Tour, { foreignKey: 'tour_id' });

// Sync (optional, for development)
sequelize.sync({ force: false }).then(() => console.log('Database synced'));

// Export models
module.exports = {
  sequelize,
  Booking,
  ThanhToan,
  User,
  Tour,
  LichSuDatTour,
  Media
};