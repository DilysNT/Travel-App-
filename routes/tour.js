const express = require('express');
const router = express.Router();
const TourController = require('../controllers/TourControllers');

router.post('/', TourController.createTour);
router.get('/', TourController.getAllTours);
router.get('/:id', TourController.getTourById);
router.put('/:id', TourController.updateTour);

module.exports = router;