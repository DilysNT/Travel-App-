const { sequelize } = require('../config/db');

async function up() {
  try {
    await sequelize.query(`
      ALTER TABLE exclusions
      ADD COLUMN noi_dung TEXT NOT NULL COMMENT 'Nội dung điều kiện loại trừ' AFTER tour_id;
    `);
    console.log('Added noi_dung column to exclusions table');
  } catch (error) {
    console.error('Error adding noi_dung column:', error);
    throw error;
  }
}

async function down() {
  try {
    await sequelize.query(`
      ALTER TABLE exclusions
      DROP COLUMN noi_dung;
    `);
    console.log('Removed noi_dung column from exclusions table');
  } catch (error) {
    console.error('Error removing noi_dung column:', error);
    throw error;
  }
}

module.exports = { up, down }; 