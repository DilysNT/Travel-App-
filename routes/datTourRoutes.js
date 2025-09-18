const express = require('express');
const router = express.Router();
const { authenticateToken, isAdmin } = require('../middleware/auth');
const {
  getAllDatTours,
  getDatTourById,
  confirmDatTour,
  rejectDatTour,
  updateDatTourStatus,
  updatePaymentStatus,
  getUserDatTours,
  getUserDatTourById,
  getUserToursByStatus,
  getUserOngoingTourIds
} = require('../controllers/DatTourController');
const { DatTour } = require('../models');

// Lấy danh sách đơn đặt tour (chỉ admin)
router.get('/admin', authenticateToken, isAdmin, getAllDatTours);

// Lấy thông tin chi tiết đơn đặt tour
router.get('/admin/:id', authenticateToken, isAdmin, getDatTourById);

// Xác nhận đơn đặt tour (chỉ admin)
router.put('/admin/confirm/:id', authenticateToken, isAdmin, confirmDatTour);

// Từ chối đơn đặt tour (chỉ admin)
router.put('/admin/reject/:id', authenticateToken, isAdmin, rejectDatTour);

// Cập nhật trạng thái đơn hàng (chỉ admin)
router.put('/:dat_tour_id/status', authenticateToken, isAdmin, updateDatTourStatus);

// Cập nhật trạng thái thanh toán (chỉ admin)
router.put('/:dat_tour_id/payment', authenticateToken, isAdmin, updatePaymentStatus);

// Route cho user
router.get('/my-bookings', authenticateToken, getUserDatTours);
router.get('/my-bookings/:id', authenticateToken, getUserDatTourById);

// API public lấy thông tin đặt tour theo mã đặt tour (không cần đăng nhập)
router.get('/public/:dat_tour_id', async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      return res.status(404).json({ message: 'Không tìm thấy đơn đặt tour' });
    }
    res.json(datTour);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
});

router.get('/my-tours/status', authenticateToken, getUserToursByStatus);
router.get('/my-tours/ongoing', authenticateToken, getUserOngoingTourIds);

module.exports = router; 