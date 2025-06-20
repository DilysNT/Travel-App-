const models = require('../models');
const { Op } = require('sequelize');
const { sequelize } = require('../models');
const {
  PhanCongTour,
  Tour,
  User,
  NgayKhoiHanh,
  Booking,
  DiemDanh
} = require('../models/associations');

// Phân công tour cho hướng dẫn viên
const phanCongTour = async (req, res) => {
  try {
    const { tour_id, huong_dan_vien_id, ngay_khoi_hanh_id, ghi_chu } = req.body;

    console.log('Phân công tour request:', {
      tour_id,
      huong_dan_vien_id,
      ngay_khoi_hanh_id,
      ghi_chu
    });

    // Kiểm tra tour có tồn tại
    const tour = await Tour.findByPk(tour_id);
    if (!tour) {
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }

    // Kiểm tra người dùng có tồn tại và có vai trò là hướng dẫn viên
    const huongDanVien = await User.findOne({
      where: {
        nguoi_dung_id: huong_dan_vien_id,
        vai_tro: 'HuongDanVien'
      }
    });
    if (!huongDanVien) {
      return res.status(404).json({ message: 'Không tìm thấy hướng dẫn viên hoặc người dùng không phải là hướng dẫn viên' });
    }

    // Kiểm tra ngày khởi hành có tồn tại và thuộc về tour này
    const ngayKhoiHanh = await NgayKhoiHanh.findOne({
      where: {
        ngay_khoi_hanh_id,
        tour_id
      }
    });
    if (!ngayKhoiHanh) {
      return res.status(404).json({ 
        message: 'Không tìm thấy ngày khởi hành hoặc ngày khởi hành không thuộc về tour này' 
      });
    }

    // Kiểm tra xem hướng dẫn viên đã được phân công tour khác trong ngày này chưa
    const existingPhanCong = await PhanCongTour.findOne({
      where: {
        huong_dan_vien_id,
        ngay_khoi_hanh_id,
        trang_thai: {
          [Op.notIn]: ['HoanThanh']
        }
      }
    });

    if (existingPhanCong) {
      return res.status(400).json({ 
        message: 'Hướng dẫn viên đã được phân công tour khác trong ngày này' 
      });
    }

    // Tạo phân công mới
    const phanCong = await PhanCongTour.create({
      tour_id,
      huong_dan_vien_id,
      ngay_khoi_hanh_id,
      ghi_chu,
      trang_thai: 'ChuaNhan'
    });

    res.status(201).json({
      message: 'Phân công tour thành công',
      phanCong
    });
  } catch (error) {
    console.error('Error in phanCongTour:', error);
    res.status(500).json({ message: 'Lỗi khi phân công tour' });
  }
};

// Lấy danh sách tour được phân công cho hướng dẫn viên
const getPhanCongByHuongDanVien = async (req, res) => {
  try {
    const { huong_dan_vien_id } = req.params; // huong_dan_vien_id chính là nguoi_dung_id

    const phanCongs = await PhanCongTour.findAll({
      where: { huong_dan_vien_id },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ma_tour', 'ten_tour', 'diem_khoi_hanh', 'diem_den']
        },
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh',
          attributes: ['ngay_khoi_hanh']
        }
      ],
      order: [
        [{ model: NgayKhoiHanh, as: 'ngay_khoi_hanh' }, 'ngay_khoi_hanh', 'ASC']
      ]
    });

    res.json(phanCongs);
  } catch (error) {
    console.error('Error in getPhanCongByHuongDanVien:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách phân công' });
  }
};

