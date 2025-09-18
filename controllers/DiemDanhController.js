const { sequelize } = require('../config/db');
const {
  DiemDanh,
  DatTour,
  User,
  PhanCongTour,
  Tour,
  NgayKhoiHanh,
  ThongBao
} = require('../models');
const { Op } = require('sequelize');
const { sendFCMNotification } = require('../utils/fcm');

// Điểm danh người tham gia
const diemDanhNguoiThamGia = async (req, res) => {
  const transaction = await sequelize.transaction();
  try {
    const { dat_tour_id, trang_thai, ghi_chu } = req.body;
    const huong_dan_vien_id = req.user.nguoi_dung_id;

    // Validate request body
    if (!dat_tour_id || !trang_thai) {
      return res.status(400).json({ error: 'dat_tour_id and trang_thai are required' });
    }

    // Verify dat_tour_id exists and get booking details
    const datTour = await DatTour.findOne({
      where: { dat_tour_id },
      include: [{
        model: Tour,
        as: 'tour',
        include: [{
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh'
        }]
      }],
      transaction
    });

    if (!datTour) {
      return res.status(400).json({ error: 'Không tìm thấy đơn đặt tour' });
    }

    // Find the matching departure date
    const ngayKhoiHanh = datTour.tour.ngay_khoi_hanh.find(nkh => 
      new Date(nkh.ngay_khoi_hanh).toISOString().split('T')[0] === 
      new Date(datTour.ngay_khoi_hanh).toISOString().split('T')[0]
    );

    if (!ngayKhoiHanh) {
      return res.status(400).json({ error: 'Không tìm thấy ngày khởi hành phù hợp' });
    }

    // Verify guide assignment
    const phanCong = await PhanCongTour.findOne({
      where: {
        tour_id: datTour.tour_id,
        huong_dan_vien_id,
        ngay_khoi_hanh_id: ngayKhoiHanh.ngay_khoi_hanh_id,
        trang_thai: {
          [Op.notIn]: ['HoanThanh']
        }
      },
      transaction
    });

    if (!phanCong) {
      return res.status(403).json({ 
        error: 'Bạn không được phân công hướng dẫn tour này'
      });
    }

    const today = new Date();
    const tourStartDate = new Date(datTour.ngay_khoi_hanh);
    const tourEndDate = new Date(tourStartDate);
    tourEndDate.setDate(tourEndDate.getDate() + datTour.tour.so_ngay);

    // Kiểm tra thời gian điểm danh có hợp lệ không
    if (today < tourStartDate || today > tourEndDate) {
      return res.status(400).json({
        error: 'Không thể điểm danh ngoài thời gian diễn ra tour',
        tour_start: tourStartDate,
        tour_end: tourEndDate
      });
    }

    // Check for existing check-in
    const existingDiemDanh = await DiemDanh.findOne({
      where: {
        dat_tour_id,
        ngay_diem_danh: today.toISOString().split('T')[0]
      },
      transaction
    });

    let diemDanhResult;
    if (existingDiemDanh) {
      // Update existing check-in
      diemDanhResult = await existingDiemDanh.update({
        trang_thai,
        ghi_chu,
        thoi_gian_cap_nhat: today
      }, { transaction });
    } else {
      // Create new check-in
      diemDanhResult = await DiemDanh.create({
        dat_tour_id,
        nguoi_dung_id: datTour.nguoi_dung_id,
        huong_dan_vien_id,
        ngay_diem_danh: today.toISOString().split('T')[0],
        trang_thai,
        ghi_chu
      }, { transaction });

      // Tạo thông báo cho khách hàng
      const thongBao = await ThongBao.create({
        nguoi_dung_id: datTour.nguoi_dung_id,
        tieu_de: 'Điểm danh tour',
        noi_dung: `Bạn đã được điểm danh cho tour ${datTour.tour.ten_tour} với trạng thái: ${trang_thai}`,
        loai_thong_bao: 'DiemDanh',
        trang_thai: 'ChuaDoc'
      }, { transaction });

      // Cập nhật thông báo ID vào điểm danh
      await diemDanhResult.update({
        thong_bao_id: thongBao.thong_bao_id
      }, { transaction });
    }

    await transaction.commit();

    res.status(200).json({
      message: existingDiemDanh ? 'Cập nhật điểm danh thành công' : 'Điểm danh thành công',
      diem_danh: diemDanhResult
    });
  } catch (error) {
    await transaction.rollback();
    console.error('Error in diemDanhNguoiThamGia:', error);
    res.status(500).json({ 
      error: 'Lỗi khi điểm danh người tham gia tour',
      details: error.message
    });
  }
};

