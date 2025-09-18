const admin = require('firebase-admin');
const { User } = require('../models');
const path = require('path');
const { Op } = require('sequelize');

// Khởi tạo Firebase Admin SDK nếu chưa có
if (!admin.apps.length) {
  const serviceAccount = require(path.join(__dirname, '../serviceAccount.json'));
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });
}

// Validate FCM token format
const validateToken = (token) => token && typeof token === 'string' && token.length > 0;

// Gửi thông báo FCM đến một người dùng
const sendFCMNotification = async (userId, title, body, data = {}, options = {}) => {
  console.log(userId, title, body) 
  try {
    const user = await User.findByPk(userId);
    if (!user || !validateToken(user.fcm_token)) {
      console.log('User không có FCM token hợp lệ');
      return false;
    }
    const message = {
      notification: { title, body },
      data: { ...data },
      token: user.fcm_token,
      ...options
    };
    await admin.messaging().send(message);
    console.log('Gửi thông báo FCM thành công');
    return true;
  } catch (error) {
    console.error('Lỗi khi gửi thông báo FCM:', error);
    return false;
  }
};

// Gửi thông báo FCM đến nhiều người dùng
const sendFCMNotificationToMultipleUsers = async (userIds, title, body, data = {}, options = {}) => {
  try {
    // Lấy danh sách users với FCM token
    const users = await User.findAll({
      where: {
        nguoi_dung_id: userIds,
        fcm_token: {
          [Op.ne]: null
        }
      },
      attributes: ['fcm_token']
    });

    // Lọc và validate tokens
    const tokens = users.map(user => user.fcm_token).filter(validateToken);

    if (tokens.length === 0) {
      console.log('Không có FCM token hợp lệ nào');
      return false;
    }

    // Thay thế phần gửi nhiều token bằng vòng lặp gửi từng token một
    for (const token of tokens) {
      try {
        await admin.messaging().send({
          token,
          notification: {
            title,
            body,
          },
          data,
        });
        console.log('Gửi FCM thành công tới token:', token);
      } catch (err) {
        console.error('Lỗi gửi FCM tới token:', token, err);
      }
    }
  } catch (error) {
    console.error('Lỗi khi gửi thông báo FCM đến nhiều người dùng:', error);
    return false;
  }
};

// Gửi FCM tới một token cụ thể (FE truyền lên)
const sendFCMNotificationWithToken = async (token, title, body, data = {}, options = {}) => {
  try {
    await admin.messaging().send({
      token,
      notification: {
        title,
        body,
      },
      data,
      ...options
    });
    console.log('Gửi FCM thành công tới token:', token);
    return true;
  } catch (err) {
    console.error('Lỗi gửi FCM tới token:', token, err);
    return false;
  }
};

module.exports = {
  sendFCMNotification,
  sendFCMNotificationToMultipleUsers,
  sendFCMNotificationWithToken
}; 