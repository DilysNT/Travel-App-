const express = require('express');
const router = express.Router();
const { authenticateToken } = require('../middleware/auth');
const { getThongBao, markAsRead } = require('../controllers/ThongBaoController');

// Lấy danh sách thông báo của người dùng
router.get('/', authenticateToken, getThongBao);

// Đánh dấu thông báo đã đọc
router.put('/:thong_bao_id/read', authenticateToken, markAsRead);

module.exports = router; 