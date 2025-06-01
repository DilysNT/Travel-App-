const User = require('../models/User');
const bcrypt = require('bcryptjs');

const createUser = async (req, res) => {
  try {
    const { ten_dang_nhap, ho_ten, email, so_dien_thoai, mat_khau, vai_tro } = req.body;

    // Check for existing user
    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) return res.status(400).json({ message: 'Email already exists' });

    // Hash password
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

    res.status(201).json({ id: user.nguoi_dung_id, ten_dang_nhap, ho_ten, email, vai_tro });
  } catch (error) {
    res.status(500).json({ message: 'Error creating user', error: error.message });
  }
};

const getAllUsers = async (req, res) => {
  try {
    const users = await User.findAll({
      attributes: { exclude: ['mat_khau'] },
    });
    res.status(200).json(users);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching users', error: error.message });
  }
};

const getUserById = async (req, res) => {
  try {
    const user = await User.findByPk(req.params.id, {
      attributes: { exclude: ['mat_khau'] },
    });
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.status(200).json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching user', error: error.message });
  }
};

const updateUser = async (req, res) => {
  try {
    const user = await User.findByPk(req.params.id);
    if (!user) return res.status(404).json({ message: 'User not found' });

    const { ho_ten, email, so_dien_thoai, vai_tro, trang_thai, nguoi_cap_nhat } = req.body;

    await user.update({
      ho_ten,
      email,
      so_dien_thoai,
      vai_tro,
      trang_thai,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date(),
    });

    res.status(200).json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error updating user', error: error.message });
  }
};

module.exports = {
  createUser,
  getAllUsers,
  getUserById,
  updateUser,
};