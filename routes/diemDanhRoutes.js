const express = require('express');
const router = express.Router();
const { authenticateToken, isHuongDanVien } = require('../middleware/auth');
const {
  diemDanhNguoiThamGia,
  getDiemDanhByTour,
  getLichSuDiemDanh,
  createDiemDanhRequest,
  confirmDiemDanh,
  updateDiemDanhStatus,
  nguoiDungXacNhanDiemDanh,
  getDiemDanhStatus
} = require('../controllers/DiemDanhController');
const { ThongBao, DiemDanh, DatTour, User, Tour } = require('../models');
const { sendFCMNotification } = require('../utils/fcm');

// Middleware kiểm tra quyền xem lịch sử điểm danh
const checkDiemDanhPermission = (req, res, next) => {
  const { nguoi_dung_id } = req.params;
  // Cho phép người dùng xem lịch sử của chính họ hoặc hướng dẫn viên xem lịch sử của khách hàng
  if (req.user.nguoi_dung_id === parseInt(nguoi_dung_id) || req.user.vai_tro === 'HuongDanVien') {
    next();
  } else {
    res.status(403).json({ message: 'Bạn không có quyền xem lịch sử điểm danh này' });
  }
};

// API cho hướng dẫn viên
router.post('/request/:datTourId', authenticateToken, async (req, res) => {
  try {
    const { datTourId } = req.params;
    const { tour_id, nguoi_dung_id, send_fcm_notification, ngay_diem_danh, gio_diem_danh, dia_diem, ghi_chu } = req.body;

    // Tạo record điểm danh mới
    const diemDanh = await DiemDanh.create({
      dat_tour_id: datTourId,
      tour_id,
      nguoi_dung_id,
      huong_dan_vien_id: req.user.nguoi_dung_id,
      ngay_diem_danh: ngay_diem_danh || new Date().toISOString().split('T')[0],
      gio_diem_danh,
      dia_diem,
      ghi_chu,
      trang_thai: 'ChuaDiemDanh'
    });

    // Tạo thông báo
    const thongBao = await ThongBao.create({
      nguoi_dung_id,
      tieu_de: 'Yêu cầu điểm danh',
      noi_dung: `Bạn có yêu cầu điểm danh mới cho tour Tour Đà Lạt 3N2Đ. Vui lòng xác nhận điểm danh của bạn.`,
      loai_thong_bao: 'DiemDanh',
      trang_thai: 'ChuaDoc'
    });

    if (send_fcm_notification) {
      await sendFCMNotification(
        nguoi_dung_id,
        'Yêu cầu điểm danh',
        `Bạn có yêu cầu điểm danh mới cho tour Tour Đà Lạt 3N2Đ.`,
        {
          type: 'CHECK_IN_REQUEST',
          dat_tour_id: datTourId,
          tour_id: tour_id.toString(),
          diem_danh_id: diemDanh.diem_danh_id.toString(),
          user_name: 'tra thi ngoc tuyen'
        }
      );
    }

    res.status(201).json({
      message: 'Đã tạo yêu cầu điểm danh thành công',
      diemDanh,
      thongBao
    });
  } catch (error) {
    console.error(`Error creating check-in request: ${error.message}`);
    res.status(500).json({ message: `Lỗi: ${error.message}` });
  }
});

// Tạo yêu cầu điểm danh
router.put('/status/:diem_danh_id', authenticateToken, isHuongDanVien, updateDiemDanhStatus); // Hướng dẫn viên cập nhật trạng thái
router.post('/:dat_tour_id', authenticateToken, isHuongDanVien, diemDanhNguoiThamGia); // Điểm danh trực tiếp
router.get('/tour/:tour_id', authenticateToken, isHuongDanVien, getDiemDanhByTour); // Xem danh sách điểm danh của tour

// API cho người dùng
router.put('/confirm/:diem_danh_id', authenticateToken, confirmDiemDanh); // Người dùng xác nhận điểm danh
router.put('/xac-nhan/:diem_danh_id', authenticateToken, nguoiDungXacNhanDiemDanh);
router.get('/lich-su/:nguoi_dung_id', authenticateToken, checkDiemDanhPermission, getLichSuDiemDanh); // Xem lịch sử điểm danh
router.get('/status/:nguoi_dung_id', authenticateToken, getDiemDanhStatus); // Xem trạng thái điểm danh

// Lấy thông tin bản ghi điểm danh theo diem_danh_id
router.get('/:diem_danh_id', async (req, res) => {
  try {
    const { diem_danh_id } = req.params;
    const diemDanh = await DiemDanh.findByPk(diem_danh_id, {
      include: [
        { model: DatTour, as: 'DatTour' },
        { model: User, as: 'NguoiDung' },
        { model: User, as: 'HuongDanVien' }
      ]
    });
    if (!diemDanh) {
      return res.status(404).json({ message: 'Không tìm thấy bản ghi điểm danh' });
    }
    res.json(diemDanh);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
});

// Lịch sử điểm danh cho hướng dẫn viên theo tour
router.get('/lich-su-hdv/:tour_id', authenticateToken, isHuongDanVien, async (req, res) => {
  try {
    const { tour_id } = req.params;
    const huong_dan_vien_id = req.user.nguoi_dung_id;

    const lichSu = await DiemDanh.findAll({
      where: {
        huong_dan_vien_id,
        '$DatTour.tour_id$': tour_id
      },
      include: [
        {
          model: DatTour,
          as: 'DatTour',
          include: [
            { model: User, as: 'NguoiDung', attributes: ['ho_ten', 'email', 'so_dien_thoai'] },
            { model: Tour, as: 'Tour', attributes: ['ten_tour', 'ma_tour'] }
          ]
        },
        {
          model: User,
          as: 'NguoiDung',
          attributes: ['ho_ten', 'email', 'so_dien_thoai']
        }
      ],
      order: [['ngay_diem_danh', 'DESC']]
    });

    res.json({ message: 'Lấy lịch sử điểm danh thành công', lich_su: lichSu });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server', error: error.message });
  }
});

module.exports = router; 