// Lấy danh sách điểm danh của tour
const getDiemDanhByTour = async (req, res) => {
    try {
        const { tour_id } = req.params;
        const huong_dan_vien_id = req.user.nguoi_dung_id;

        // Kiểm tra xem hướng dẫn viên có được phân công tour này không
        const phanCong = await PhanCongTour.findOne({
            where: {
                tour_id,
                huong_dan_vien_id,
                trang_thai: {
                    [Op.notIn]: ['HoanThanh']
                }
            }
        });

        if (!phanCong) {
            return res.status(403).json({
                message: 'Bạn không được phân công hướng dẫn tour này'
            });
        }

        // Lấy danh sách điểm danh
        const diemDanhList = await DiemDanh.findAll({
            include: [
                {
                    model: DatTour,
                    as: 'DatTour',
                    where: { tour_id },
                    include: [
                        { 
                            model: User,
                            as: 'NguoiDung',
                            attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
                        },
                        {
                            model: Tour,
                            as: 'Tour',
                            attributes: ['tour_id', 'ten_tour', 'ma_tour', 'diem_khoi_hanh', 'diem_den']
                        }
                    ]
                },
                {
                    model: User,
                    as: 'NguoiDung',
                    attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
                },
                {
                    model: User,
                    as: 'HuongDanVien',
                    attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
                }
            ],
            order: [['ngay_diem_danh', 'DESC']]
        });

        // Thống kê điểm danh
        const thongKe = {
            tong_so: diemDanhList.length,
            co_mat: diemDanhList.filter(dd => dd.trang_thai === 'CoMat').length,
            vang_mat: diemDanhList.filter(dd => dd.trang_thai === 'VangMat').length,
            co_phep: diemDanhList.filter(dd => dd.trang_thai === 'CoPhep').length
        };

        res.status(200).json({
            message: 'Lấy danh sách điểm danh thành công',
            thong_ke: thongKe,
            diem_danh_list: diemDanhList
        });
    } catch (error) {
        console.error('Lỗi khi lấy danh sách điểm danh:', error);
        res.status(500).json({ 
            message: 'Lỗi server khi lấy danh sách điểm danh',
            error: error.message 
        });
    }
};

// Lấy lịch sử điểm danh của một khách hàng
const getLichSuDiemDanh = async (req, res) => {
  try {
    const { nguoi_dung_id } = req.params;

    const lichSuDiemDanh = await DiemDanh.findAll({
      where: { nguoi_dung_id },
      include: [
        {
          model: DatTour,
          as: 'DatTour',
          include: [{
            model: Tour,
            as: 'Tour',
            attributes: ['ten_tour']
          }]
        },
        {
          model: User,
          as: 'HuongDanVien',
          attributes: ['ho_ten', 'so_dien_thoai']
        }
      ],
      order: [['ngay_diem_danh', 'DESC']]
    });

    res.status(200).json({
      message: 'Lấy lịch sử điểm danh thành công',
      lich_su: lichSuDiemDanh
    });
  } catch (error) {
    console.error('Error in getLichSuDiemDanh:', error);
    res.status(500).json({ 
      error: 'Lỗi khi lấy lịch sử điểm danh',
      details: error.message
    });
  }
};

