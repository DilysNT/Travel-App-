const express = require('express');
const router = express.Router();
const { authenticateToken, isHuongDanVien } = require('../middleware/auth');
const {
  diemDanhNguoiThamGia,
  getDiemDanhByTour,
  getLichSuDiemDanh,
  createDiemDanhRequest,
  confirmDiemDanh,
  updateDiemDanhStatus,
  nguoiDungXacNhanDiemDanh,
  getDiemDanhStatus
} = require('../controllers/DiemDanhController');

// Middleware kiểm tra quyền xem lịch sử điểm danh
const checkDiemDanhPermission = (req, res, next) => {
  const { nguoi_dung_id } = req.params;
  // Cho phép người dùng xem lịch sử của chính họ hoặc hướng dẫn viên xem lịch sử của khách hàng
  if (req.user.nguoi_dung_id === parseInt(nguoi_dung_id) || req.user.vai_tro === 'HuongDanVien') {
    next();
  } else {
    res.status(403).json({ message: 'Bạn không có quyền xem lịch sử điểm danh này' });
  }
};

// API cho hướng dẫn viên
router.post('/request/:dat_tour_id', authenticateToken, isHuongDanVien, createDiemDanhRequest); // Tạo yêu cầu điểm danh
router.put('/status/:diem_danh_id', authenticateToken, isHuongDanVien, updateDiemDanhStatus); // Hướng dẫn viên cập nhật trạng thái
router.post('/:dat_tour_id', authenticateToken, isHuongDanVien, diemDanhNguoiThamGia); // Điểm danh trực tiếp
router.get('/tour/:tour_id', authenticateToken, isHuongDanVien, getDiemDanhByTour); // Xem danh sách điểm danh của tour

// API cho người dùng
router.put('/confirm/:diem_danh_id', authenticateToken, confirmDiemDanh); // Người dùng xác nhận điểm danh
router.put('/xac-nhan/:diem_danh_id', authenticateToken, nguoiDungXacNhanDiemDanh);
router.get('/lich-su/:nguoi_dung_id', authenticateToken, checkDiemDanhPermission, getLichSuDiemDanh); // Xem lịch sử điểm danh
router.get('/status/:nguoi_dung_id', authenticateToken, getDiemDanhStatus); // Xem trạng thái điểm danh

module.exports = router; 