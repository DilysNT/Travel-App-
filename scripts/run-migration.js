const { up: upHotelList } = require('../migrations/update_hotel_list_after_drop_hinh_anh');

async function runMigration() {
  try {
    await upHotelList();
    console.log('Migration completed successfully');
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

runMigration();