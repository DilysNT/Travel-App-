const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const TourInclusion = sequelize.define('TourInclusion', {
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tourdulich',
      key: 'tour_id'
    },
    comment: 'ID của tour'
  },
  inclusion_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'inclusion',
      key: 'inclusion_id'
    },
    comment: 'ID của dịch vụ bao gồm'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  }
}, {
  tableName: 'tour_inclusion',
  timestamps: false
});

module.exports = TourInclusion; 