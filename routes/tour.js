const express = require('express');
const router = express.Router();
const {
  createTour,
  getAllTours,
  getTourById,
  updateTour,
  updateTourStatus,
  deleteTour,
  getMediaByTourId,
  getDeparturesByTourId,
  getDestinationsByTourId,
  getHotelsByTourId,
  getInclusionsByTourId,
  getExclusionsByTourId,
  getItineraryByTourId,
  getAllExclusions,
  getAllDestinations
} = require('../controllers/TourControllers');

// Lấy danh sách tour
router.get('/', getAllTours);

// Lấy danh sách địa điểm
router.get('/destinations', getAllDestinations);

// Lấy danh sách dịch vụ không bao gồm
router.get('/exclusions', getAllExclusions);

// Lấy media của tour
router.get('/media/tour/:id', getMediaByTourId);

// Lấy thông tin chi tiết tour
router.get('/:id', getTourById);

// Lấy danh sách ngày khởi hành của tour
router.get('/:id/departures', getDeparturesByTourId);

// Lấy danh sách địa điểm của tour
router.get('/:id/destinations', getDestinationsByTourId);

// Lấy danh sách khách sạn của tour
router.get('/:id/hotels', getHotelsByTourId);

// Lấy danh sách dịch vụ bao gồm của tour
router.get('/:id/inclusions', getInclusionsByTourId);

// Lấy danh sách dịch vụ không bao gồm của tour
router.get('/:id/exclusions', getExclusionsByTourId);

// Lấy lịch trình của tour
router.get('/:id/itinerary', getItineraryByTourId);

// Tạo tour mới
router.post('/', createTour);

// Admin cập nhật thông tin tour
router.post('/admin/update/:id', updateTour);

// Cập nhật tour
router.put('/:id', updateTour);

// Cập nhật trạng thái tour
router.patch('/:id/status', updateTourStatus);

// Xóa tour
router.delete('/:id', deleteTour);

module.exports = router; 