const express = require('express');
const router = express.Router();
const { createTour, getAllTours, getTourById, updateTour, getMediaByTourId } = require('../controllers/TourControllers');

router.post('/', createTour);
router.get('/', getAllTours);
router.get('/:id', getTourById);
router.put('/:id', updateTour);
router.get('/media/tour/:id', getMediaByTourId);

module.exports = router;