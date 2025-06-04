const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Inclusion = sequelize.define('Inclusion', {
  inclusion_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID của dịch vụ bao gồm'
  },
  inclusion_description: {
    type: DataTypes.TEXT,
    allowNull: false,
    comment: 'Mô tả dịch vụ bao gồm'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  }
}, {
  tableName: 'inclusion',
  timestamps: false
});

module.exports = Inclusion; 