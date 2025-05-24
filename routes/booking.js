const express = require('express');
const router = express.Router();
const BookingController = require('../controllers/BookingControllers');

router.post('/', BookingController.createBooking);
router.get('/', BookingController.getAllBookings);
router.get('/:id', BookingController.getBookingById);
router.put('/:id/status', BookingController.updateBookingStatus);

module.exports = router;