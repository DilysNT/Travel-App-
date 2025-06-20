const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
// const admin = require('firebase-admin');
const User = require('../models/User');
const router = express.Router();
const {
  login,
  getUserByUsername,
  getAllUsers,
  updateUser,
  createUser
} = require('../controllers/UserControllers');
const { authenticateToken } = require('../middleware/authMiddleware');

// Initialize Firebase Admin
// admin.initializeApp({
//   credential: admin.credential.applicationDefault()
// });

// Input validation middleware
const validateRegister = (req, res, next) => {
  const { ten_dang_nhap, ho_ten, email, so_dien_thoai, mat_khau } = req.body;
  if (!ten_dang_nhap || !ho_ten || !email || !so_dien_thoai || !mat_khau) {
    return res.status(400).json({ message: 'All fields are required' });
  }
  if (!/\S+@\S+\.\S+/.test(email)) {
    return res.status(400).json({ message: 'Invalid email format' });
  }
  if (!/^\d{10}$/.test(so_dien_thoai)) {
    return res.status(400).json({ message: 'Phone number must be 10 digits' });
  }
  next();
};

// Google Sign-In/Registration
router.post('/google', async (req, res) => {
  console.log('Google Sign-In/Registration - DISABLED');
  res.status(503).json({ message: 'Google authentication is currently disabled' });
  
  // try {
  //   const { id_token, is_register, ten_dang_nhap, ho_ten, so_dien_thoai } = req.body;
  //   if (!id_token) {
  //     return res.status(400).json({ message: 'ID token is required' });
  //   }
  //   console.log('id_token', id_token);
  //   // Verify Google IDc token
  //   // const decodedToken = await admin.auth().verifyIdToken(id_token);
  //   const { email, name } = decodedToken;

  //   let user;
  //   if (is_register) {
  //     // Registration flow
  //     if (!ten_dang_nhap || !ho_ten || !so_dien_thoai) {
  //       return res.status(400).json({ message: 'Missing required fields for registration' });
  //     }
  //     user = await User.findOne({ where: { email } });
  //     if (user) {
  //       return res.status(400).json({ message: 'Email already exists' });
  //     }
  //     const existingUsername = await User.findOne({ where: { ten_dang_nhap } });
  //     if (existingUsername) {
  //       return res.status(400).json({ message: 'Username already exists' });
  //     }
  //     if (!/^\d{10}$/.test(so_dien_thoai)) {
  //       return res.status(400).json({ message: 'Phone number must be 10 digits' });
  //     }
  //     user = await User.create({
  //       ten_dang_nhap,
  //       ho_ten,
  //       email,
  //       so_dien_thoai,
  //       mat_khau: null, // Allow null for Google users
  //       vai_tro: 'KhachHang',
  //       trang_thai: 'BinhThuong',
  //     });
  //   } else {
  //     // Login flow
  //     user = await User.findOne({ where: { email } });
  //     if (!user) {
  //       return res.status(400).json({ message: 'User not found. Please register first.' });
  //     }
  //   }

  //   // Generate JWT
  //   const token = jwt.sign(
  //     { id: user.nguoi_dung_id, ten_dang_nhap: user.ten_dang_nhap, vai_tro: user.vai_tro },
  //     process.env.JWT_SECRET,
  //     { expiresIn: '1h' }
  //   );

  //   res.status(is_register ? 201 : 200).json({
  //     token,
  //     user: {
  //       id: user.nguoi_dung_id,
  //       ten_dang_nhap: user.ten_dang_nhap,
  //       ho_ten: user.ho_ten,
  //       email: user.email,
  //       so_dien_thoai: user.so_dien_thoai || '',
  //       vai_tro: user.vai_tro,
  //     },
  //   });
  // } catch (error) {
  //   console.error('Google Sign-In error:', error);
  //   res.status(500).json({ message: 'Google Sign-In failed' });
  // }
});

