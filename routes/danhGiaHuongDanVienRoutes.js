const express = require('express');
const router = express.Router();
const {
  createDanhGia,
  getDanhGiaById,
  getDanhGiaByTour,
  getDanhGiaByGuide,
  getDanhGiaByBooking
} = require('../controllers/DanhGiaHuongDanVienController');

// Tạo mới đánh giá hướng dẫn viên
router.post('/', createDanhGia);
// Xem chi tiết 1 đánh giá
router.get('/:id', getDanhGiaById);
// Lấy tất cả đánh giá của 1 tour
router.get('/tour/:tour_id', getDanhGiaByTour);
// Lấy tất cả đánh giá của 1 hướng dẫn viên
router.get('/guide/:huong_dan_vien_id', getDanhGiaByGuide);
// Lấy tất cả đánh giá theo booking
router.get('/booking/:dat_tour_id', getDanhGiaByBooking);

module.exports = router; 