const express = require('express');
const router = express.Router();
const createBooking = require('../controllers/BookingControllers');

router.post('/', createBooking);

//router.get('/', BookingController.getAllBookings);
// router.get('/:id', BookingController.getBookingById);
// router.put('/:id/status', BookingController.updateBookingStatus);

module.exports = router;