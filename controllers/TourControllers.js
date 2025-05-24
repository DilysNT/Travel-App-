const Tour = require('../models/Tour');
const User = require('../models/User');
const Booking = require('../models/Booking'); // Import Booking model if not already

const createTour = async (req, res) => {
  try {
    const {
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat,
    } = req.body;

    const tour = await Tour.create({
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      trang_thai: 'ChoDuyet',
      nguoi_cap_nhat,
    });

    res.status(201).json(tour);
  } catch (error) {
    res.status(500).json({ message: 'Error creating tour', error: error.message });
  }
};

const getAllTours = async (req, res) => {
  try {
    const tours = await Tour.findAll({
      include: [{ model: User, as: 'nguoi_cap_nhat', attributes: ['nguoi_dung_id', 'ho_ten'] }]
    });
    res.status(200).json(tours);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching tours', error: error.message });
  }
};

const getTourById = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [{ model: User, attributes: ['nguoi_dung_id', 'ho_ten'], as: 'nguoi_cap_nhat' }],
    });
    if (!tour) return res.status(404).json({ message: 'Tour not found' });
    res.status(200).json(tour);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching tour', error: error.message });
  }
};

const updateTour = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) return res.status(404).json({ message: 'Tour not found' });

    const {
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      trang_thai,
      nguoi_cap_nhat,
    } = req.body;

    await tour.update({
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      trang_thai,
      nguoi_cap_nhat,
      thoi_gian_cap_nhat: new Date(),
    });

    res.status(200).json(tour);
  } catch (error) {
    res.status(500).json({ message: 'Error updating tour', error: error.message });
  }
};

const getAllBookings = async (req, res) => {
  try {
    const bookings = await Booking.findAll({
      include: [
        { model: User, as: 'nguoi_dung', attributes: ['nguoi_dung_id', 'ho_ten', 'email'] },
        { model: Tour, as: 'tour', attributes: ['tour_id', 'ten_tour', 'diem_den'] },
        { model: User, as: 'nguoi_cap_nhat', attributes: ['nguoi_dung_id', 'ho_ten'] }
      ]
    });
    res.status(200).json(bookings);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching bookings', error: error.message });
  }
};

module.exports = {
  createTour,
  getAllTours,
  getTourById,
  updateTour,
  getAllBookings,
};