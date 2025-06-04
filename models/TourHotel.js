const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const TourHotel = sequelize.define('TourHotel', {
  tour_hotel_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID của bảng tour_hotel'
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tourdulich',
      key: 'tour_id'
    },
    comment: 'ID của tour'
  },
  hotel_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'hotel_list',
      key: 'hotel_id'
    },
    comment: 'ID của khách sạn'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  }
}, {
  tableName: 'tour_hotel',
  timestamps: false
});

module.exports = TourHotel; 