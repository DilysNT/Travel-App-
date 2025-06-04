const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');
const Itinerary = require('./Itinerary');

const Diadiem = sequelize.define('Diadiem', {
  dia_diem_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  ma_dia_diem: {
    type: DataTypes.STRING(10),
    allowNull: false,
    unique: true,
    comment: 'Mã địa điểm, định dạng DDXXX (ví dụ: DD001)',
  },
  ten_dia_diem: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Tên địa điểm',
  },
  mo_ta: {
    type: DataTypes.STRING(255),
    allowNull: false,
    comment: 'Mô tả địa điểm',
  },
  vi_tri: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Vị trí địa lý (ví dụ: tọa độ hoặc mô tả vị trí)',
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo',
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    onUpdate: DataTypes.NOW,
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