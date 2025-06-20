const { User } = require('../models');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

// Đăng nhập
const login = async (req, res) => {
  try {
    const { tenDangNhap, matKhau } = req.body;
    console.log('tenDangNhap', tenDangNhap);
    console.log('matkhau', matKhau);
    const ten_dang_nhap = tenDangNhap;
    const mat_khau = matKhau;
    // Tìm user theo tên đăng nhập
    const user = await User.findOne({ where: { ten_dang_nhap } });
    if (!user) {
      res.status(404).json({ message: 'Tên đăng nhập không tồn tại' });
    }

    // Kiểm tra trạng thái tài khoản
    if (user.trang_thai === 'Khoa') {
       res.status(403).json({ message: 'Tài khoản đã bị khóa' });
    }

    // Kiểm tra mật khẩu
    let isPasswordValid = false;
    
    // Nếu mật khẩu chưa được mã hóa (plain text)
    if (user.mat_khau === mat_khau) {
      // Mã hóa mật khẩu và cập nhật vào database
      const hashedPassword = await bcrypt.hash(mat_khau, 10);
      await user.update({ mat_khau: hashedPassword });
      isPasswordValid = true;
    } else {
      // Kiểm tra mật khẩu đã mã hóa
      isPasswordValid = await bcrypt.compare(mat_khau, user.mat_khau);
    }

    if (!isPasswordValid) {
      res.status(401).json({ message: 'Mật khẩu không đúng' });
    }

    // Tạo JWT token
    const token = jwt.sign(
      {
        nguoi_dung_id: user.nguoi_dung_id,
        ten_dang_nhap: user.ten_dang_nhap,
        vai_tro: user.vai_tro
      },
      process.env.JWT_SECRET || 'your-secret-key',
      { expiresIn: '24h' }
    );

    // Trả về thông tin user và token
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
};

// Lấy thông tin user theo tên đăng nhập
const getUserByUsername = async (req, res) => {
  try {
    const { ten_dang_nhap } = req.params;
    const user = await User.findOne({ 
      where: { ten_dang_nhap },
      attributes: { exclude: ['mat_khau'] }
    });

    if (!user) {
      res.status(404).json({ message: 'Không tìm thấy người dùng' });
    }

    res.json({
      nguoiDungId: user.nguoi_dung_id,
      tenDangNhap: user.ten_dang_nhap,
      hoTen: user.ho_ten,
      email: user.email,
      soDienThoai: user.so_dien_thoai,
      vaiTro: user.vai_tro,
      trangThai: user.trang_thai
    });
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({ message: 'Lỗi lấy thông tin người dùng' });
  }
};

// Lấy danh sách người dùng
const getAllUsers = async (req, res) => {
  try {
    const users = await User.findAll({
      attributes: { exclude: ['mat_khau'] },
      order: [['nguoi_dung_id', 'ASC']]
    });

    const formattedUsers = users.map(user => ({
      nguoiDungId: user.nguoi_dung_id,
      tenDangNhap: user.ten_dang_nhap,
      hoTen: user.ho_ten,
      email: user.email,
      soDienThoai: user.so_dien_thoai,
      vaiTro: user.vai_tro,
      trangThai: user.trang_thai,
      thoiGianTao: user.thoi_gian_tao,
      thoiGianCapNhat: user.thoi_gian_cap_nhat
    }));

    res.json(formattedUsers);
  } catch (error) {
    console.error('Get all users error:', error);
    res.status(500).json({ message: 'Lỗi lấy danh sách người dùng' });
  }
};

// Cập nhật thông tin người dùng
const updateUser = async (req, res) => {
  try {
    const { nguoi_dung_id } = req.params;
    const { ho_ten, email, so_dien_thoai, vai_tro, trang_thai, nguoi_cap_nhat } = req.body;

    const user = await User.findByPk(nguoi_dung_id);
    if (!user) {
      res.status(404).json({ message: 'Không tìm thấy người dùng' });
    }

    await user.update({
      ho_ten,
      email,
      so_dien_thoai,
      vai_tro,
      trang_thai,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date()
    });

    res.json({
      message: 'Cập nhật thông tin thành công',
      user: {
        nguoiDungId: user.nguoi_dung_id,
        tenDangNhap: user.ten_dang_nhap,
        hoTen: user.ho_ten,
        email: user.email,
        soDienThoai: user.so_dien_thoai,
        vaiTro: user.vai_tro,
        trangThai: user.trang_thai
      }
    });
  } catch (error) {
    console.error('Update user error:', error);
    res.status(500).json({ message: 'Lỗi cập nhật thông tin người dùng' });
  }
};

// Thêm người dùng mới
const createUser = async (req, res) => {
  try {
    const { ten_dang_nhap, ho_ten, email, so_dien_thoai, mat_khau, vai_tro } = req.body;

    // Kiểm tra tên đăng nhập đã tồn tại
    const existingUsername = await User.findOne({ where: { ten_dang_nhap } });
    if (existingUsername) {
      res.status(400).json({ message: 'Tên đăng nhập đã tồn tại' });
    }

    // Kiểm tra email đã tồn tại
    const existingEmail = await User.findOne({ where: { email } });
    if (existingEmail) {
      res.status(400).json({ message: 'Email đã tồn tại' });
    }

    // Mã hóa mật khẩu
    const hashedPassword = await bcrypt.hash(mat_khau, 10);

    // Tạo user mới
    const user = await User.create({
      ten_dang_nhap,
      ho_ten,
      email,
      so_dien_thoai,
      mat_khau: hashedPassword,
      vai_tro: vai_tro || 'KhachHang',
      trang_thai: 'BinhThuong'
    });

    res.status(201).json({
      message: 'Thêm người dùng thành công',
      user: {
        nguoiDungId: user.nguoi_dung_id,
        tenDangNhap: user.ten_dang_nhap,
        hoTen: user.ho_ten,
        email: user.email,
        soDienThoai: user.so_dien_thoai,
        vaiTro: user.vai_tro,
        trangThai: user.trang_thai
      }
    });
  } catch (error) {
    console.error('Create user error:', error);
    res.status(500).json({ message: 'Lỗi thêm người dùng' });
  }
};

// Cập nhật FCM token
// const updateFCMToken = async (req, res) => {
//   try {
//     const { fcm_token } = req.body;
//     const nguoi_dung_id = req.user.nguoi_dung_id;

//     if (!fcm_token) {
//       return res.status(400).json({ message: 'FCM token là bắt buộc' });
//     }

//     // Cập nhật FCM token cho user
//     await User.update(
//       { fcm_token },
//       { where: { nguoi_dung_id } }
//     );

//     res.status(200).json({
//       message: 'Cập nhật FCM token thành công'
//     });
//   } catch (error) {
//     console.error('Lỗi khi cập nhật FCM token:', error);
//     res.status(500).json({ message: 'Lỗi server khi cập nhật FCM token' });
//   }
// };

// Mock function để tránh lỗi
const updateFCMToken = async (req, res) => {
  console.log('FCM disabled - Mock updateFCMToken in UserControllers');
  res.json({ message: 'FCM functionality disabled' });
};

module.exports = {
  login,
  getUserByUsername,
  getAllUsers,
  updateUser,
  createUser,
  updateFCMToken
};