// Cập nhật trạng thái phân công
const updateTrangThaiPhanCong = async (req, res) => {
  try {
    const { phan_cong_id } = req.params;
    const { trang_thai } = req.body;
    const isAdmin = req.user.vai_tro === 'QuanTriVien';
    const huong_dan_vien_id = req.user.nguoi_dung_id;

    // Kiểm tra phân công có tồn tại
    const phanCong = await PhanCongTour.findByPk(phan_cong_id, {
      include: [
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh',
          attributes: ['ngay_khoi_hanh']
        }
      ]
    });

    if (!phanCong) {
      return res.status(404).json({ message: 'Không tìm thấy phân công' });
    }

    // Nếu là hướng dẫn viên, kiểm tra xem có phải là phân công của họ không
    if (!isAdmin && phanCong.huong_dan_vien_id !== huong_dan_vien_id) {
      return res.status(403).json({ 
        message: 'Bạn không có quyền cập nhật trạng thái phân công này' 
      });
    }

    // Kiểm tra trạng thái mới có hợp lệ không
    const validStatuses = ['ChuaNhan', 'DaNhan', 'HoanThanh'];
    if (!validStatuses.includes(trang_thai)) {
      return res.status(400).json({ 
        message: 'Trạng thái không hợp lệ. Các trạng thái hợp lệ: ChuaNhan, DaNhan, HoanThanh' 
      });
    }

    // Kiểm tra logic chuyển trạng thái
    if (!isAdmin) {
      // Hướng dẫn viên chỉ có thể chuyển từ ChuaNhan -> DaNhan -> HoanThanh
      const currentStatus = phanCong.trang_thai;
      if (currentStatus === 'ChuaNhan' && trang_thai !== 'DaNhan') {
        return res.status(400).json({ 
          message: 'Bạn chỉ có thể chuyển trạng thái từ Chưa nhận sang Đã nhận' 
        });
      }
      if (currentStatus === 'DaNhan' && trang_thai !== 'HoanThanh') {
        return res.status(400).json({ 
          message: 'Bạn chỉ có thể chuyển trạng thái từ Đã nhận sang Hoàn thành' 
        });
      }
      if (currentStatus === 'HoanThanh') {
        return res.status(400).json({ 
          message: 'Không thể thay đổi trạng thái của tour đã hoàn thành' 
        });
      }

      // Kiểm tra thời gian cho việc hoàn thành tour
      if (trang_thai === 'HoanThanh') {
        const ngayKhoiHanh = new Date(phanCong.ngay_khoi_hanh.ngay_khoi_hanh);
        const currentDate = new Date();
        const threeDaysAfter = new Date(ngayKhoiHanh);
        threeDaysAfter.setDate(threeDaysAfter.getDate() + 3);

        // Kiểm tra nếu tour chưa đến ngày khởi hành
        if (currentDate < ngayKhoiHanh) {
          return res.status(400).json({ 
            message: 'Không thể đánh dấu hoàn thành cho tour chưa khởi hành' 
          });
        }

        // Kiểm tra nếu chưa đủ 3 ngày sau ngày khởi hành
        if (currentDate < threeDaysAfter) {
          return res.status(400).json({ 
            message: 'Chỉ có thể đánh dấu hoàn thành sau 3 ngày kể từ ngày khởi hành' 
          });
        }
      }
    }

    // Cập nhật trạng thái
    await phanCong.update({ 
      trang_thai,
      thoi_gian_cap_nhat: new Date()
    });

    res.json({
      message: 'Cập nhật trạng thái thành công',
      phanCong
    });
  } catch (error) {
    console.error('Error in updateTrangThaiPhanCong:', error);
    res.status(500).json({ message: 'Lỗi khi cập nhật trạng thái' });
  }
};

// Lấy danh sách người dùng có vai trò là hướng dẫn viên
const getHuongDanVien = async (req, res) => {
  try {
    const huongDanViens = await User.findAll({
      where: { vai_tro: 'HuongDanVien' },
      attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
    });

    res.json(huongDanViens);
  } catch (error) {
    console.error('Error in getHuongDanVien:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách hướng dẫn viên' });
  }
};

