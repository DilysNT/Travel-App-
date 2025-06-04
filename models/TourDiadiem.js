const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const TourDiadiem = sequelize.define('TourDiadiem', {
  tour_diadiem_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  dia_diem_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'tour_diadiem',
  timestamps: false,
});

module.exports = TourDiadiem;