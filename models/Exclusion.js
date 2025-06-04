const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Exclusions = sequelize.define('Exclusions', {
  exclusion_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Tour liên kết với loại trừ',
  },
  mo_ta: {
    type: DataTypes.TEXT,
    allowNull: false,
    comment: 'Mô tả các khoản không bao gồm trong tour',
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo',
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian cập nhật',
  },
}, {
  tableName: 'exclusions',
  timestamps: false,
});

module.exports = Exclusions;