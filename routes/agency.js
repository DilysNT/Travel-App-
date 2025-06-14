const express = require('express');
const router = express.Router();
const AgencyController = require('../controllers/AgencyController');
const { authenticateToken, isAdmin, isAgency } = require('../middleware/auth');

// Routes cho Admin
router.get('/pending', authenticateToken, isAdmin, AgencyController.getPendingAgencies);
router.put('/:agency_id/status', authenticateToken, isAdmin, AgencyController.updateAgencyStatus);

// Routes cho Agency
router.post('/tours', authenticateToken, isAgency, AgencyController.createTour);
router.get('/tours', authenticateToken, isAgency, AgencyController.getAgencyTours);

module.exports = router; 