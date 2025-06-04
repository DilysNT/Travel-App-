const express = require('express');
const router = express.Router();
const inclusionController = require('../controllers/inclusionController');

// Lấy danh sách tất cả dịch vụ bao gồm
router.get('/', inclusionController.getAllInclusions);

// Lấy thông tin chi tiết một dịch vụ bao gồm
router.get('/:id', inclusionController.getInclusionById);

// Lấy danh sách dịch vụ bao gồm theo tour
router.get('/tour/:tourId', inclusionController.getInclusionsByTour);

// Tạo dịch vụ bao gồm mới
router.post('/', inclusionController.createInclusion);

// Cập nhật thông tin dịch vụ bao gồm
router.put('/:id', inclusionController.updateInclusion);

// Xóa dịch vụ bao gồm
router.delete('/:id', inclusionController.deleteInclusion);

module.exports = router; 