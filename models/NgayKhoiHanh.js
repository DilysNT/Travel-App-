const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const NgayKhoiHanh = sequelize.define('NgayKhoiHanh', {
  ngay_khoi_hanh_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID của ngày khởi hành'
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Mã tour liên kết'
  },
  ngay_khoi_hanh: {
    type: DataTypes.DATE,
    allowNull: false,
    comment: 'Ngày khởi hành của tour'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  },
  ghi_chu: {
    type: DataTypes.STRING(255),
    allowNull: true,
    comment: 'Ghi chú thêm nếu cần'
  }
}, {
  tableName: 'ngay_khoi_hanh',
  timestamps: false
});

module.exports = NgayKhoiHanh; 