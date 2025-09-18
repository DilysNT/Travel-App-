const { sequelize } = require('./config/db');
const User = require('./models/User');

async function checkUsers() {
  try {
    await sequelize.authenticate();
    console.log('Database connected successfully');

    const users = await User.findAll({
      attributes: ['nguoi_dung_id', 'ten_dang_nhap', 'ho_ten', 'vai_tro'],
      limit: 10
    });

    console.log('\n=== USERS IN DATABASE ===');
    users.forEach(user => {
      console.log(`ID: ${user.nguoi_dung_id}, Username: ${user.ten_dang_nhap}, Name: ${user.ho_ten}, Role: ${user.vai_tro}`);
    });

    console.log(`\nTotal users found: ${users.length}`);
    process.exit(0);
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }
}

checkUsers();
