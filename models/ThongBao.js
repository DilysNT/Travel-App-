const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const ThongBao = sequelize.define('ThongBao', {
  thong_bao_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'nguoidung',
      key: 'nguoi_dung_id'
    }
  },
  tieu_de: {
    type: DataTypes.STRING(255),
    allowNull: false
  },
  noi_dung: {
    type: DataTypes.TEXT,
    allowNull: false
  },
  loai_thong_bao: {
    type: DataTypes.ENUM('DiemDanh', 'DatTour', 'ThanhToan', 'Khac'),
    defaultValue: 'Khac'
  },
  trang_thai: {
    type: DataTypes.ENUM('ChuaDoc', 'DaDoc'),
    defaultValue: 'ChuaDoc'
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'thong_bao',
  timestamps: false
});

module.exports = ThongBao; 