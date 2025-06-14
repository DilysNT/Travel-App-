const Agency = require('../models/Agency');
const User = require('../models/User');
const Tour = require('../models/Tour');
const { Op } = require('sequelize');

// Lấy danh sách agency chờ duyệt
const getPendingAgencies = async (req, res) => {
  try {
    const agencies = await Agency.findAll({
      where: { trang_thai_duyet: 'ChoDuyet' },
      include: [
        {
          model: User,
          as: 'user',
          attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
        }
      ]
    });
    res.json(agencies);
  } catch (error) {
    console.error('Error in getPendingAgencies:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách agency chờ duyệt' });
  }
};

// Duyệt/từ chối agency
const updateAgencyStatus = async (req, res) => {
  try {
    const { agency_id } = req.params;
    const { trang_thai_duyet, ghi_chu_admin } = req.body;
    const admin_id = req.user.nguoi_dung_id; // Lấy ID của admin từ token

    const agency = await Agency.findByPk(agency_id);
    if (!agency) {
      return res.status(404).json({ message: 'Không tìm thấy agency' });
    }

    await agency.update({
      trang_thai_duyet,
      ghi_chu_admin,
      nguoi_cap_nhat: admin_id
    });

    // Nếu agency được duyệt, cập nhật trạng thái người dùng
    if (trang_thai_duyet === 'DaDuyet') {
      await User.update(
        { trang_thai: 'Active' },
        { where: { nguoi_dung_id: agency.nguoi_dung_id } }
      );
    }

    res.json({
      message: 'Cập nhật trạng thái agency thành công',
      agency
    });
  } catch (error) {
    console.error('Error in updateAgencyStatus:', error);
    res.status(500).json({ message: 'Lỗi khi cập nhật trạng thái agency' });
  }
};

// Agency tạo tour mới
const createTour = async (req, res) => {
  try {
    const agency_id = req.user.agency_id; // Lấy ID agency từ token

    // Kiểm tra agency có được duyệt không
    const agency = await Agency.findOne({
      where: {
        agency_id,
        trang_thai_duyet: 'DaDuyet'
      }
    });

    if (!agency) {
      return res.status(403).json({ 
        message: 'Agency chưa được duyệt hoặc không có quyền tạo tour' 
      });
    }

    const tourData = {
      ...req.body,
      agency_id
    };

    const tour = await Tour.create(tourData);
    res.status(201).json({
      message: 'Tạo tour thành công',
      tour
    });
  } catch (error) {
    console.error('Error in createTour:', error);
    res.status(500).json({ message: 'Lỗi khi tạo tour' });
  }
};

// Lấy danh sách tour của agency
const getAgencyTours = async (req, res) => {
  try {
    const agency_id = req.user.agency_id;

    const tours = await Tour.findAll({
      where: { agency_id },
      order: [['thoi_gian_tao', 'DESC']]
    });

    res.json(tours);
  } catch (error) {
    console.error('Error in getAgencyTours:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách tour' });
  }
};

module.exports = {
  getPendingAgencies,
  updateAgencyStatus,
  createTour,
  getAgencyTours
}; 