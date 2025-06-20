// const admin = require('../config/firebase');
// const { User } = require('../models');

// // Validate FCM token format
// const validateToken = (token) => {
//   return token && typeof token === 'string' && token.length > 0;
// };

// // Gửi thông báo FCM đến một người dùng
// const sendFCMNotification = async (userId, title, body, data = {}, options = {}) => {
//   try {
//     // Lấy FCM token của user
//     const user = await User.findByPk(userId);
//     if (!user) {
//       console.log('Không tìm thấy user');
//       return false;
//     }

//     if (!user.fcm_token) {
//       console.log('User không có FCM token');
//       return false;
//     }

//     // Validate token
//     if (!validateToken(user.fcm_token)) {
//       console.log('FCM token không hợp lệ');
//       return false;
//     }

//     // Tạo message
//     const message = {
//       notification: {
//         title: title,
//         body: body
//       },
//       data: data,
//       token: user.fcm_token,
//       ...options
//     };

//     // Gửi thông báo với retry logic
//     let retries = 3;
//     while (retries > 0) {
//       try {
//         const response = await admin.messaging().send(message);
//         console.log('Gửi thông báo FCM thành công:', response);
//         return true;
//       } catch (error) {
//         retries--;
//         if (retries === 0) {
//           throw error;
//         }
//         console.log(`Lỗi khi gửi thông báo FCM, thử lại lần ${retries}...`);
//         await new Promise(resolve => setTimeout(resolve, 1000));
//       }
//     }
//   } catch (error) {
//     console.error('Lỗi khi gửi thông báo FCM:', error);
//     return false;
//   }
// };

// // Gửi thông báo FCM đến nhiều người dùng
// const sendFCMNotificationToMultipleUsers = async (userIds, title, body, data = {}, options = {}) => {
//   try {
//     // Lấy danh sách users với FCM token
//     const users = await User.findAll({
//       where: {
//         nguoi_dung_id: userIds,
//         fcm_token: {
//           [Op.ne]: null
//         }
//       },
//       attributes: ['fcm_token']
//     });

//     // Lọc và validate tokens
//     const tokens = users.map(user => user.fcm_token).filter(validateToken);

//     if (tokens.length === 0) {
//       console.log('Không có FCM token hợp lệ nào');
//       return false;
//     }

//     // Tạo message cho multiple tokens
//     const message = {
//       notification: {
//         title: title,
//         body: body
//       },
//       data: data,
//       tokens: tokens,
//       ...options
//     };

//     // Gửi thông báo với retry logic
//     let retries = 3;
//     while (retries > 0) {
//       try {
//         const response = await admin.messaging().sendMulticast(message);
//         console.log('Gửi thông báo FCM đến nhiều người dùng thành công:', response);
//         return true;
//       } catch (error) {
//         retries--;
//         if (retries === 0) {
//           throw error;
//         }
//         console.log(`Lỗi khi gửi thông báo FCM đến nhiều người dùng, thử lại lần ${retries}...`);
//         await new Promise(resolve => setTimeout(resolve, 1000));
//       }
//     }
//   } catch (error) {
//     console.error('Lỗi khi gửi thông báo FCM đến nhiều người dùng:', error);
//     return false;
//   }
// };

// // Mock functions để tránh lỗi
// const sendFCMNotification = async (userId, title, body, data = {}, options = {}) => {
//   console.log('FCM disabled - Mock notification:', { userId, title, body, data });
//   return true;
// };

// const sendFCMNotificationToMultipleUsers = async (userIds, title, body, data = {}, options = {}) => {
//   console.log('FCM disabled - Mock multi-user notification:', { userIds, title, body, data });
//   return true;
// };

// module.exports = {
//   sendFCMNotification,
//   sendFCMNotificationToMultipleUsers
// };

// Mock functions để tránh lỗi
const sendFCMNotification = async (userId, title, body, data = {}, options = {}) => {
  console.log('FCM disabled - Mock notification:', { userId, title, body, data });
  return true;
};

const sendFCMNotificationToMultipleUsers = async (userIds, title, body, data = {}, options = {}) => {
  console.log('FCM disabled - Mock multi-user notification:', { userIds, title, body, data });
  return true;
};

module.exports = {
  sendFCMNotification,
  sendFCMNotificationToMultipleUsers
}; 