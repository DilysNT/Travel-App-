const { sequelize } = require('../config/db');
const {
  DatTour,
  Tour,
  User,
  NgayKhoiHanh
} = require('../models/associations');

// Lấy danh sách đơn đặt tour
const getAllDatTours = async (req, res) => {
  try {
    const datTours = await DatTour.findAll({
      include: [
        {
          model: User,
          as: 'user',
          attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
        },
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ten_tour', 'ma_tour', 'gia']
        },
        {
          model: User,
          as: 'nguoi_cap_nhat_user',
          attributes: ['nguoi_dung_id', 'ho_ten', 'email']
        }
      ],
      order: [['thoi_gian_tao', 'DESC']]
    });

    res.json({
      message: 'Lấy danh sách đơn đặt tour thành công',
      total: datTours.length,
      datTours
    });
  } catch (error) {
    console.error('Error getting tour bookings:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách đơn đặt tour' });
  }
};

// Lấy chi tiết đơn đặt tour
const getDatTourById = async (req, res) => {
  try {
    const datTour = await DatTour.findByPk(req.params.id, {
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ma_tour', 'ten_tour', 'gia'],
          include: [
            {
              model: NgayKhoiHanh,
              as: 'ngay_khoi_hanh',
              attributes: ['ngay_khoi_hanh_id', 'ngay_khoi_hanh', 'ghi_chu']
            }
          ]
        },
        {
          model: User,
          as: 'user',
          attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
        }
      ]
    });

    if (!datTour) {
      return res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
    }

    res.json(datTour);
  } catch (error) {
    console.error('Error fetching dat tour:', error);
    res.status(500).json({ message: error.message });
  }
};

// Xác nhận đơn đặt tour
const confirmDatTour = async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const admin_id = req.user.nguoi_dung_id; // Lấy ID của admin từ token

    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      return res.status(404).json({ message: 'Không tìm thấy đơn đặt tour' });
    }

    // Kiểm tra trạng thái hiện tại
    if (datTour.trang_thai_don !== 'ChoXuLy') {
      return res.status(400).json({ 
        message: 'Không thể xác nhận đơn hàng này',
        currentStatus: datTour.trang_thai_don
      });
    }

    // Cập nhật trạng thái đơn hàng
    await datTour.update({
      trang_thai_don: 'DaXacNhan',
      nguoi_cap_nhat: admin_id
    });

    res.json({
      message: 'Xác nhận đơn đặt tour thành công',
      datTour
    });
  } catch (error) {
    console.error('Error confirming tour booking:', error);
    res.status(500).json({ message: 'Lỗi khi xác nhận đơn đặt tour' });
  }
};

// Từ chối đơn đặt tour
const rejectDatTour = async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const { nguoi_cap_nhat, ly_do_tu_choi } = req.body;

    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
    }

    await datTour.update({
      trang_thai_don: 'DaHuy',
      nguoi_cap_nhat: nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date(),
      ly_do_tu_choi
    });

    res.json({ message: 'Từ chối đơn đặt tour thành công', datTour });
  } catch (error) {
    console.error('Error rejecting dat tour:', error);
    res.status(500).json({ message: error.message });
  }
};

// Cập nhật trạng thái đơn đặt tour
const updateDatTourStatus = async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const { trang_thai_don, nguoi_cap_nhat } = req.body;

    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
    }

    await datTour.update({
      trang_thai_don,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date()
    });

    res.json({ message: 'Cập nhật trạng thái đơn đặt tour thành công', datTour });
  } catch (error) {
    console.error('Error updating dat tour status:', error);
    res.status(500).json({ message: error.message });
  }
};

