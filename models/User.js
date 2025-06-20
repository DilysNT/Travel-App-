const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const User = sequelize.define('User', {
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  ten_dang_nhap: {
    type: DataTypes.STRING(50),
    allowNull: false,
    unique: true,
    comment: 'Tên đăng nhập, duy nhất',
  },
  ho_ten: {
    type: DataTypes.STRING(100),
    allowNull: false,
    comment: 'Họ và tên',
  },
  email: {
    type: DataTypes.STRING(100),
    allowNull: false,
    unique: true,
    comment: 'Email, duy nhất',
  },
  so_dien_thoai: {
    type: DataTypes.STRING(15),
    allowNull: false,
    unique: true,
    comment: 'Số điện thoại, duy nhất',
  },
  mat_khau: {
    type: DataTypes.STRING(255),
    allowNull: false,
    comment: 'Mật khẩu (đã mã hóa)',
  },
  vai_tro: {
    type: DataTypes.ENUM('QuanTri', 'KhachHang', 'NhanVien'),
    allowNull: false,
    defaultValue: 'KhachHang',
    comment: 'Vai trò: Quản trị, Khách hàng, Nhân viên',
  },
  trang_thai: {
    type: DataTypes.ENUM('BinhThuong', 'BiKhoa'),
    allowNull: false,
    defaultValue: 'BinhThuong',
    comment: 'Trạng thái: Bình thường, Bị khóa',
  },
  fcm_token: {
    type: DataTypes.STRING(255),
    allowNull: true,
    comment: 'Firebase Cloud Messaging token',
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo',
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Thời gian cập nhật',
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'Người cập nhật (liên kết với nguoi_dung_id)',
  },
}, {
  tableName: 'nguoidung',
  timestamps: false,
});

module.exports = User;