// Lấy tất cả phân công tour
const getAllPhanCong = async (req, res) => {
  try {
    const phanCongs = await PhanCongTour.findAll({
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ma_tour', 'ten_tour', 'diem_khoi_hanh', 'diem_den']
        },
        {
          model: User,
          as: 'huongDanVien',
          attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
        },
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh',
          attributes: ['ngay_khoi_hanh_id', 'ngay_khoi_hanh']
        }
      ],
      order: [
        [{ model: NgayKhoiHanh, as: 'ngay_khoi_hanh' }, 'ngay_khoi_hanh', 'ASC']
      ]
    });

    // Thêm thông tin số lượng người tham gia và số người có mặt
    const phanCongsWithStats = await Promise.all(phanCongs.map(async (phanCong) => {
      // Lấy thông tin booking cho tour và ngày khởi hành cụ thể
      const bookings = await models.Booking.findAll({
        where: {
          tour_id: phanCong.tour_id,
          ngay_khoi_hanh: phanCong.ngay_khoi_hanh.ngay_khoi_hanh,
          trang_thai_don: 'DaXacNhan'
        },
        attributes: ['dat_tour_id', 'so_luong_nguoi_lon', 'so_luong_tre_em']
      });

      // Tính tổng số người tham gia (bao gồm cả người đặt tour)
      const totalParticipants = bookings.reduce((total, booking) => {
        return total + 1 + booking.so_luong_nguoi_lon + booking.so_luong_tre_em;
      }, 0);

      // Lấy danh sách booking đã điểm danh cho ngày khởi hành này
      const diemDanhList = await models.DiemDanh.findAll({
        where: {
          dat_tour_id: {
            [Op.in]: bookings.map(b => b.dat_tour_id)
          },
          trang_thai: 'CoMat'
        }
      });

      // Tính số người có mặt (bao gồm cả người đi kèm)
      const presentParticipants = diemDanhList.reduce((total, diemDanh) => {
        const booking = bookings.find(b => b.dat_tour_id === diemDanh.dat_tour_id);
        if (booking) {
          return total + 1 + booking.so_luong_nguoi_lon + booking.so_luong_tre_em;
        }
        return total;
      }, 0);

      return {
        ...phanCong.toJSON(),
        thong_ke: {
          tong_so_nguoi: totalParticipants,
          so_nguoi_co_mat: presentParticipants
        }
      };
    }));

    res.json(phanCongsWithStats);
  } catch (error) {
    console.error('Error in getAllPhanCong:', error);
    res.status(500).json({ 
      message: 'Lỗi khi lấy danh sách phân công',
      error: error.message 
    });
  }
};

