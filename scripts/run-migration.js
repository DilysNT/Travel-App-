const { up: upHotelList } = require('../migrations/update_hotel_list_after_drop_hinh_anh');
const { up: upFcmToken } = require('../migrations/add_fcm_token_to_users');

async function runMigration() {
  try {
    await upHotelList();
    await upFcmToken();
    console.log('Migration completed successfully');
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

runMigration();