const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const HotelList = sequelize.define('HotelList', {
  hotel_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID khách sạn',
  },
  ten_khach_san: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Tên khách sạn',
  },
  dia_chi: {
    type: DataTypes.STRING(200),
    allowNull: false,
    comment: 'Địa chỉ khách sạn',
  },
  vi_tri: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Vị trí địa lý của khách sạn',
  },
  mo_ta: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Mô tả khách sạn',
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
  tableName: 'hotel_list',
  timestamps: false,
});

module.exports = HotelList;