// Lấy danh sách tour đang diễn ra và sắp tới cho hướng dẫn viên
const getPhanCongByStatus = async (req, res) => {
  try {
    const { huong_dan_vien_id } = req.params;
    const currentDate = new Date();

    // Lấy tất cả phân công của hướng dẫn viên
    const phanCongList = await PhanCongTour.findAll({
      where: {
        huong_dan_vien_id: huong_dan_vien_id
      },
      include: [
        {
          model: Tour,
          as: 'tour',
          attributes: ['tour_id', 'ma_tour', 'ten_tour', 'diem_khoi_hanh', 'diem_den']
        },
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh',
          attributes: ['ngay_khoi_hanh']
        }
      ],
      order: [
        [{ model: NgayKhoiHanh, as: 'ngay_khoi_hanh' }, 'ngay_khoi_hanh', 'ASC']
      ]
    });

    // Phân loại tour
    const dang_dien_ra = [];
    const sap_toi = [];
    const da_huong_dan = [];

    console.log('Current date:', currentDate);
    console.log('Current date ISO:', currentDate.toISOString());

    phanCongList.forEach(phanCong => {
      const ngayKhoiHanh = new Date(phanCong.ngay_khoi_hanh.ngay_khoi_hanh);
      
      // Chuyển về ngày tháng để so sánh (bỏ qua giờ phút giây)
      const ngayKhoiHanhDate = new Date(ngayKhoiHanh.getFullYear(), ngayKhoiHanh.getMonth(), ngayKhoiHanh.getDate());
      const currentDateOnly = new Date(currentDate.getFullYear(), currentDate.getMonth(), currentDate.getDate());
      
      const twoDaysBefore = new Date(ngayKhoiHanhDate);
      twoDaysBefore.setDate(twoDaysBefore.getDate() - 2);
      
      // Thêm 7 ngày sau ngày khởi hành để xác định tour đã hoàn thành
      const sevenDaysAfter = new Date(ngayKhoiHanhDate);
      sevenDaysAfter.setDate(sevenDaysAfter.getDate() + 7);

      console.log(`\nTour ${phanCong.tour.ten_tour} (ID: ${phanCong.tour_id}):`);
      console.log('  Ngày khởi hành (original):', ngayKhoiHanh.toISOString());
      console.log('  Ngày khởi hành (date only):', ngayKhoiHanhDate.toISOString());
      console.log('  Current date (date only):', currentDateOnly.toISOString());
      console.log('  2 ngày trước:', twoDaysBefore.toISOString());
      console.log('  7 ngày sau:', sevenDaysAfter.toISOString());
      console.log('  Trạng thái:', phanCong.trang_thai);
      console.log('  Current >= twoDaysBefore:', currentDateOnly >= twoDaysBefore);
      console.log('  Current <= sevenDaysAfter:', currentDateOnly <= sevenDaysAfter);

      // Nếu tour đã hoàn thành
      if (phanCong.trang_thai === 'HoanThanh') {
        console.log('  -> Phân loại: Đã hướng dẫn (trạng thái HoanThanh)');
        da_huong_dan.push(phanCong);
      }
      // Tour đang diễn ra (từ 2 ngày trước đến 7 ngày sau ngày khởi hành)
      else if (currentDateOnly >= twoDaysBefore && currentDateOnly <= sevenDaysAfter) {
        console.log('  -> Phân loại: Đang diễn ra');
        dang_dien_ra.push(phanCong);
      }
      // Tour sắp tới (trước 2 ngày khởi hành)
      else if (currentDateOnly < twoDaysBefore) {
        console.log('  -> Phân loại: Sắp tới');
        sap_toi.push(phanCong);
      }
      // Tour đã hướng dẫn (sau 7 ngày kể từ ngày khởi hành)
      else if (currentDateOnly > sevenDaysAfter) {
        console.log('  -> Phân loại: Đã hướng dẫn (sau 7 ngày)');
        da_huong_dan.push(phanCong);
      }
      else {
        console.log('  -> Phân loại: Không xác định được');
      }
    });

    // Sắp xếp các danh sách theo ngày khởi hành
    const sortByNgayKhoiHanh = (a, b) => {
      return new Date(a.ngay_khoi_hanh.ngay_khoi_hanh) - new Date(b.ngay_khoi_hanh.ngay_khoi_hanh);
    };

    dang_dien_ra.sort(sortByNgayKhoiHanh);
    sap_toi.sort(sortByNgayKhoiHanh);
    da_huong_dan.sort(sortByNgayKhoiHanh);

    res.json({
      dang_dien_ra,
      sap_toi,
      da_huong_dan
    });
  } catch (error) {
    console.error('Error in getPhanCongByStatus:', error);
    res.status(500).json({ 
      error: 'Lỗi khi lấy danh sách phân công',
      details: error.message 
    });
  }
};

