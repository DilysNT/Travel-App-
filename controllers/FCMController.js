const { User } = require('../models');
const { sendFCMNotification } = require('../utils/fcm');

// // Cập nhật FCM token
const updateFCMToken = async (req, res) => {
  try {
    const { fcm_token } = req.body;
    const userId = req.user.nguoi_dung_id;

    if (!fcm_token) {
      return res.status(400).json({ message: 'FCM token là bắt buộc' });
    }

    // Cập nhật FCM token cho user
    await User.update(
      { fcm_token },
      { where: { nguoi_dung_id: userId } }
    );

    console.log(`Updated FCM token for userId=${userId}: ${fcm_token}`);
    res.json({
      message: 'Cập nhật FCM token thành công'
    });
  } catch (error) {
    console.error('Lỗi khi cập nhật FCM token:', error);
    res.status(500).json({ message: 'Lỗi server khi cập nhật FCM token' });
  }
};

// // Test gửi FCM notification
const testFCMNotification = async (req, res) => {
  console.log(req.body);
  try {
    const userId = req.user.nguoi_dung_id;
    const user = await User.findByPk(userId);

    if (!user || !user.fcm_token) {
      return res.status(400).json({
        message: 'Không tìm thấy FCM token của người dùng',
        success: false
      });
    }

    console.log(`Test FCM for userId=${userId}, token=${user.fcm_token}`);
    res.json({
      message: 'Gửi thông báo test thành công',
      success: true,
      fcm_token: user.fcm_token
    });
  } catch (error) {
    console.error('Lỗi khi gửi thông báo test:', error);
    res.status(500).json({
      message: 'Lỗi server khi gửi thông báo test',
      success: false
    });
  }
};

const getFcmTokens = async (req, res) => {
  try {
    const { userId } = req.params;
    const user = await User.findByPk(userId);
    if (!user || !user.fcm_token) {
      return res.json({ tokens: [] });
    }
    res.json({ tokens: [user.fcm_token] });
  } catch (error) {
    console.error('Lỗi khi lấy FCM tokens:', error);
    res.status(500).json({ message: 'Lỗi server khi lấy FCM tokens' });
  }
};

module.exports = {
  updateFCMToken,
  testFCMNotification,
  getFcmTokens
};