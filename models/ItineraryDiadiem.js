const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const ItineraryDiadiem = sequelize.define('ItineraryDiadiem', {
  itinerary_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    references: {
      model: 'itinerary',
      key: 'itinerary_id'
    },
    comment: 'ID lịch trình'
  },
  dia_diem_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    references: {
      model: 'diadiem',
      key: 'dia_diem_id'
    },
    comment: 'ID địa điểm'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  }
}, {
  tableName: 'itinerary_diadiems',
  timestamps: false
});

module.exports = ItineraryDiadiem;