// Lấy danh sách người dùng tham gia tour cho hướng dẫn viên
const getTourParticipants = async (req, res) => {
  try {
    const { tour_id } = req.params;
    const huong_dan_vien_id = req.user.nguoi_dung_id;
    const isAdmin = req.user.vai_tro === 'QuanTriVien';

    console.log('Request params:', { tour_id, huong_dan_vien_id, isAdmin });

    // Nếu không phải admin, kiểm tra xem hướng dẫn viên có được phân công tour này không
    if (!isAdmin) {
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

      console.log('PhanCong found:', phanCong.toJSON());

      // Lấy thông tin ngày khởi hành
      const ngayKhoiHanh = await NgayKhoiHanh.findOne({
        where: {
          ngay_khoi_hanh_id: phanCong.ngay_khoi_hanh_id
        }
      });

      if (!ngayKhoiHanh) {
        return res.status(404).json({
          message: 'Không tìm thấy thông tin ngày khởi hành'
        });
      }

      console.log('NgayKhoiHanh found:', ngayKhoiHanh.toJSON());

      // Format ngày khởi hành để so sánh
      const ngayKhoiHanhDate = new Date(ngayKhoiHanh.ngay_khoi_hanh);
      const startOfDay = new Date(ngayKhoiHanhDate.setHours(0, 0, 0, 0));
      const endOfDay = new Date(ngayKhoiHanhDate.setHours(23, 59, 59, 999));

      // Lấy danh sách người dùng đã đặt tour và đã xác nhận cho ngày khởi hành cụ thể
      const participants = await Booking.findAll({
        where: {
          tour_id,
          ngay_khoi_hanh: {
            [Op.between]: [startOfDay, endOfDay]
          },
          trang_thai_don: 'DaXacNhan'
        },
        include: [
          {
            model: User,
            as: 'nguoi_dat_tour',
            attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
          }
        ],
        attributes: [
          'dat_tour_id',
          'ngay_khoi_hanh',
          'so_luong_nguoi_lon',
          'so_luong_tre_em',
          'tong_tien'
        ],
        raw: false
      });

      // Lấy thông tin điểm danh cho từng người tham gia
      const participantsWithDiemDanh = await Promise.all(participants.map(async (participant) => {
        let diemDanh = null;
        try {
          const [diemDanhResult] = await sequelize.query(
            'SELECT diem_danh_id, trang_thai, ghi_chu, thoi_gian_tao FROM diem_danh WHERE dat_tour_id = ?',
            {
              replacements: [participant.dat_tour_id],
              type: sequelize.QueryTypes.SELECT
            }
          );
          diemDanh = diemDanhResult;
        } catch (error) {
          console.error('Error fetching diem danh:', error);
        }

        return {
          dat_tour_id: participant.dat_tour_id,
          ngay_khoi_hanh: participant.ngay_khoi_hanh,
          so_luong_nguoi_lon: participant.so_luong_nguoi_lon,
          so_luong_tre_em: participant.so_luong_tre_em,
          tong_tien: participant.tong_tien,
          user: {
            nguoi_dung_id: participant.nguoi_dat_tour.nguoi_dung_id,
            ho_ten: participant.nguoi_dat_tour.ho_ten,
            email: participant.nguoi_dat_tour.email,
            so_dien_thoai: participant.nguoi_dat_tour.so_dien_thoai
          },
          diem_danh: diemDanh ? {
            diem_danh_id: diemDanh.diem_danh_id,
            trang_thai: diemDanh.trang_thai,
            ghi_chu: diemDanh.ghi_chu,
            thoi_gian_tao: diemDanh.thoi_gian_tao
          } : null
        };
      }));

      // Tính tổng số người tham gia (bao gồm cả người đặt tour)
      const totalParticipants = participantsWithDiemDanh.reduce((total, participant) => {
        return total + 1 + participant.so_luong_nguoi_lon + participant.so_luong_tre_em;
      }, 0);

      // Tính số người có mặt (bao gồm cả người đi kèm)
      const presentCount = participantsWithDiemDanh.reduce((total, participant) => {
        if (participant.diem_danh && participant.diem_danh.trang_thai === 'CoMat') {
          return total + 1 + participant.so_luong_nguoi_lon + participant.so_luong_tre_em;
        }
        return total;
      }, 0);

      return res.status(200).json({
        message: 'Lấy danh sách người tham gia tour thành công',
        thong_ke: {
          tong_so_nguoi: totalParticipants,
          so_nguoi_co_mat: presentCount,
          ngay_khoi_hanh: ngayKhoiHanh.ngay_khoi_hanh
        },
        participants: participantsWithDiemDanh
      });
    } else {
      // Xử lý cho admin - lấy tất cả người tham gia của tour
      const participants = await Booking.findAll({
        where: {
          tour_id,
          trang_thai_don: 'DaXacNhan'
        },
        include: [
          {
            model: User,
            as: 'nguoi_dat_tour',
            attributes: ['nguoi_dung_id', 'ho_ten', 'email', 'so_dien_thoai']
          }
        ],
        attributes: [
          'dat_tour_id',
          'ngay_khoi_hanh',
          'so_luong_nguoi_lon',
          'so_luong_tre_em',
          'tong_tien'
        ],
        raw: false
      });

      // Lấy thông tin điểm danh cho từng người tham gia
      const participantsWithDiemDanh = await Promise.all(participants.map(async (participant) => {
        let diemDanh = null;
        try {
          const [diemDanhResult] = await sequelize.query(
            'SELECT diem_danh_id, trang_thai, ghi_chu, thoi_gian_tao FROM diem_danh WHERE dat_tour_id = ?',
            {
              replacements: [participant.dat_tour_id],
              type: sequelize.QueryTypes.SELECT
            }
          );
          diemDanh = diemDanhResult;
        } catch (error) {
          console.error('Error fetching diem danh:', error);
        }

        return {
          dat_tour_id: participant.dat_tour_id,
          ngay_khoi_hanh: participant.ngay_khoi_hanh,
          so_luong_nguoi_lon: participant.so_luong_nguoi_lon,
          so_luong_tre_em: participant.so_luong_tre_em,
          tong_tien: participant.tong_tien,
          user: {
            nguoi_dung_id: participant.nguoi_dat_tour.nguoi_dung_id,
            ho_ten: participant.nguoi_dat_tour.ho_ten,
            email: participant.nguoi_dat_tour.email,
            so_dien_thoai: participant.nguoi_dat_tour.so_dien_thoai
          },
          diem_danh: diemDanh ? {
            diem_danh_id: diemDanh.diem_danh_id,
            trang_thai: diemDanh.trang_thai,
            ghi_chu: diemDanh.ghi_chu,
            thoi_gian_tao: diemDanh.thoi_gian_tao
          } : null
        };
      }));

      // Tính tổng số người tham gia (bao gồm cả người đặt tour)
      const totalParticipants = participantsWithDiemDanh.reduce((total, participant) => {
        return total + 1 + participant.so_luong_nguoi_lon + participant.so_luong_tre_em;
      }, 0);

      // Tính số người có mặt (bao gồm cả người đi kèm)
      const presentCount = participantsWithDiemDanh.reduce((total, participant) => {
        if (participant.diem_danh && participant.diem_danh.trang_thai === 'CoMat') {
          return total + 1 + participant.so_luong_nguoi_lon + participant.so_luong_tre_em;
        }
        return total;
      }, 0);

      return res.status(200).json({
        message: 'Lấy danh sách người tham gia tour thành công',
        thong_ke: {
          tong_so_nguoi: totalParticipants,
          so_nguoi_co_mat: presentCount
        },
        participants: participantsWithDiemDanh
      });
    }
  } catch (error) {
    console.error('Error in getTourParticipants:', error);
    res.status(500).json({ 
      message: 'Lỗi khi lấy danh sách người tham gia tour',
      error: error.message 
    });
  }
};

