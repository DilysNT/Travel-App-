const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const DanhGiaHuongDanVien = sequelize.define('DanhGiaHuongDanVien', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  dat_tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'dattour',
      key: 'dat_tour_id',
    },
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tourdulich',
      key: 'tour_id',
    },
  },
  huong_dan_vien_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'nguoidung',
      key: 'nguoi_dung_id',
    },
  },
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'nguoidung',
      key: 'nguoi_dung_id',
    },
  },
  diem_ky_nang: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: { min: 1, max: 5 },
    comment: '1-5 sao cho kỹ năng thuyết trình',
  },
  nhan_xet_ky_nang: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  diem_thai_do: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: { min: 1, max: 5 },
    comment: '1-5 sao cho thái độ',
  },
  nhan_xet_thai_do: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  diem_to_chuc: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: { min: 1, max: 5 },
    comment: '1-5 sao cho tổ chức',
  },
  nhan_xet_to_chuc: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  thoi_gian: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'danh_gia_huong_dan_vien',
  timestamps: false,
});

// Associations sẽ được định nghĩa trong index.js hoặc associations.js nếu cần

module.exports = DanhGiaHuongDanVien; 