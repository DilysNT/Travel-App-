const { Booking, User, Tour } = require('../models');

// Định nghĩa các mối quan hệ
Booking.belongsTo(User, { foreignKey: 'nguoi_dung_id', as: 'nguoi_dung' });
Booking.belongsTo(Tour, { foreignKey: 'tour_id', as: 'tour' });
Booking.belongsTo(User, { foreignKey: 'nguoi_cap_nhat', as: 'nguoi_cap_nhat' });

module.exports = {
  User,
  Tour,
  Booking,
};