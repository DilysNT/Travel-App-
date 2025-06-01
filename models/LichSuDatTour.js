const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const LichSuDatTour = sequelize.define('LichSuDatTour', {
  lich_su_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  dat_tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'Bookings',
      key: 'dat_tour_id'
    }
  },
  trang_thai: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      isIn: [['Chờ xác nhận', 'Đã xác nhận', 'Đã thanh toán', 'Đã hủy', 'Hoàn thành']]
    }
  },
  ghi_chu: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'Users',
      key: 'nguoi_dung_id'
    }
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'LichSuDatTour',
  timestamps: false
});

module.exports = LichSuDatTour; 