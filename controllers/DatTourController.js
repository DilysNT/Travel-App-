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
    const datTours = await sequelize.query(
      `SELECT dt.*, 
              t.ma_tour, t.ten_tour,
              u.ho_ten as nguoi_dat_ten,
              nkh.ngay_khoi_hanh
       FROM dattour dt
       LEFT JOIN tourdulich t ON dt.tour_id = t.tour_id
       LEFT JOIN nguoidung u ON dt.nguoi_dung_id = u.nguoi_dung_id
       LEFT JOIN ngay_khoi_hanh nkh ON t.ngay_khoi_hanh_id = nkh.ngay_khoi_hanh_id
       ORDER BY dt.dat_tour_id DESC`,
      {
        type: sequelize.QueryTypes.SELECT
      }
    );
    res.json(datTours);
  } catch (error) {
    console.error('Error fetching dat tours:', error);
    res.status(500).json({ message: error.message });
  }
};

// Lấy chi tiết đơn đặt tour
const getDatTourById = async (req, res) => {
  try {
    const datTour = await DatTour.findByPk(req.params.id, {
      include: [
        {
          model: Tour,
          attributes: ['tour_id', 'ma_tour', 'ten_tour', 'gia'],
          include: [
            {
              model: NgayKhoiHanh,
              attributes: ['ngay_khoi_hanh_id', 'ngay_khoi_hanh', 'ghi_chu']
            }
          ]
        },
        {
          model: User,
          attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
        }
      ]
    });

    if (!datTour) {
      res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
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
    const { nguoi_cap_nhat } = req.body;

    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour) {
      res.status(404).json({ message: 'Đơn đặt tour không tồn tại' });
    }

    await datTour.update({
      trang_thai_don: 'DaXacNhan',
      nguoi_cap_nhat: nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date()
    });

    res.json({ message: 'Xác nhận đơn đặt tour thành công', datTour });
  } catch (error) {
    console.error('Error confirming dat tour:', error);
    res.status(500).json({ message: error.message });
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

module.exports = {
  getAllDatTours,
  getDatTourById,
  confirmDatTour,
  rejectDatTour,
  updateDatTourStatus,
  updatePaymentStatus
}; 