// Standard Registration
router.post('/register', validateRegister, async (req, res) => {
  try {
    const { ten_dang_nhap, ho_ten, email, so_dien_thoai, mat_khau, vai_tro } = req.body;

    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) return res.status(400).json({ message: 'Email already exists' });

    const existingUsername = await User.findOne({ where: { ten_dang_nhap } });
    if (existingUsername) return res.status(400).json({ message: 'Username already exists' });

    const hashedPassword = await bcrypt.hash(mat_khau, 10);

    const user = await User.create({
      ten_dang_nhap,
      ho_ten,
      email,
      so_dien_thoai,
      mat_khau: hashedPassword,
      vai_tro: vai_tro || 'KhachHang',
      trang_thai: 'BinhThuong',
    });

    const token = jwt.sign(
      { id: user.nguoi_dung_id, ten_dang_nhap: user.ten_dang_nhap, vai_tro: user.vai_tro },
      process.env.JWT_SECRET,
      { expiresIn: '1h' }
    );

    res.status(201).json({
      message: 'User registered',
      token,
      user: {
        id: user.nguoi_dung_id,
        ten_dang_nhap: user.ten_dang_nhap,
        ho_ten: user.ho_ten,
        email: user.email,
        so_dien_thoai: user.so_dien_thoai || '',
        vai_tro: user.vai_tro,
      },
    });
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ message: 'Error registering user' });
  }
});

// Standard Login
router.post('/login', async (req, res) => {
  try {
    console.log('req.body', req.body);
    const { ten_dang_nhap, mat_khau } = req.body;
    
    // Validate input
    if (!ten_dang_nhap || !mat_khau) {
      return res.status(400).json({ message: 'Vui lòng nhập tên đăng nhập và mật khẩu' });
    }

    // Find user
    const user = await User.findOne({ where: { ten_dang_nhap } });
    if (!user) {
      return res.status(404).json({ message: 'Tên đăng nhập không tồn tại' });
    }

    // Check account status
    if (user.trang_thai === 'BiKhoa') {
      return res.status(403).json({ message: 'Tài khoản đã bị khóa' });
    }

    // Check password
    let isPasswordValid = false;
    
    // If password is not hashed (plain text)
    if (user.mat_khau === mat_khau) {
      // Hash password and update database
      const hashedPassword = await bcrypt.hash(mat_khau, 10);
      await user.update({ mat_khau: hashedPassword });
      isPasswordValid = true;
    } else {
      // Check hashed password
      isPasswordValid = await bcrypt.compare(mat_khau, user.mat_khau);
    }

    if (!isPasswordValid) {
      return res.status(401).json({ message: 'Mật khẩu không đúng' });
    }

    // Generate JWT token
    const token = jwt.sign(
      {
        nguoi_dung_id: user.nguoi_dung_id,
        ten_dang_nhap: user.ten_dang_nhap,
        vai_tro: user.vai_tro
      },
      process.env.JWT_SECRET || 'your-secret-key',
      { expiresIn: '24h' }
    );

    // Return user info and token
    res.json({
      message: 'Đăng nhập thành công',
      user: {
        nguoi_dung_id: user.nguoi_dung_id,
        ten_dang_nhap: user.ten_dang_nhap,
        ho_ten: user.ho_ten,
        email: user.email,
        so_dien_thoai: user.so_dien_thoai,
        vai_tro: user.vai_tro,
        trang_thai: user.trang_thai
      },
      token
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ message: 'Lỗi đăng nhập' });
  }
});

// Middleware kiểm tra quyền admin
const isAdmin = (req, res, next) => {
  if (req.user && req.user.vai_tro === 'QuanTri') {
    next();
  } else {
    res.status(403).json({ message: 'Không có quyền truy cập' });
  }
};

// Đăng nhập
router.post('/dangnhap', login);

// Lấy thông tin user theo tên đăng nhập
router.get('/user/:ten_dang_nhap', getUserByUsername);

// Các route yêu cầu quyền admin
router.get('/users', getAllUsers);
router.post('/users', isAdmin, createUser);
router.put('/users/:nguoi_dung_id', isAdmin, updateUser);

// Route kiểm tra token
router.get('/verify', authenticateToken, (req, res) => {
  res.json({
    message: 'Token hợp lệ',
    user: {
      nguoi_dung_id: req.user.nguoi_dung_id,
      ten_dang_nhap: req.user.ten_dang_nhap,
      ho_ten: req.user.ho_ten,
      email: req.user.email,
      so_dien_thoai: req.user.so_dien_thoai,
      vai_tro: req.user.vai_tro
    }
  });
});

module.exports = router;