// Cập nhật trạng thái thanh toán
const updatePaymentStatus = async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const { 
      trang_thai_thanh_toan, 
      so_tien_thanh_toan,
      ngay_thanh_toan,
      phuong_thuc,
      nguoi_cap_nhat 
    } = req.body;

    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
    }

    await datTour.update({
      trang_thai_thanh_toan,
      so_tien_thanh_toan,
      ngay_thanh_toan,
      phuong_thuc,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date()
    });

    res.json({ message: 'Cập nhật trạng thái thanh toán thành công', datTour });
  } catch (error) {
    console.error('Error updating payment status:', error);
    res.status(500).json({ message: error.message });
  }
};

const getUserDatTours = async (req, res) => {
  try {
    const userId = req.user.nguoi_dung_id; // Lấy ID của user từ token

    const datTours = await DatTour.findAll({
      where: {
        nguoi_dung_id: userId
      },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ten_tour', 'ma_tour', 'gia']
        }
      ],
      order: [['thoi_gian_tao', 'DESC']]
    });

    res.json({
      message: 'Lấy danh sách đơn đặt tour thành công',
      total: datTours.length,
      datTours
    });
  } catch (error) {
    console.error('Error getting user tour bookings:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách đơn đặt tour' });
  }
};

const getUserDatTourById = async (req, res) => {
  try {
    const userId = req.user.nguoi_dung_id;
    const datTourId = req.params.id;

    const datTour = await DatTour.findOne({
      where: {
        dat_tour_id: datTourId,
        nguoi_dung_id: userId
      },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ten_tour', 'ma_tour', 'gia']
        }
      ]
    });

    if (!datTour) {
      return res.status(404).json({ message: 'Không tìm thấy đơn đặt tour' });
    }

    res.json({
      message: 'Lấy thông tin đơn đặt tour thành công',
      datTour
    });
  } catch (error) {
    console.error('Error getting tour booking details:', error);
    res.status(500).json({ message: 'Lỗi khi lấy thông tin đơn đặt tour' });
  }
};

// Lấy danh sách tour đã hoàn thành và đang diễn ra của người dùng
const getUserToursByStatus = async (req, res) => {
  try {
    const userId = req.user.nguoi_dung_id;
    // Tour đã hoàn thành
    const toursHoanThanh = await DatTour.findAll({
      where: {
        nguoi_dung_id: userId,
        trang_thai_don: 'DaHoanThanh'
      },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ten_tour', 'ma_tour', 'gia']
        }
      ],
      order: [['thoi_gian_tao', 'DESC']]
    });
    // Tour đang diễn ra (ví dụ: DaXacNhan)
    const toursDangDienRa = await DatTour.findAll({
      where: {
        nguoi_dung_id: userId,
        trang_thai_don: 'DaXacNhan'
      },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ten_tour', 'ma_tour', 'gia']
        }
      ],
      order: [['thoi_gian_tao', 'DESC']]
    });
    res.json({
      message: 'Lấy danh sách tour đã hoàn thành và đang diễn ra thành công',
      toursHoanThanh,
      toursDangDienRa
    });
  } catch (error) {
    console.error('Error getting user tours by status:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách tour', error: error.message });
  }
};

// Lấy danh sách datTourId của tour đang diễn ra cho người dùng
const getUserOngoingTourIds = async (req, res) => {
  try {
    const userId = req.user.nguoi_dung_id;
    const ongoingTours = await DatTour.findAll({
      where: {
        nguoi_dung_id: userId,
        trang_thai_don: 'DaXacNhan'
      },
      attributes: ['dat_tour_id'],
      order: [['thoi_gian_tao', 'DESC']]
    });
    const datTourIds = ongoingTours.map(t => t.dat_tour_id);
    res.json({ datTourIds });
  } catch (error) {
    console.error('Error getting ongoing tour ids:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách datTourId tour đang diễn ra', error: error.message });
  }
};

module.exports = {
  getAllDatTours,
  getUserDatTours,
  getUserDatTourById,
  getDatTourById,
  confirmDatTour,
  rejectDatTour,
  updateDatTourStatus,
  updatePaymentStatus,
  getUserToursByStatus,
  getUserOngoingTourIds
}; 