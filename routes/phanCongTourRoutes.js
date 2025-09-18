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
const { PhanCongTour, User } = require('../models');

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

// Lấy hướng dẫn viên được phân công cho đơn đặt tour
router.get('/dat-tour/:datTourId/guide', authenticateToken, async (req, res) => {
  try {
    const datTourId = req.params.datTourId;
    // Lấy thông tin booking
    const datTour = await require('../models').DatTour.findByPk(datTourId);
    if (!datTour) {
      return res.status(404).json({ message: 'Không tìm thấy đơn đặt tour' });
    }
    // Tìm phân công hướng dẫn viên theo tour_id và ngày khởi hành (nếu có)
    const where = { tour_id: datTour.tour_id };
    if (datTour.ngay_khoi_hanh_id) {
      where.ngay_khoi_hanh_id = datTour.ngay_khoi_hanh_id;
    }
    const guide = await require('../models').PhanCongTour.findOne({
      where,
      include: [{ model: require('../models').User, as: 'huong_dan_vien' }]
    });
    if (!guide || !guide.huong_dan_vien) {
      return res.status(404).json({ message: 'No guide assigned' });
    }
    res.json({
      nguoi_dung_id: guide.huong_dan_vien.nguoi_dung_id,
      ho_ten: guide.huong_dan_vien.ho_ten,
      fcm_token: guide.huong_dan_vien.fcm_token
    });
  } catch (error) {
    console.error('Error fetching tour guide:', error);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router; 