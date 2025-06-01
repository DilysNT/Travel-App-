const Tour = require("../models/Tour");
const Booking = require("../models/Booking");
const vnpayService = require("../services/vnpayService");

const createBooking = async (req, res) => {
  console.log('Received booking payload:', req.body);

  try {
    const { nguoi_dung_id, tour_id, ngay_khoi_hanh, so_luong_nguoi_lon, so_luong_tre_em, phuong_thuc } = req.body;

    const missingFields = [];
    if (nguoi_dung_id === undefined || nguoi_dung_id === null) missingFields.push('nguoi_dung_id');
    if (tour_id === undefined || tour_id === null) missingFields.push('tour_id');
    if (!ngay_khoi_hanh) missingFields.push('ngay_khoi_hanh');
    if (so_luong_nguoi_lon === undefined || so_luong_nguoi_lon === null) missingFields.push('so_luong_nguoi_lon');
    if (so_luong_tre_em === undefined || so_luong_tre_em === null) missingFields.push('so_luong_tre_em');
    if (!phuong_thuc) missingFields.push('phuong_thuc');

    if (missingFields.length > 0) {
      console.log('Missing or invalid fields:', missingFields);
      return res.status(400).json({ message: 'Missing required fields', missing: missingFields });
    }
    
    const parsedDate = new Date(ngay_khoi_hanh);
    if (isNaN(parsedDate.getTime())) {
      console.log('Invalid ngay_khoi_hanh format:', ngay_khoi_hanh);
      return res.status(400).json({ message: 'Invalid date format for ngay_khoi_hanh' });
    }
   
    const tour = await Tour.findByPk(tour_id);
    if (!tour) {
      return res.status(404).json({ message: 'Tour not found' });
    }
    
    console.log('Tour:', tour);
    const tong_tien = (so_luong_nguoi_lon + so_luong_tre_em * 0.5) * tour.gia;

    const booking = await Booking.create({
      nguoi_dung_id,
      tour_id,
      ngay_khoi_hanh,
      so_luong_nguoi_lon,
      so_luong_tre_em,
      tong_tien,
      trang_thai_don: 'ChoXuLy',
      trang_thai_thanh_toan: 'ChoThanhToan',
    });

    if (phuong_thuc === 'VNPay') {
      const paymentUrl = await vnpayService.createVNPayPaymentUrl(req, booking.dat_tour_id, tong_tien, `Thanh toan tour #${booking.dat_tour_id}`);
      return res.status(201).json({ booking, paymentUrl });
    }
    return res.status(201).json({ booking });
  } catch (error) {
    console.error('Create booking error:', error);
    return res.status(500).json({ message: 'Error creating booking', error: error.message, stack: error.stack });
  }
};

module.exports = createBooking;
