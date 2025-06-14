const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Booking = sequelize.define('Booking', {
  dat_tour_id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Khách hàng đặt tour',
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Tour được đặt',
  },
  ngay_dat: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Ngày đặt tour',
  },
  ngay_khoi_hanh: {
    type: DataTypes.DATE,
    allowNull: false,
    comment: 'Ngày khởi hành',
  },
  so_luong_nguoi_lon: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng người lớn',
  },
  so_luong_tre_em: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Số lượng trẻ em',
  },
  tong_tien: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    comment: 'Tổng tiền (VNĐ)',
  },
  trang_thai_don: {
    type: DataTypes.ENUM('ChoXuLy', 'DaXacNhan', 'DaHuy', 'DaHoanThanh'),
    allowNull: false,
    defaultValue: 'ChoXuLy',
    comment: 'Trạng thái đơn hàng',
  },
  trang_thai_thanh_toan: {
    type: DataTypes.ENUM('DaThanhToan', 'ChuaThanhToan', 'DaHoanTien'),
    allowNull: false,
    defaultValue: 'ChuaThanhToan',
    comment: 'Trạng thái thanh toán',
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
  tableName: 'dattour',
  timestamps: false,
});

// Define associations
Booking.associate = (models) => {
  // Association với User (người đặt tour)
  Booking.belongsTo(models.User, { 
    foreignKey: 'nguoi_dung_id', 
    as: 'nguoi_dat_tour' 
  });

  // Association với User (người cập nhật)
  Booking.belongsTo(models.User, { 
    foreignKey: 'nguoi_cap_nhat', 
    as: 'nguoi_cap_nhat_user' 
  });

  // Association với Tour
  Booking.belongsTo(models.Tour, { 
    foreignKey: 'tour_id', 
    as: 'tour' 
  });

  // Association với ThanhToan
  Booking.hasMany(models.ThanhToan, { 
    foreignKey: 'dat_tour_id', 
    as: 'thanh_toan' 
  });

  // Association với DiemDanh
  Booking.hasMany(models.DiemDanh, {
    foreignKey: 'dat_tour_id',
    as: 'diem_danh'
  });
};

module.exports = Booking;