const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const ItineraryDiadiem = sequelize.define('ItineraryDiadiem', {
  itinerary_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'itinerary',
      key: 'itinerary_id'
    },
    comment: 'ID của lịch trình'
  },
  dia_diem_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'diadiem',
      key: 'dia_diem_id'
    },
    comment: 'ID của địa điểm'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  }
}, {
  tableName: 'itinerary_diadiems',
  timestamps: false,
  indexes: [
    {
      unique: true,
      fields: ['itinerary_id', 'dia_diem_id'],
      name: 'itinerary_diadiems_dia_diem_id_itinerary_id_unique'
    }
  ]
});

module.exports = ItineraryDiadiem;
