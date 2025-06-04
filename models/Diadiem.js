const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');
const Itinerary = require('./Itinerary');

const Diadiem = sequelize.define('Diadiem', {
  dia_diem_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  ten_dia_diem: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Tên địa điểm',
  },
  dia_chi: {
    type: DataTypes.STRING(200),
    allowNull: false,
    comment: 'Địa chỉ địa điểm',
  },
  mo_ta: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Mô tả địa điểm',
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
  tableName: 'diadiem',
  timestamps: false,
});

// Define associations
Diadiem.belongsToMany(Itinerary, {
  through: 'itinerary_diadiems',
  foreignKey: 'dia_diem_id',
  otherKey: 'itinerary_id'
});

module.exports = Diadiem;