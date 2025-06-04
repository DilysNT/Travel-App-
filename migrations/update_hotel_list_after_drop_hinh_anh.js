const { sequelize } = require('../config/db');

async function up() {
  try {
    // Cập nhật dữ liệu cho các bản ghi hiện có
    await sequelize.query(`
      UPDATE hotel_list 
      SET mo_ta = CONCAT(mo_ta, ' (Không có hình ảnh)')
      WHERE mo_ta IS NOT NULL;
    `);
    console.log('Updated hotel_list data after dropping hinh_anh column');
  } catch (error) {
    console.error('Error updating hotel_list data:', error);
    throw error;
  }
}

async function down() {
  try {
    // Khôi phục lại dữ liệu nếu cần
    await sequelize.query(`
      UPDATE hotel_list 
      SET mo_ta = REPLACE(mo_ta, ' (Không có hình ảnh)', '')
      WHERE mo_ta LIKE '%(Không có hình ảnh)%';
    `);
    console.log('Restored hotel_list data');
  } catch (error) {
    console.error('Error restoring hotel_list data:', error);
    throw error;
  }
}

module.exports = { up, down }; 