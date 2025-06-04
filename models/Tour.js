const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Tour = sequelize.define('Tour', {
  tour_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID của tour'
  },
  ma_tour: {
    type: DataTypes.STRING(4),
    allowNull: false,
    unique: true,
    comment: 'Mã tour, định dạng TXXX (ví dụ: T001)'
  },
  ten_tour: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Tên tour'
  },
  diem_khoi_hanh: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Điểm khởi hành'
  },
  diem_den: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Điểm đến'
  },
  gia: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    comment: 'Giá tour (VNĐ)'
  },
  so_luong_toi_thieu: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng tối thiểu'
  },
  so_luong_toi_da: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng tối đa'
  },
  mo_ta: {
    type: DataTypes.TEXT,
    allowNull: false,
    comment: 'Mô tả chi tiết tour'
  },
  nhom_tour: {
    type: DataTypes.ENUM('GiaDinh', 'PhieuLuu', 'NghiDuong', 'GiaoDuc', 'TheoMua'),
    allowNull: false,
    comment: 'Nhóm tour'
  },
  trang_thai: {
    type: DataTypes.ENUM('Mo', 'Day', 'Huy', 'ChoDuyet', 'HoanThanh'),
    defaultValue: 'ChoDuyet',
    comment: 'Trạng thái tour'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian cập nhật'
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'Người cập nhật (liên kết với nguoi_dung_id)'
  },
  ngay_ket_thuc: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Ngày kết thúc tour'
  },
  ngay_khoi_hanh_id: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'ID ngày khởi hành chính'
  }
}, {
  tableName: 'tourdulich',
  timestamps: false
});

module.exports = Tour;