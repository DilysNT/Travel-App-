const { sequelize } = require('../config/db');
const Booking = require('../models/Booking');
const Tour = require('../models/Tour');
const User = require('../models/User');

const createBooking = async (req, res) => {
  try {
    const { nguoi_dung_id, tour_id, ngay_khoi_hanh, so_luong_nguoi_lon, so_luong_tre_em, phuong_thuc } = req.body;

    // Validate user and tour existence
    const user = await User.findByPk(nguoi_dung_id);
    if (!user) return res.status(404).json({ message: 'User not found' });

    const tour = await Tour.findByPk(tour_id);
    if (!tour) return res.status(404).json({ message: 'Tour not found' });

    // Calculate total price
    const tong_tien = (so_luong_nguoi_lon + so_luong_tre_em * 0.5) * tour.gia;

    // Create booking
    const booking = await Booking.create({
      nguoi_dung_id,
      tour_id,
      ngay_khoi_hanh,
      so_luong_nguoi_lon,
      so_luong_tre_em,
      tong_tien,
      trang_thai_don: 'ChoXuLy',
      trang_thai_thanh_toan: 'ChuaThanhToan',
    });

    // Create payment record
    await sequelize.model('thanhtoan').create({
      dat_tour_id: booking.dat_tour_id,
      so_tien: tong_tien,
      phuong_thuc,
      trang_thai: 'ChoXuLy',
    });

    res.status(201).json(booking);
  } catch (error) {
    res.status(500).json({ message: 'Error creating booking', error: error.message });
  }
};

const getAllBookings = async (req, res) => {
  try {
    const bookings = await Booking.findAll({
      include: [
        { model: User, attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: Tour, attributes: ['tour_id', 'ten_tour', 'diem_den'] },
      ],
    });
    res.status(200).json(bookings);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching bookings', error: error.message });
  }
};

const getBookingById = async (req, res) => {
  try {
    const booking = await Booking.findByPk(req.params.id, {
      include: [
        { model: User, attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: Tour, attributes: ['tour_id', 'ten_tour', 'diem_den'] },
      ],
    });
    if (!booking) return res.status(404).json({ message: 'Booking not found' });
    res.status(200).json(booking);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching booking', error: error.message });
  }
};

const updateBookingStatus = async (req, res) => {
  try {
    const { trang_thai_don, trang_thai_thanh_toan, nguoi_cap_nhat, ly_do } = req.body;
    const booking = await Booking.findByPk(req.params.id);
    if (!booking) return res.status(404).json({ message: 'Booking not found' });

    // Update booking
    await booking.update({
      trang_thai_don,
      trang_thai_thanh_toan,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date(),
    });

    // Log history
    await sequelize.model('lichsudattour').create({
      dat_tour_id: booking.dat_tour_id,
      nguoi_cap_nhat,
      trang_thai_don,
      trang_thai_thanh_toan,
      ly_do,
    });

    res.status(200).json(booking);
  } catch (error) {
    res.status(500).json({ message: 'Error updating booking', error: error.message });
  }
};

module.exports = {
  createBooking,
  getAllBookings,
  getBookingById,
  updateBookingStatus,
};