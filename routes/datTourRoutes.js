const express = require('express');
const router = express.Router();
const {
  getAllDatTours,
  getDatTourById,
  confirmDatTour,
  rejectDatTour,
  updateDatTourStatus,
  updatePaymentStatus
} = require('../controllers/DatTourController');

// Lấy danh sách đơn đặt tour
router.get('/', getAllDatTours);

// Lấy chi tiết đơn đặt tour
router.get('/:id', getDatTourById);

// Xác nhận đơn đặt tour
router.post('/:dat_tour_id/confirm', confirmDatTour);

// Từ chối đơn đặt tour
router.post('/:dat_tour_id/reject', rejectDatTour);

// Cập nhật trạng thái đơn đặt tour
router.put('/:dat_tour_id/status', updateDatTourStatus);

// Cập nhật trạng thái thanh toán
router.put('/:dat_tour_id/payment', updatePaymentStatus);

module.exports = router; 