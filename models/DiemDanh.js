const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const DiemDanh = sequelize.define('DiemDanh', {
  diem_danh_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  dat_tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'dattour',
      key: 'dat_tour_id'
    }
  },
  nguoi_dung_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'nguoidung',
      key: 'nguoi_dung_id'
    }
  },
  huong_dan_vien_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'nguoidung',
      key: 'nguoi_dung_id'
    }
  },
  ngay_diem_danh: {
    type: DataTypes.DATEONLY,
    allowNull: false
  },
  trang_thai: {
    type: DataTypes.ENUM('CoMat', 'VangMat', 'CoPhep', 'DaDiemDanh', 'ChuaDiemDanh'),
    defaultValue: 'ChuaDiemDanh'
  },
  ghi_chu: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  thong_bao_id: {
    type: DataTypes.INTEGER,
    allowNull: true,
    references: {
      model: 'thong_bao',
      key: 'thong_bao_id'
    }
  }
}, {
  tableName: 'diem_danh',
  timestamps: true,
  createdAt: 'thoi_gian_tao',
  updatedAt: 'thoi_gian_cap_nhat'
});

module.exports = DiemDanh; 