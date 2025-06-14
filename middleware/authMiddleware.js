const jwt = require('jsonwebtoken');
const User = require('../models/User');

// Middleware xác thực token
const authenticateToken = async (req, res, next) => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) {
      return res.status(401).json({ message: 'Không tìm thấy token xác thực' });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findByPk(decoded.nguoi_dung_id);

    if (!user) {
      return res.status(401).json({ message: 'Người dùng không tồn tại' });
    }

    if (user.trang_thai === 'BiKhoa') {
      return res.status(403).json({ message: 'Tài khoản của bạn đã bị khóa' });
    }

    req.user = user;
    next();
  } catch (error) {
    return res.status(401).json({ message: 'Token không hợp lệ' });
  }
};

// Middleware kiểm tra quyền Quản trị viên
const isAdmin = (req, res, next) => {
  if (req.user.vai_tro !== 'QuanTriVien') {
    return res.status(403).json({ message: 'Bạn không có quyền truy cập' });
  }
  next();
};

// Middleware kiểm tra quyền Hướng dẫn viên
const isGuide = (req, res, next) => {
  if (req.user.vai_tro !== 'HuongDanVien') {
    return res.status(403).json({ message: 'Bạn không có quyền truy cập' });
  }
  next();
};

// Middleware kiểm tra quyền Khách hàng
const isCustomer = (req, res, next) => {
  if (req.user.vai_tro !== 'KhachHang') {
    return res.status(403).json({ message: 'Bạn không có quyền truy cập' });
  }
  next();
};

// Middleware kiểm tra quyền Quản trị viên hoặc Hướng dẫn viên
const isAdminOrGuide = (req, res, next) => {
  if (req.user.vai_tro !== 'QuanTriVien' && req.user.vai_tro !== 'HuongDanVien') {
    return res.status(403).json({ message: 'Bạn không có quyền truy cập' });
  }
  next();
};

module.exports = {
  authenticateToken,
  isAdmin,
  isGuide,
  isCustomer,
  isAdminOrGuide
}; 