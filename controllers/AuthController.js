const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const User = require('../models/User');

const login = async (req, res) => {
  try {
    const { ten_dang_nhap, mat_khau } = req.body;

    // Kiểm tra tên đăng nhập
    const user = await User.findOne({ where: { ten_dang_nhap } });
    if (!user) {
      return res.status(401).json({ message: 'Tên đăng nhập không tồn tại' });
    }

    // Kiểm tra trạng thái tài khoản
    if (user.trang_thai === 'BiKhoa') {
      return res.status(403).json({ message: 'Tài khoản của bạn đã bị khóa' });
    }

    // Kiểm tra mật khẩu
    const isValidPassword = await bcrypt.compare(mat_khau, user.mat_khau);
    if (!isValidPassword) {
      return res.status(401).json({ message: 'Mật khẩu không chính xác' });
    }

    // Tạo token
    const token = jwt.sign(
      { 
        nguoi_dung_id: user.nguoi_dung_id,
        vai_tro: user.vai_tro 
      },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    // Trả về thông tin người dùng và token
    res.json({
      message: 'Đăng nhập thành công',
      user: {
        nguoi_dung_id: user.nguoi_dung_id,
        ten_dang_nhap: user.ten_dang_nhap,
        ho_ten: user.ho_ten,
        email: user.email,
        so_dien_thoai: user.so_dien_thoai,
        vai_tro: user.vai_tro
      },
      token
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ message: 'Lỗi đăng nhập' });
  }
};

module.exports = {
  login
}; 