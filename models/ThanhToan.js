const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const ThanhToan = sequelize.define('ThanhToan', {
  thanh_toan_id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  dat_tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Liên kết với bảng dattour',
  },
  txn_ref: {
    type: DataTypes.STRING(50),
    allowNull: true,
    comment: 'Mã giao dịch VNPay',
  },
  so_tien: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    comment: 'Số tiền thanh toán (VNĐ)',
  },
  ngay_thanh_toan: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Ngày thanh toán',
  },
  phuong_thuc: {
    type: DataTypes.ENUM('MoMo', 'ZaloPay', 'ChuyenKhoan', 'VNPay'),
    allowNull: false,
    comment: 'Phương thức thanh toán',
  },
  trang_thai: {
    type: DataTypes.ENUM('ThanhCong', 'ThatBai', 'ChoXuLy'),
    allowNull: false,
    defaultValue: 'ChoXuLy',
    comment: 'Trạng thái thanh toán',
  },
  thong_bao_loi: {
    type: DataTypes.STRING(255),
    allowNull: true,
    comment: 'Thông tin lỗi nếu thanh toán thất bại',
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo',
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian cập nhật',
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'Người cập nhật (liên kết với nguoi_dung_id)',
  },
}, {
  tableName: 'thanhtoan',
  timestamps: true,
});

module.exports = ThanhToan;