// Tạo yêu cầu điểm danh
const createDiemDanhRequest = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { dat_tour_id } = req.params;
        const { ngay_diem_danh, gio_diem_danh, dia_diem, ghi_chu, send_fcm_notification } = req.body;
        const huong_dan_vien_id = req.user.nguoi_dung_id;

        // Kiểm tra đơn đặt tour
        const datTour = await DatTour.findByPk(dat_tour_id, {
            include: [
                { model: Tour, as: 'Tour' },
                { model: User, as: 'NguoiDung' }
            ],
            transaction
        });

        if (!datTour) {
            await transaction.rollback();
            return res.status(404).json({ message: 'Không tìm thấy đơn đặt tour' });
        }

        // Tạo bản ghi điểm danh mới, luôn cho phép tạo mới
        const diemDanh = await DiemDanh.create({
            dat_tour_id,
            nguoi_dung_id: datTour.nguoi_dung_id,
            huong_dan_vien_id,
            ngay_diem_danh: ngay_diem_danh || new Date().toISOString().split('T')[0],
            gio_diem_danh: gio_diem_danh || new Date().toISOString().split('T')[1]?.slice(0,5),
            dia_diem,
            ghi_chu,
            trang_thai: 'ChuaDiemDanh',
            last_request_time: new Date()
        }, { transaction });

        // Tạo thông báo cho người dùng
        const thongBao = await ThongBao.create({
            nguoi_dung_id: datTour.nguoi_dung_id,
            tieu_de: 'Yêu cầu điểm danh',
            noi_dung: `Bạn có yêu cầu điểm danh mới cho tour ${datTour.Tour.ten_tour}. Vui lòng xác nhận điểm danh của bạn.`,
            loai_thong_bao: 'DiemDanh',
            trang_thai: 'ChuaDoc'
        }, { transaction });

        // Cập nhật thông báo ID vào điểm danh
        await diemDanh.update({
            thong_bao_id: thongBao.thong_bao_id
        }, { transaction });

        // Gửi thông báo FCM nếu được yêu cầu
        if (send_fcm_notification) {
            try {
                // Lấy userName
                const userName = datTour.NguoiDung.ho_ten || '';
                // Lấy tourId
                const tourId = datTour.Tour.tour_id;
                // Gửi FCM trực tiếp từ DB
                await sendFCMNotification(
                    datTour.nguoi_dung_id,
                    'Yêu cầu điểm danh',
                    `Bạn có yêu cầu điểm danh mới cho tour ${datTour.Tour.ten_tour}. Vui lòng xác nhận.`,
                    {
                        type: 'CHECK_IN_REQUEST',
                        dat_tour_id: dat_tour_id.toString(),
                        tour_id: tourId.toString(),
                        diem_danh_id: diemDanh.diem_danh_id.toString(),
                        user_name: userName
                    }
                );
            } catch (fcmError) {
                console.error('Lỗi khi gửi thông báo FCM:', fcmError);
                // Không rollback transaction vì thông báo FCM không phải là phần quan trọng
            }
        }

        await transaction.commit();

        res.status(201).json({
            message: 'Đã tạo yêu cầu điểm danh thành công',
            diemDanh,
            thongBao
        });
    } catch (error) {
        await transaction.rollback();
        console.error('Lỗi khi tạo yêu cầu điểm danh:', error);
        res.status(500).json({ message: 'Lỗi server khi tạo yêu cầu điểm danh' });
    }
};

// Xác nhận điểm danh
const confirmDiemDanh = async (req, res) => {
    try {
        const { diem_danh_id } = req.params;
        const { trang_thai } = req.body; // 'CoMat' hoặc 'VangMat'

        const diemDanh = await DiemDanh.findByPk(diem_danh_id, {
            include: [
                {
                    model: DatTour,
                    as: 'DatTour',
                    include: [
                        { model: Tour, as: 'Tour' }
                    ]
                },
                { model: User, as: 'HuongDanVien' }
            ]
        });

        if (!diemDanh) {
            return res.status(404).json({ message: 'Không tìm thấy bản ghi điểm danh' });
        }

        // Kiểm tra quyền xác nhận
        if (String(diemDanh.nguoi_dung_id) !== String(req.user.nguoi_dung_id)) {
            return res.status(403).json({ message: 'Bạn không có quyền xác nhận điểm danh này' });
        }

        // Cập nhật trạng thái điểm danh (cho phép xác nhận lại nhiều lần)
        await diemDanh.update({
            trang_thai: trang_thai,
            ngay_xac_nhan: new Date()
        });

        // Tạo thông báo cho hướng dẫn viên
        await ThongBao.create({
            nguoi_dung_id: diemDanh.huong_dan_vien_id,
            tieu_de: 'Xác nhận điểm danh',
            noi_dung: `Người dùng đã xác nhận điểm danh cho tour ${diemDanh.DatTour.Tour.ten_tour}`,
            loai_thong_bao: 'DiemDanh',
            trang_thai: 'ChuaDoc'
        });

        // Gửi thông báo FCM cho hướng dẫn viên
        await sendFCMNotification(
            diemDanh.huong_dan_vien_id,
            'Người dùng đã xác nhận điểm danh',
            `Khách hàng đã xác nhận điểm danh cho tour ${diemDanh.DatTour.Tour.ten_tour}`,
            {
                type: 'CHECK_IN_CONFIRMED',
                diem_danh_id: diemDanh.diem_danh_id.toString(),
                dat_tour_id: diemDanh.dat_tour_id.toString(),
                user_name: req.user.ho_ten || 'Người dùng'
            }
        );

        res.json({
            message: 'Đã xác nhận điểm danh thành công',
            diemDanh
        });
    } catch (error) {
        console.error('Lỗi khi xác nhận điểm danh:', error);
        res.status(500).json({ message: 'Lỗi server khi xác nhận điểm danh' });
    }
};

