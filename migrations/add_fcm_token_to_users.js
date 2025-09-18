const { sequelize } = require('../config/db');
const { QueryInterface, DataTypes } = require('sequelize');

module.exports = {
  async up() {
    const queryInterface = sequelize.getQueryInterface();
    
    // Kiểm tra xem cột fcm_token đã tồn tại chưa
    const tableDescription = await queryInterface.describeTable('nguoidung');
    
    if (!tableDescription.fcm_token) {
      await queryInterface.addColumn('nguoidung', 'fcm_token', {
        type: DataTypes.STRING(255),
        allowNull: true,
        comment: 'Firebase Cloud Messaging token',
      });
      console.log('✅ Added fcm_token column to nguoidung table');
    } else {
      console.log('ℹ️ fcm_token column already exists in nguoidung table');
    }
  },

  async down() {
    const queryInterface = sequelize.getQueryInterface();
    await queryInterface.removeColumn('nguoidung', 'fcm_token');
    console.log('🗑️ Removed fcm_token column from nguoidung table');
  }
};
