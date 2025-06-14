const express = require('express');
const router = express.Router();
const {
  phanCongTour,
  getPhanCongByHuongDanVien,
  updateTrangThaiPhanCong,
  getHuongDanVien,
  getAllPhanCong,
  getPhanCongByStatus,
  getTourParticipants
} = require('../controllers/PhanCongTourController');
const { authenticateToken, isAdmin, isGuide } = require('../middleware/authMiddleware');

// Lấy tất cả phân công tour (chỉ admin)
router.get('/', authenticateToken, isAdmin, getAllPhanCong);

// Lấy danh sách hướng dẫn viên (chỉ admin)
router.get('/huong-dan-vien', authenticateToken, isAdmin, getHuongDanVien);

// Phân công tour cho hướng dẫn viên (chỉ admin)
router.post('/', authenticateToken, isAdmin, phanCongTour);

// Lấy danh sách tour được phân công cho hướng dẫn viên
router.get('/huong-dan-vien/:huong_dan_vien_id', authenticateToken, getPhanCongByHuongDanVien);

// Lấy danh sách tour đang diễn ra và sắp tới cho hướng dẫn viên
router.get('/huong-dan-vien/:huong_dan_vien_id/status', authenticateToken, getPhanCongByStatus);

// Cập nhật trạng thái phân công (admin hoặc hướng dẫn viên)
router.put('/:phan_cong_id/trang-thai', authenticateToken, (req, res, next) => {
  if (req.user.vai_tro === 'QuanTriVien' || req.user.vai_tro === 'HuongDanVien') {
    next();
  } else {
    res.status(403).json({ message: 'Bạn không có quyền thực hiện thao tác này' });
  }
}, updateTrangThaiPhanCong);

// Route để lấy danh sách người tham gia tour cho hướng dẫn viên
router.get('/tour/:tour_id/participants', authenticateToken, (req, res, next) => {
  if (req.user.vai_tro === 'QuanTriVien' || req.user.vai_tro === 'HuongDanVien') {
    next();
  } else {
    res.status(403).json({ message: 'Bạn không có quyền truy cập thông tin này' });
  }
}, getTourParticipants);

module.exports = router; 