const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Itinerary = sequelize.define('Itinerary', {
  itinerary_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Tour liên kết với lịch trình',
  },
  ngay: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Ngày thứ mấy trong tour (1, 2, 3,...)',
  },
  tieu_de: {
    type: DataTypes.STRING(200),
    allowNull: false,
    comment: 'Tiêu đề lịch trình',
  },
  gio: {
    type: DataTypes.TIME,
    allowNull: true,
    comment: 'Giờ thực hiện hoạt động trong ngày',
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
  tableName: 'itinerary',
  timestamps: false,
});

module.exports = Itinerary;