// Cập nhật trạng thái điểm danh
const updateDiemDanhStatus = async (req, res) => {
    try {
        const { diem_danh_id } = req.params;
        const { trang_thai } = req.body;

        const diemDanh = await DiemDanh.findByPk(diem_danh_id, {
            include: [
                { model: DatTour, as: 'DatTour' },
                { model: User, as: 'NguoiThamGia' }
            ]
        });

        if (!diemDanh) {
            return res.status(404).json({ message: 'Không tìm thấy bản ghi điểm danh' });
        }

        // Kiểm tra quyền cập nhật
        if (diemDanh.huong_dan_vien_id !== req.user.nguoi_dung_id) {
            return res.status(403).json({ message: 'Bạn không có quyền cập nhật điểm danh này' });
        }

        // Cập nhật trạng thái
        await diemDanh.update({
            trang_thai: trang_thai,
            ngay_cap_nhat: new Date()
        });

        // Tạo thông báo cho người dùng
        await ThongBao.create({
            nguoi_dung_id: diemDanh.nguoi_tham_gia_id,
            tieu_de: 'Cập nhật điểm danh',
            noi_dung: `Trạng thái điểm danh của bạn đã được cập nhật thành ${trang_thai}`,
            loai_thong_bao: 'DiemDanh',
            trang_thai: 'ChuaDoc'
        });

        res.json({
            message: 'Đã cập nhật trạng thái điểm danh thành công',
            diemDanh
        });
    } catch (error) {
        console.error('Lỗi khi cập nhật trạng thái điểm danh:', error);
        res.status(500).json({ message: 'Lỗi server khi cập nhật trạng thái điểm danh' });
    }
};