// Điểm danh người tham gia tour
const diemDanhNguoiThamGia = async (req, res) => {
  const transaction = await sequelize.transaction();
  try {
    const dat_tour_id = parseInt(req.params.dat_tour_id);
    const { trang_thai, ghi_chu } = req.body;
    const huong_dan_vien_id = req.user.nguoi_dung_id;

    console.log('Điểm danh request:', {
      dat_tour_id,
      trang_thai,
      ghi_chu,
      huong_dan_vien_id,
      params: req.params,
      body: req.body
    });

    if (!dat_tour_id || isNaN(dat_tour_id)) {
      await transaction.rollback();
      return res.status(400).json({ 
        message: 'ID đặt tour không hợp lệ',
        received_dat_tour_id: req.params.dat_tour_id
      });
    }

    // Kiểm tra xem booking có tồn tại không
    const booking = await models.Booking.findOne({
      where: { dat_tour_id },
      include: [
        {
          model: models.Tour,
          as: 'tour'
        }
      ],
      transaction
    });

    if (!booking) {
      await transaction.rollback();
      return res.status(404).json({ 
        message: 'Không tìm thấy đơn đặt tour',
        dat_tour_id
      });
    }

    console.log('Booking found:', booking.toJSON());

    // Kiểm tra xem hướng dẫn viên có được phân công tour này không
    const phanCong = await models.PhanCongTour.findOne({
      where: {
        tour_id: booking.tour_id,
        huong_dan_vien_id,
        trang_thai: {
          [Op.notIn]: ['HoanThanh']
        }
      },
      transaction
    });

    if (!phanCong) {
      await transaction.rollback();
      return res.status(403).json({ 
        message: 'Bạn không được phân công hướng dẫn tour này',
        tour_id: booking.tour_id,
        huong_dan_vien_id
      });
    }

    console.log('PhanCong found:', phanCong.toJSON());

    const today = new Date().toISOString().split('T')[0];
    console.log('Today:', today);

    // Kiểm tra xem đã điểm danh chưa
    const existingDiemDanh = await models.DiemDanh.findOne({
      where: {
        dat_tour_id,
        ngay_diem_danh: today
      },
      transaction
    });

    console.log('Existing DiemDanh:', existingDiemDanh ? existingDiemDanh.toJSON() : null);

    let diemDanhResult;
    if (existingDiemDanh) {
      // Cập nhật điểm danh nếu đã tồn tại
      diemDanhResult = await existingDiemDanh.update({
        trang_thai,
        ghi_chu,
        thoi_gian_cap_nhat: new Date()
      }, { transaction });

      console.log('Updated DiemDanh:', diemDanhResult.toJSON());
    } else {
    // Tạo điểm danh mới
    diemDanhResult = await models.DiemDanh.create({
      dat_tour_id,
      nguoi_dung_id: booking.nguoi_dung_id,
      huong_dan_vien_id,
        ngay_diem_danh: today,
      trang_thai,
      ghi_chu
      }, { transaction });

      console.log('Created new DiemDanh:', diemDanhResult.toJSON());
    }

    await transaction.commit();

    // Kiểm tra lại điểm danh sau khi cập nhật
    const verifyDiemDanh = await models.DiemDanh.findOne({
      where: {
        dat_tour_id,
        ngay_diem_danh: today
      }
    });

    console.log('Verify DiemDanh after update:', verifyDiemDanh ? verifyDiemDanh.toJSON() : null);

    if (!verifyDiemDanh || verifyDiemDanh.dat_tour_id !== dat_tour_id) {
      throw new Error(`Điểm danh không được cập nhật đúng. Expected dat_tour_id: ${dat_tour_id}, got: ${verifyDiemDanh ? verifyDiemDanh.dat_tour_id : 'null'}`);
    }

    res.status(200).json({
      message: existingDiemDanh ? 'Cập nhật điểm danh thành công' : 'Điểm danh thành công',
      diem_danh: diemDanhResult
    });
  } catch (error) {
    await transaction.rollback();
    console.error('Error in diemDanhNguoiThamGia:', error);
    res.status(500).json({ 
      message: 'Lỗi khi điểm danh người tham gia tour',
      error: error.message,
      params: req.params,
      body: req.body
    });
  }
};

module.exports = {
  phanCongTour,
  getPhanCongByHuongDanVien,
  updateTrangThaiPhanCong,
  getHuongDanVien,
  getAllPhanCong,
  getPhanCongByStatus,
  getTourParticipants,
  diemDanhNguoiThamGia
}; 