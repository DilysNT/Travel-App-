const express = require('express');
const router = express.Router();
const ItineraryController = require('../controllers/ItineraryController');

// // Get destinations for an itinerary
// router.get('/:itinerary_id/destinations', ItineraryController.getItineraryDestinations);

// Add destination to itinerary
router.post('/:itinerary_id/destinations', ItineraryController.addDestinationToItinerary);

// // Remove destination from itinerary
// router.delete('/:itinerary_id/destinations/:dia_diem_id', ItineraryController.removeDestinationFromItinerary);

module.exports = router; 