const { sequelize } = require('../config/db');

async function up() {
  try {
    await sequelize.query(`
      ALTER TABLE hotel_list
      ADD COLUMN itinerary_id INT NOT NULL COMMENT 'Lịch trình liên kết với khách sạn' AFTER hotel_id,
      ADD CONSTRAINT fk_hotel_itinerary
      FOREIGN KEY (itinerary_id) REFERENCES itinerary(itinerary_id);
    `);
    console.log('Added itinerary_id column to hotel_list table');
  } catch (error) {
    console.error('Error adding itinerary_id column:', error);
    throw error;
  }
}

async function down() {
  try {
    await sequelize.query(`
      ALTER TABLE hotel_list
      DROP FOREIGN KEY fk_hotel_itinerary,
      DROP COLUMN itinerary_id;
    `);
    console.log('Removed itinerary_id column from hotel_list table');
  } catch (error) {
    console.error('Error removing itinerary_id column:', error);
    throw error;
  }
}

module.exports = { up, down }; 