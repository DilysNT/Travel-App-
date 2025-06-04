const Inclusion = require('../models/Inclusion');
const Tour = require('../models/Tour');
const { sequelize } = require('../config/db');

// Lấy danh sách tất cả dịch vụ bao gồm
exports.getAllInclusions = async (req, res) => {
  try {
    const inclusions = await Inclusion.findAll();
    res.json(inclusions);
  } catch (error) {
    console.error('Error in getAllInclusions:', error);
    res.status(500).json({ message: error.message });
  }
};

// Lấy thông tin chi tiết một dịch vụ bao gồm
exports.getInclusionById = async (req, res) => {
  try {
    const inclusion = await Inclusion.findByPk(req.params.id);
    if (!inclusion) {
       res.status(404).json({ message: 'Không tìm thấy dịch vụ bao gồm' });
    }
    res.json(inclusion);
  } catch (error) {
    console.error('Error in getInclusionById:', error);
    res.status(500).json({ message: error.message });
  }
};

// Lấy danh sách inclusion theo tour
exports.getInclusionsByTour = async (req, res) => {
  try {
    const tourId = req.params.tourId;
    
    // Debug: Kiểm tra dữ liệu trong bảng tour_inclusion
    const tourInclusions = await sequelize.query(
      'SELECT * FROM tour_inclusion WHERE tour_id = ?',
      {
        replacements: [tourId],
        type: sequelize.QueryTypes.SELECT
      }
    );
    console.log('Tour inclusions found:', tourInclusions);

    const inclusions = await sequelize.query(
      `SELECT i.* 
       FROM inclusion i
       INNER JOIN tour_inclusion ti ON i.inclusion_id = ti.inclusion_id
       WHERE ti.tour_id = ?`,
      {
        replacements: [tourId],
        type: sequelize.QueryTypes.SELECT
      }
    );
    
    console.log('Inclusions found for tour', tourId, ':', inclusions.length);
    res.json(inclusions);
  } catch (error) {
    console.error('Error in getInclusionsByTour:', error);
    res.status(500).json({ message: error.message });
  }
};

// Tạo dịch vụ bao gồm mới
exports.createInclusion = async (req, res) => {
  try {
    const inclusion = await Inclusion.create(req.body);
    res.status(201).json(inclusion);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

// Cập nhật thông tin dịch vụ bao gồm
exports.updateInclusion = async (req, res) => {
  try {
    const inclusion = await Inclusion.findByPk(req.params.id);
    if (!inclusion) {
      res.status(404).json({ message: 'Không tìm thấy dịch vụ bao gồm' });
    }
    await inclusion.update(req.body);
    res.json(inclusion);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

// Xóa dịch vụ bao gồm
exports.deleteInclusion = async (req, res) => {
  try {
    const inclusion = await Inclusion.findByPk(req.params.id);
    if (!inclusion) {
      res.status(404).json({ message: 'Không tìm thấy dịch vụ bao gồm' });
    }
    await inclusion.destroy();
    res.json({ message: 'Đã xóa dịch vụ bao gồm thành công' });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
}; 