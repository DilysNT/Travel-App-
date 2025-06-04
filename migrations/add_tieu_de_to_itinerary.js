const { sequelize } = require('../config/db');

async function up() {
  try {
    await sequelize.query(`
      ALTER TABLE itinerary
      ADD COLUMN tieu_de VARCHAR(200) NOT NULL COMMENT 'Tiêu đề lịch trình' AFTER ngay;
    `);
    console.log('Added tieu_de column to itinerary table');
  } catch (error) {
    console.error('Error adding tieu_de column:', error);
    throw error;
  }
}

async function down() {
  try {
    await sequelize.query(`
      ALTER TABLE itinerary
      DROP COLUMN tieu_de;
    `);
    console.log('Removed tieu_de column from itinerary table');
  } catch (error) {
    console.error('Error removing tieu_de column:', error);
    throw error;
  }
}

module.exports = { up, down }; 