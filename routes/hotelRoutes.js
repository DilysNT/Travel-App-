const express = require('express');
const router = express.Router();
const hotelController = require('../controllers/hotelController');

// Lấy danh sách tất cả khách sạn
router.get('/', hotelController.getAllHotels);

// Lấy thông tin chi tiết một khách sạn
router.get('/:id', hotelController.getHotelById);

// Lấy danh sách khách sạn theo tour
router.get('/tour/:tourId', hotelController.getHotelsByTour);

// Tạo khách sạn mới
router.post('/', hotelController.createHotel);

// Cập nhật thông tin khách sạn
router.put('/:id', hotelController.updateHotel);

// Xóa khách sạn
router.delete('/:id', hotelController.deleteHotel);

module.exports = router; 