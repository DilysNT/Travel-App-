const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Media = sequelize.define('Media', {
  media_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  loai_media: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  url_media: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'mediatour',
  timestamps: false,
});

// Log để debug
console.log('Media model initialized:', Media);

module.exports = Media;