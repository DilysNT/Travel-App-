const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const DatTour = sequelize.define('dattour', {
  dat_tour_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
    comment: 'ID đơn đặt tour'
  },
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'ID người đặt tour'
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'ID tour được đặt'
  },
  ngay_dat: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: DataTypes.NOW,
    comment: 'Ngày đặt tour'
  },
  ngay_khoi_hanh: {
    type: DataTypes.DATE,
    allowNull: false,
    comment: 'Ngày khởi hành'
  },
  so_luong_nguoi_lon: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng người lớn'
  },
  so_luong_tre_em: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng trẻ em'
  },
  tong_tien: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    comment: 'Tổng tiền'
  },
  trang_thai_don: {
    type: DataTypes.ENUM('ChoXuLy', 'DaXacNhan', 'DaHuy', 'DaHoanThanh', 'DangChuanBiTour'),
    allowNull: false,
    defaultValue: 'ChoXuLy',
    comment: 'Trạng thái đơn'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo'
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Thời gian cập nhật'
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'ID người cập nhật'
  },
  so_tien_thanh_toan: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: true,
    comment: 'Số tiền thanh toán'
  },
  ngay_thanh_toan: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Ngày thanh toán'
  },
  phuong_thuc: {
    type: DataTypes.ENUM('MoMo', 'ZaloPay', 'ChuyenKhoan'),
    allowNull: true,
    comment: 'Phương thức thanh toán'
  },
  trang_thai_thanh_toan: {
    type: DataTypes.ENUM('ThanhCong', 'ThatBai', 'ChoXuLy', 'HoanTien'),
    allowNull: true,
    defaultValue: 'ChoXuLy',
    comment: 'Trạng thái thanh toán'
  },
  thong_bao_loi: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Thông báo lỗi'
  },
  ly_do_tu_choi: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Lý do từ chối'
  }
}, {
  tableName: 'dattour',
  timestamps: false
});

module.exports = DatTour; 