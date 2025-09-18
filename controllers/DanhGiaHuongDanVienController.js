const { DanhGiaHuongDanVien, DatTour, User, Tour } = require('../models');

// Tạo mới đánh giá hướng dẫn viên
const createDanhGia = async (req, res) => {
  try {
    const {
      dat_tour_id,
      tour_id,
      huong_dan_vien_id,
      nguoi_dung_id,
      diem_ky_nang,
      nhan_xet_ky_nang,
      diem_thai_do,
      nhan_xet_thai_do,
      diem_to_chuc,
      nhan_xet_to_chuc
    } = req.body;

    // Kiểm tra trạng thái đơn đặt tour
    const datTour = await DatTour.findByPk(dat_tour_id);
    if (!datTour || datTour.trang_thai_don !== 'DaHoanThanh') {
      return res.status(400).json({ message: 'Bạn chỉ có thể đánh giá sau khi tour đã hoàn thành!' });
    }

    // Kiểm tra trùng đánh giá (1 người chỉ được đánh giá 1 lần cho 1 booking)
    const existed = await DanhGiaHuongDanVien.findOne({
      where: { dat_tour_id, nguoi_dung_id }
    });
    if (existed) {
      return res.status(400).json({ message: 'Bạn đã đánh giá hướng dẫn viên cho tour này!' });
    }

    // Tạo đánh giá
    const danhGia = await DanhGiaHuongDanVien.create({
      dat_tour_id,
      tour_id,
      huong_dan_vien_id,
      nguoi_dung_id,
      diem_ky_nang,
      nhan_xet_ky_nang,
      diem_thai_do,
      nhan_xet_thai_do,
      diem_to_chuc,
      nhan_xet_to_chuc
    });

    res.status(201).json({ message: 'Đánh giá thành công!', danhGia });
  } catch (error) {
    console.error('Lỗi khi tạo đánh giá:', error);
    res.status(500).json({ message: 'Lỗi server khi tạo đánh giá', error: error.message });
  }
};

// Lấy chi tiết 1 đánh giá
const getDanhGiaById = async (req, res) => {
  try {
    const { id } = req.params;
    const danhGia = await DanhGiaHuongDanVien.findByPk(id, {
      include: [
        { model: require('../models').User, as: 'nguoiDanhGia', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').User, as: 'huongDanVien', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').Tour, as: 'tour', attributes: ['tour_id', 'ten_tour', 'ma_tour'] },
        { model: require('../models').DatTour, as: 'datTour' }
      ]
    });
    if (!danhGia) return res.status(404).json({ message: 'Không tìm thấy đánh giá' });
    res.json(danhGia);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
};

// Lấy tất cả đánh giá của 1 tour
const getDanhGiaByTour = async (req, res) => {
  try {
    const { tour_id } = req.params;
    const danhGias = await DanhGiaHuongDanVien.findAll({
      where: { tour_id },
      include: [
        { model: require('../models').User, as: 'nguoiDanhGia', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').User, as: 'huongDanVien', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').Tour, as: 'tour', attributes: ['tour_id', 'ten_tour', 'ma_tour'] },
        { model: require('../models').DatTour, as: 'datTour' }
      ]
    });
    res.json(danhGias);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
};

// Lấy tất cả đánh giá của 1 hướng dẫn viên
const getDanhGiaByGuide = async (req, res) => {
  try {
    const { huong_dan_vien_id } = req.params;
    const danhGias = await DanhGiaHuongDanVien.findAll({
      where: { huong_dan_vien_id },
      include: [
        { model: require('../models').User, as: 'nguoiDanhGia', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').User, as: 'huongDanVien', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').Tour, as: 'tour', attributes: ['tour_id', 'ten_tour', 'ma_tour'] },
        { model: require('../models').DatTour, as: 'datTour' }
      ]
    });
    res.json(danhGias);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
};

// Lấy tất cả đánh giá theo booking
const getDanhGiaByBooking = async (req, res) => {
  try {
    const { dat_tour_id } = req.params;
    const danhGias = await DanhGiaHuongDanVien.findAll({
      where: { dat_tour_id },
      include: [
        { model: require('../models').User, as: 'nguoiDanhGia', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').User, as: 'huongDanVien', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: require('../models').Tour, as: 'tour', attributes: ['tour_id', 'ten_tour', 'ma_tour'] },
        { model: require('../models').DatTour, as: 'datTour' }
      ]
    });
    res.json(danhGias);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
};

module.exports = {
  createDanhGia,
  getDanhGiaById,
  getDanhGiaByTour,
  getDanhGiaByGuide,
  getDanhGiaByBooking
}; 