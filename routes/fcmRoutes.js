const express = require('express');
const router = express.Router();
const { authenticateToken } = require('../middleware/auth');
const { updateFCMToken, testFCMNotification, getFcmTokens } = require('../controllers/FCMController');

router.put('/token', authenticateToken, updateFCMToken);

router.post('/test', authenticateToken, testFCMNotification);
router.get('/tokens/:userId', getFcmTokens);
module.exports = router;