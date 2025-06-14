const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const PhanCongTour = sequelize.define('PhanCongTour', {
  phan_cong_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tourdulich',
      key: 'tour_id'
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
  ngay_khoi_hanh_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'ngay_khoi_hanh',
      key: 'ngay_khoi_hanh_id'
    }
  },
  trang_thai: {
    type: DataTypes.ENUM('ChuaNhan', 'DaNhan', 'HoanThanh'),
    defaultValue: 'ChuaNhan'
  },
  ghi_chu: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'phan_cong_tour',
  timestamps: false
});

// Define associations
PhanCongTour.associate = (models) => {
  PhanCongTour.belongsTo(models.Tour, {
    foreignKey: 'tour_id',
    as: 'phan_cong_tour'
  });

  PhanCongTour.belongsTo(models.User, {
    foreignKey: 'huong_dan_vien_id',
    as: 'huong_dan_vien'
  });
};

module.exports = PhanCongTour;