// Người dùng xác nhận điểm danh
const nguoiDungXacNhanDiemDanh = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { diem_danh_id } = req.params;
        const { trang_thai } = req.body; // 'CoMat' hoặc 'VangMat'
        const nguoi_dung_id = req.user.nguoi_dung_id;

        // Kiểm tra bản ghi điểm danh
        const diemDanh = await DiemDanh.findOne({
            where: { 
                diem_danh_id,
                nguoi_dung_id // Đảm bảo người dùng chỉ có thể xác nhận điểm danh của chính họ
            },
            include: [
                { 
                    model: DatTour,
                    as: 'DatTour',
                    include: [
                        { model: Tour, as: 'Tour' }
                    ]
                }
            ],
            transaction
        });

        if (!diemDanh) {
            await transaction.rollback();
            return res.status(404).json({ 
                message: 'Không tìm thấy bản ghi điểm danh hoặc bạn không có quyền xác nhận' 
            });
        }

        // Kiểm tra trạng thái hiện tại
        if (diemDanh.trang_thai === 'CoMat' || diemDanh.trang_thai === 'VangMat') {
            await transaction.rollback();
            return res.status(400).json({ 
                message: 'Bản ghi điểm danh này đã được xác nhận trước đó' 
            });
        }

        // Cập nhật trạng thái điểm danh
        await diemDanh.update({
            trang_thai: trang_thai,
            ngay_xac_nhan: new Date()
        }, { transaction });

        // Tạo thông báo cho hướng dẫn viên
        const thongBao = await ThongBao.create({
            nguoi_dung_id: diemDanh.huong_dan_vien_id,
            tieu_de: 'Xác nhận điểm danh',
            noi_dung: `Người dùng đã xác nhận điểm danh cho tour ${diemDanh.DatTour.Tour.ten_tour} với trạng thái: ${trang_thai}`,
            loai_thong_bao: 'DiemDanh',
            trang_thai: 'ChuaDoc'
        }, { transaction });

        // Cập nhật thông báo ID vào điểm danh
        await diemDanh.update({
            thong_bao_id: thongBao.thong_bao_id
        }, { transaction });

        // Gửi thông báo FCM cho hướng dẫn viên
        await sendFCMNotification(
            diemDanh.huong_dan_vien_id,
            'Người dùng đã xác nhận điểm danh',
            `Khách hàng đã xác nhận điểm danh cho tour ${diemDanh.DatTour.Tour.ten_tour} với trạng thái: ${trang_thai}`,
            {
                type: 'CHECK_IN_CONFIRMED',
                diem_danh_id: diemDanh.diem_danh_id.toString(),
                dat_tour_id: diemDanh.dat_tour_id.toString(),
                user_name: req.user.ho_ten || 'Người dùng'
            }
        );

        await transaction.commit();

        res.json({
            message: 'Xác nhận điểm danh thành công, đã gửi thông báo cho HDV',
            diemDanh: {
                diem_danh_id: diemDanh.diem_danh_id,
                dat_tour_id: diemDanh.dat_tour_id,
                trang_thai: diemDanh.trang_thai,
                ngay_xac_nhat: diemDanh.ngay_xac_nhan
            }
        });
    } catch (error) {
        await transaction.rollback();
        console.error('Lỗi khi xác nhận điểm danh:', error);
        res.status(500).json({ 
            message: 'Lỗi server khi xác nhận điểm danh',
            error: error.message 
        });
    }
};

// Lấy trạng thái điểm danh của người dùng
const getDiemDanhStatus = async (req, res) => {
    try {
        const { nguoi_dung_id } = req.params;

        const diemDanh = await DiemDanh.findOne({
            where: {
                nguoi_dung_id
            },
            include: [
                {
                    model: DatTour,
                    as: 'DatTour',
                    include: [
                        {
                            model: Tour,
                            as: 'Tour',
                            attributes: ['ten_tour', 'ma_tour']
                        }
                    ]
                },
                {
                    model: User,
                    as: 'HuongDanVien',
                    attributes: ['ho_ten', 'so_dien_thoai']
                }
            ],
            order: [['ngay_diem_danh', 'DESC']]
        });

        if (!diemDanh) {
            return res.status(404).json({
                message: 'Không tìm thấy thông tin điểm danh'
            });
        }

        res.json({
            message: 'Lấy trạng thái điểm danh thành công',
            diemDanh: {
                diem_danh_id: diemDanh.diem_danh_id,
                trang_thai: diemDanh.trang_thai,
                ngay_diem_danh: diemDanh.ngay_diem_danh,
                ngay_xac_nhan: diemDanh.ngay_xac_nhan,
                ghi_chu: diemDanh.ghi_chu,
                tour: {
                    ten_tour: diemDanh.DatTour.Tour.ten_tour,
                    ma_tour: diemDanh.DatTour.Tour.ma_tour
                },
                huong_dan_vien: {
                    ho_ten: diemDanh.HuongDanVien.ho_ten,
                    so_dien_thoai: diemDanh.HuongDanVien.so_dien_thoai
                }
            }
        });
    } catch (error) {
        console.error('Lỗi khi lấy trạng thái điểm danh:', error);
        res.status(500).json({
            message: 'Lỗi server khi lấy trạng thái điểm danh',
            error: error.message
        });
    }
};

module.exports = {
  diemDanhNguoiThamGia,
  getDiemDanhByTour,
  getLichSuDiemDanh,
  createDiemDanhRequest,
  confirmDiemDanh,
  updateDiemDanhStatus,
  nguoiDungXacNhanDiemDanh,
  getDiemDanhStatus
}; 