const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Exclusions = sequelize.define('Exclusions', {
  exclusion_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tourdulich',
      key: 'tour_id'
    }
  },
  noi_dung: {
    type: DataTypes.TEXT,
    allowNull: false,
    comment: 'Nội dung điều kiện loại trừ'
  },
  mo_ta: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Mô tả chi tiết điều kiện loại trừ'
  }
  
}, {
  tableName: 'exclusions',
  timestamps: false
});

module.exports = Exclusions; 